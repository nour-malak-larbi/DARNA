import 'package:darna_app/features/family/data/models/member.dart';

/// Where the household and its members are stored.
abstract class FamilyRepository {
  /// Brings the phone's copy up to date with the backend. Does nothing for
  /// the phone-only versions. Throws `AppException` (e.g. offline).
  Future<void> sync();

  Future<String> fetchHouseholdName();

  /// Every member, including pending invitations.
  Future<List<Member>> fetchMembers();

  /// Adds a pending member with a new single-use invite code ([code] if
  /// given, e.g. one already saved online).
  Future<Member> inviteMember({
    required String name,
    required String email,
    required MemberRole role,
    String? code,
  });

  /// Replaces the member that has the same id.
  Future<void> updateMember(Member member);

  /// Joins another household with an invite code. Needs an online account:
  /// the phone-only versions throw `AppError.needsAccount`.
  Future<void> joinHousehold(String code);
}

/// The household on the phone (memory or SQLite), plus what links it to
/// the online household.
abstract class LocalFamilyRepository implements FamilyRepository {
  /// The online household this phone's household is linked to.
  Future<String?> fetchRemoteHouseholdId();

  Future<void> saveRemoteHousehold({required String id, required String name});

  /// Adds an active member (someone who joined online).
  Future<Member> addMember({
    required String name,
    required String email,
    required MemberRole role,
    String phone = '',
    String? remoteUserId,
  });
}
