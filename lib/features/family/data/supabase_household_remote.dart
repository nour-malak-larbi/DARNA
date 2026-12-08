import 'dart:math';

import 'package:darna_app/core/utils/app_exception.dart';
import 'package:darna_app/features/family/data/household_remote.dart';
import 'package:darna_app/features/family/data/models/member.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// [HouseholdRemote] on the Supabase tables and functions in
/// `supabase/migrations/`. The security rules (RLS) decide what each user
/// may read and change; this class does not repeat them.
class SupabaseHouseholdRemote implements HouseholdRemote {
  SupabaseHouseholdRemote(this._client, {Random? random})
      : _random = random ?? Random.secure();

  final SupabaseClient _client;
  final Random _random;

  @override
  Future<String?> currentHouseholdId(String userId) => _guard(() async {
        final rows = await _client
            .from('household_members')
            .select('household_id')
            .eq('user_id', userId)
            .order('joined_at', ascending: false)
            .limit(1);
        return rows.isEmpty ? null : rows.first['household_id'] as String;
      });

  @override
  Future<String> createHousehold({
    required String userId,
    required String name,
  }) =>
      _guard(() async {
        final row = await _client
            .from('households')
            .insert({'name': name, 'created_by': userId})
            .select('id')
            .single();
        return row['id'] as String;
      });

  @override
  Future<RemoteHousehold> fetchHousehold(String householdId) =>
      _guard(() async {
        final household = await _client
            .from('households')
            .select('name')
            .eq('id', householdId)
            .single();
        final rows = await _client
            .from('household_members')
            .select('user_id, role, profiles(full_name, email, phone)')
            .eq('household_id', householdId)
            .order('joined_at');
        final invites = await _client
            .from('household_invitations')
            .select('code, used_by')
            .eq('household_id', householdId)
            .not('used_by', 'is', null);
        return RemoteHousehold(
          id: householdId,
          name: household['name'] as String,
          members: [
            for (final row in rows)
              RemoteMember(
                userId: row['user_id'] as String,
                role: MemberRole.values.byName(row['role'] as String),
                name: (row['profiles']?['full_name'] as String?) ?? '',
                email: (row['profiles']?['email'] as String?) ?? '',
                phone: (row['profiles']?['phone'] as String?) ?? '',
              ),
          ],
          usedInvites: {
            for (final row in invites)
              row['code'] as String: row['used_by'] as String,
          },
        );
      });

  @override
  Future<String> createInvite({
    required String householdId,
    required String userId,
    required MemberRole role,
  }) =>
      _guard(() async {
        // Codes are unique across all households: try again on a clash.
        for (var attempt = 0;; attempt++) {
          final code = _newCode();
          try {
            await _client.from('household_invitations').insert({
              'household_id': householdId,
              'code': code,
              'role': role == MemberRole.admin ? 'admin' : 'member',
              'created_by': userId,
            });
            return code;
          } on PostgrestException catch (e) {
            if (e.code != '23505' || attempt >= 4) rethrow;
          }
        }
      });

  @override
  Future<String> joinWithCode(String code) => _guard(() async {
        final id = await _client.rpc<String>(
          'join_household_by_code',
          params: {'p_code': code.trim().toUpperCase()},
        );
        return id;
      });

  @override
  Future<void> deleteIfAlone({
    required String householdId,
    required String userId,
  }) =>
      _guard(() async {
        final members = await _client
            .from('household_members')
            .select('user_id')
            .eq('household_id', householdId);
        final alone = members.length == 1 && members.first['user_id'] == userId;
        if (alone) {
          await _client.from('households').delete().eq('id', householdId);
        }
      });

  @override
  Future<void> updateProfile({
    required String userId,
    required String name,
    required String phone,
  }) =>
      _guard(() => _client
          .from('profiles')
          .update({'full_name': name, 'phone': phone}).eq('id', userId));

  /// `DARNA-` + 6 letters/digits, without look-alikes (0/O, 1/I).
  String _newCode() {
    const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final suffix = List.generate(
      6,
      (_) => alphabet[_random.nextInt(alphabet.length)],
    ).join();
    return 'DARNA-$suffix';
  }

  static Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (e) {
      throw AppException.from(e);
    }
  }
}
