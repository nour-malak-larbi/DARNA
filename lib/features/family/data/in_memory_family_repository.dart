import 'dart:math';

import 'package:darna_app/core/database/current_household.dart';
import 'package:darna_app/core/utils/app_exception.dart';
import 'package:darna_app/features/family/data/family_repository.dart';
import 'package:darna_app/features/family/data/models/member.dart';

/// Keeps the household in memory. Nothing survives an app restart.
///
/// Like the SQLite version, it can hold several household spaces (one per
/// account that signs in, see [openAccountSpace]); the getters show the
/// current one ([CurrentHousehold]).
class InMemoryFamilyRepository implements LocalFamilyRepository {
  InMemoryFamilyRepository({
    required String householdName,
    required List<Member> members,
    CurrentHousehold? household,
    this.isMemberInUse,
    Random? random,
  }) : _household = household ?? CurrentHousehold(),
       _random = random ?? Random() {
    _spaces[_household.id] = _Space(householdName, List.of(members));
  }

  final CurrentHousehold _household;
  final Random _random;
  final Map<String, _Space> _spaces = {};
  int _nextId = 0;
  int _nextHousehold = 0;

  /// Whether bills, payments or tasks still name a member (then
  /// [removeMember] keeps them). Unset: nothing names anyone.
  final bool Function(String memberId)? isMemberInUse;

  _Space get _space => _spaces[_household.id]!;

  String get householdName => _space.name;

  String? get remoteHouseholdId => _space.remoteId;

  /// Current members (synchronous, for tests).
  List<Member> get members => List.unmodifiable(_space.members);

  @override
  Future<void> sync() async {}

  @override
  Future<String> fetchHouseholdName() async => householdName;

  @override
  Future<List<Member>> fetchMembers() async => members;

  @override
  Future<Member> inviteMember({
    required String name,
    required String email,
    required MemberRole role,
    String? code,
  }) async {
    const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final taken = {
      for (final s in _spaces.values)
        for (final m in s.members) m.inviteCode,
    };
    var inviteCode = code;
    while (inviteCode == null || taken.contains(inviteCode)) {
      inviteCode =
          'DARNA-${List.generate(4, (_) => alphabet[_random.nextInt(alphabet.length)]).join()}';
    }
    final member = Member(
      id: _newId(),
      name: name,
      email: email,
      role: role,
      avatarAsset: 'assets/images/home/member_avatar.png',
      isPending: true,
      inviteCode: inviteCode,
    );
    _space.members.add(member);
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
      id: _newId(),
      name: name,
      email: email,
      phone: phone,
      role: role,
      avatarAsset: 'assets/images/home/member_avatar.png',
      remoteUserId: remoteUserId,
    );
    _space.members.add(member);
    return member;
  }

  @override
  Future<void> updateMember(Member member) async => replaceMember(member);

  /// Synchronous replace.
  void replaceMember(Member member) {
    final list = _space.members;
    final index = list.indexWhere((m) => m.id == member.id);
    if (index == -1) throw StateError('No member with id ${member.id}');
    list[index] = member;
  }

  @override
  Future<bool> removeMember(String memberId) async {
    if (isMemberInUse?.call(memberId) ?? false) return false;
    final list = _space.members;
    final before = list.length;
    list.removeWhere((m) => m.id == memberId);
    return list.length != before;
  }

  @override
  Future<void> openAccountSpace(String userId) async {
    for (final e in _spaces.entries) {
      if (e.value.accountId == userId) {
        _household.id = e.key;
        return;
      }
    }
    final current = _space;
    final first = current.members.isEmpty ? null : current.members.first;
    if (current.accountId == null &&
        (first == null ||
            first.remoteUserId == null ||
            first.remoteUserId == userId)) {
      current.accountId = userId;
      return;
    }
    String id;
    do {
      id = 'household-${++_nextHousehold}';
    } while (_spaces.containsKey(id));
    _spaces[id] = _Space('', [])..accountId = userId;
    _household.id = id;
  }

  @override
  Future<void> joinHousehold(String code) async =>
      throw const AppException(AppError.needsAccount);

  @override
  Future<String?> fetchRemoteHouseholdId() async => remoteHouseholdId;

  @override
  Future<void> saveRemoteHousehold({
    required String id,
    required String name,
  }) async {
    _space
      ..remoteId = id
      ..name = name;
  }

  String _newId() {
    final used = {
      for (final s in _spaces.values)
        for (final m in s.members) m.id,
    };
    String id;
    do {
      id = 'member-${++_nextId}';
    } while (used.contains(id));
    return id;
  }
}

/// One household on the device.
class _Space {
  _Space(this.name, this.members);

  String name;
  final List<Member> members;
  String? remoteId;
  String? accountId;
}
