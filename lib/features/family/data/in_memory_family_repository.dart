import 'dart:math';

import 'package:darna_app/core/utils/app_exception.dart';
import 'package:darna_app/features/family/data/family_repository.dart';
import 'package:darna_app/features/family/data/models/member.dart';

/// Keeps the household in memory. Nothing survives an app restart.
class InMemoryFamilyRepository implements LocalFamilyRepository {
  InMemoryFamilyRepository({
    required this.householdName,
    required List<Member> members,
    Random? random,
  })  : _members = List.of(members),
        _random = random ?? Random();

  String householdName;
  final List<Member> _members;
  final Random _random;
  int _nextId = 0;
  String? remoteHouseholdId;

  /// Current members (synchronous, for tests).
  List<Member> get members => List.unmodifiable(_members);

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
    var inviteCode = code;
    while (inviteCode == null ||
        _members.any((m) => m.inviteCode == inviteCode)) {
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
    _members.add(member);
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
    _members.add(member);
    return member;
  }

  @override
  Future<void> updateMember(Member member) async => replaceMember(member);

  /// Synchronous replace.
  void replaceMember(Member member) {
    final index = _members.indexWhere((m) => m.id == member.id);
    if (index == -1) throw StateError('No member with id ${member.id}');
    _members[index] = member;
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
    remoteHouseholdId = id;
    householdName = name;
  }

  String _newId() {
    final used = _members.map((m) => m.id).toSet();
    String id;
    do {
      id = 'member-${++_nextId}';
    } while (used.contains(id));
    return id;
  }
}
