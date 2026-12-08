import 'dart:math';

import 'package:darna_app/features/family/data/family_repository.dart';
import 'package:darna_app/features/family/data/models/member.dart';

/// Keeps the household in memory. Nothing survives an app restart.
class InMemoryFamilyRepository implements FamilyRepository {
  InMemoryFamilyRepository({
    required this.householdName,
    required List<Member> members,
    Random? random,
  })  : _members = List.of(members),
        _random = random ?? Random();

  final String householdName;
  final List<Member> _members;
  final Random _random;
  int _nextId = 0;

  /// Current members, read synchronously by `InMemoryAuthRepository`.
  List<Member> get members => List.unmodifiable(_members);

  @override
  Future<String> fetchHouseholdName() async => householdName;

  @override
  Future<List<Member>> fetchMembers() async => members;

  @override
  Future<Member> inviteMember({
    required String name,
    required String email,
    required MemberRole role,
  }) async {
    const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    String code;
    do {
      code = 'DARNA-${List.generate(4, (_) => alphabet[_random.nextInt(alphabet.length)]).join()}';
    } while (_members.any((m) => m.inviteCode == code));

    final used = _members.map((m) => m.id).toSet();
    String id;
    do {
      id = 'member-${++_nextId}';
    } while (used.contains(id));

    final member = Member(
      id: id,
      name: name,
      email: email,
      role: role,
      avatarAsset: 'assets/images/home/member_avatar.png',
      isPending: true,
      inviteCode: code,
    );
    _members.add(member);
    return member;
  }

  @override
  Future<void> updateMember(Member member) async => replaceMember(member);

  /// Synchronous replace, shared with `InMemoryAuthRepository`.
  void replaceMember(Member member) {
    final index = _members.indexWhere((m) => m.id == member.id);
    if (index == -1) throw StateError('No member with id ${member.id}');
    _members[index] = member;
  }
}
