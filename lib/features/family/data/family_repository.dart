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

  /// Makes the household space of account [userId] the current one on this
  /// device (see `CurrentHousehold`): the one the account used before, else
  /// a household no account owns yet whose first member is this account or
  /// nobody's (e.g. the empty one a new device starts with), else a new
  /// empty one. Members, bills and tasks of other accounts stay in their
  /// own spaces.
  Future<void> openAccountSpace(String userId);

  /// Removes a member who is no longer in the online household. Returns
  /// false, and keeps them, while bills, payments or tasks still name them.
  Future<bool> removeMember(String memberId);
}
