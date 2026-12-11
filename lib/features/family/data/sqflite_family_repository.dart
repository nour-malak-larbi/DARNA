import 'dart:math';

import 'package:darna_app/core/database/current_household.dart';
import 'package:darna_app/core/database/new_id.dart';
import 'package:darna_app/core/utils/app_exception.dart';
import 'package:darna_app/features/family/data/family_repository.dart';
import 'package:darna_app/features/family/data/models/member.dart';
import 'package:sqflite/sqflite.dart';

/// The household and its members in the local database (`household` and
/// `members` tables). With real accounts the file can hold one household
/// per account; see [openAccountSpace].
class SqfliteFamilyRepository implements LocalFamilyRepository {
  SqfliteFamilyRepository(
    this._db, {
    CurrentHousehold? household,
    Random? random,
  }) : _household = household ?? CurrentHousehold(),
       _random = random ?? Random();

  final Database _db;
  final CurrentHousehold _household;
  final Random _random;

  /// The household whose rows are read and written (see [CurrentHousehold]).
  String get householdId => _household.id;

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
    final taken = (await _db.query(
      'members',
      columns: ['invite_code'],
    )).map((r) => r['invite_code']).toSet();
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
  Future<bool> removeMember(String memberId) async {
    try {
      final count = await _db.delete(
        'members',
        where: 'id = ? AND household_id = ?',
        whereArgs: [memberId, householdId],
      );
      return count > 0;
    } on DatabaseException {
      // A bill, payment or task still names them (foreign key).
      return false;
    }
  }

  @override
  Future<void> openAccountSpace(String userId) async {
    final own = await _db.query(
      'household',
      columns: ['id'],
      where: 'account_id = ?',
      whereArgs: [userId],
    );
    if (own.isNotEmpty) {
      _household.id = own.single['id'] as String;
      return;
    }
    // A household no account owns yet: the empty one a new file starts
    // with, or (files from before version 2) the one all accounts shared,
    // which goes to the account that made it (its first member).
    final free = await _db.query(
      'household',
      columns: ['id'],
      where: 'account_id IS NULL',
      orderBy: 'rowid',
    );
    for (final row in free) {
      final id = row['id'] as String;
      final first = await _db.query(
        'members',
        columns: ['remote_user_id'],
        where: 'household_id = ?',
        whereArgs: [id],
        orderBy: 'rowid',
        limit: 1,
      );
      final owner = first.isEmpty ? null : first.single['remote_user_id'];
      if (owner == null || owner == userId) {
        await _db.update(
          'household',
          {'account_id': userId},
          where: 'id = ?',
          whereArgs: [id],
        );
        _household.id = id;
        return;
      }
    }
    final id = newId('household');
    await _db.insert('household', {'id': id, 'name': '', 'account_id': userId});
    _household.id = id;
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
