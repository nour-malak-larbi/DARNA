import 'dart:math';

import 'package:darna_app/core/database/new_id.dart';
import 'package:darna_app/core/database/seed_data.dart';
import 'package:darna_app/core/utils/app_exception.dart';
import 'package:darna_app/features/family/data/family_repository.dart';
import 'package:darna_app/features/family/data/models/member.dart';
import 'package:sqflite/sqflite.dart';

/// The household and its members in the local database (`household` and
/// `members` tables).
class SqfliteFamilyRepository implements LocalFamilyRepository {
  SqfliteFamilyRepository(
    this._db, {
    this.householdId = SeedData.householdId,
    Random? random,
  }) : _random = random ?? Random();

  final Database _db;
  final String householdId;
  final Random _random;

  @override
  Future<void> sync() async {}

  @override
  Future<String> fetchHouseholdName() async {
    final rows = await _db.query(
      'household',
      columns: ['name'],
      where: 'id = ?',
      whereArgs: [householdId],
    );
    return rows.single['name'] as String;
  }

  /// In the order they joined (rowid), so the owner comes first.
  @override
  Future<List<Member>> fetchMembers() async {
    final rows = await _db.query(
      'members',
      where: 'household_id = ?',
      whereArgs: [householdId],
      orderBy: 'rowid',
    );
    return rows.map(Member.fromMap).toList();
  }

  @override
  Future<Member> inviteMember({
    required String name,
    required String email,
    required MemberRole role,
    String? code,
  }) async {
    const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final taken = (await _db.query('members', columns: ['invite_code']))
        .map((r) => r['invite_code'])
        .toSet();
    var inviteCode = code;
    while (inviteCode == null || taken.contains(inviteCode)) {
      inviteCode =
          'DARNA-${List.generate(4, (_) => alphabet[_random.nextInt(alphabet.length)]).join()}';
    }

    final member = Member(
      id: newId('member'),
      name: name,
      email: email,
      role: role,
      avatarAsset: 'assets/images/home/member_avatar.png',
      isPending: true,
      inviteCode: inviteCode,
    );
    await _db.insert('members', member.toMap(householdId: householdId));
    return member;
  }

  @override
  Future<Member> addMember({
    required String name,
    required String email,
    required MemberRole role,
    String phone = '',
    String? remoteUserId,
  }) async {
    final member = Member(
      id: newId('member'),
      name: name,
      email: email,
      phone: phone,
      role: role,
      avatarAsset: 'assets/images/home/member_avatar.png',
      remoteUserId: remoteUserId,
    );
    await _db.insert('members', member.toMap(householdId: householdId));
    return member;
  }

  @override
  Future<void> updateMember(Member member) async {
    final count = await _db.update(
      'members',
      member.toMap(householdId: householdId),
      where: 'id = ?',
      whereArgs: [member.id],
    );
    if (count == 0) throw StateError('No member with id ${member.id}');
  }

  @override
  Future<void> joinHousehold(String code) async =>
      throw const AppException(AppError.needsAccount);

  @override
  Future<String?> fetchRemoteHouseholdId() async {
    final rows = await _db.query(
      'household',
      columns: ['remote_id'],
      where: 'id = ?',
      whereArgs: [householdId],
    );
    return rows.single['remote_id'] as String?;
  }

  @override
  Future<void> saveRemoteHousehold({
    required String id,
    required String name,
  }) async {
    await _db.update(
      'household',
      {'remote_id': id, 'name': name},
      where: 'id = ?',
      whereArgs: [householdId],
    );
  }
}
