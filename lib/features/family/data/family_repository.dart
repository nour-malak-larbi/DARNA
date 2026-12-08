import 'package:darna_app/features/family/data/models/member.dart';

/// Where the household and its members are stored.
abstract class FamilyRepository {
  Future<String> fetchHouseholdName();

  /// Every member, including pending invitations.
  Future<List<Member>> fetchMembers();

  /// Adds a pending member with a new single-use invite code.
  Future<Member> inviteMember({
    required String name,
    required String email,
    required MemberRole role,
  });

  /// Replaces the member that has the same id.
  Future<void> updateMember(Member member);
}
