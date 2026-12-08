import 'package:darna_app/features/family/data/models/member.dart';
import 'package:equatable/equatable.dart';

/// A member of the online household (`household_members` + `profiles`).
class RemoteMember extends Equatable {
  const RemoteMember({
    required this.userId,
    required this.role,
    required this.name,
    required this.email,
    this.phone = '',
  });

  final String userId;
  final MemberRole role;
  final String name;
  final String email;
  final String phone;

  @override
  List<Object?> get props => [userId, role, name, email, phone];
}

/// The online household as the signed-in user can see it.
class RemoteHousehold extends Equatable {
  const RemoteHousehold({
    required this.id,
    required this.name,
    required this.members,
    this.usedInvites = const {},
  });

  final String id;
  final String name;
  final List<RemoteMember> members;

  /// Invite code -> user id of who used it. Only owners and admins can
  /// read invitations, so this is empty for plain members.
  final Map<String, String> usedInvites;

  @override
  List<Object?> get props => [id, name, members, usedInvites];
}

/// The household part of the backend (Supabase in the app, a fake in
/// tests). Bills and tasks are not here: they stay on the phone.
///
/// Errors are thrown as `AppException`.
abstract class HouseholdRemote {
  /// The id of the signed-in user's household (the one joined most
  /// recently), or null when they have none.
  Future<String?> currentHouseholdId(String userId);

  /// Creates a household; the backend makes [userId] its owner.
  Future<String> createHousehold({
    required String userId,
    required String name,
  });

  Future<RemoteHousehold> fetchHousehold(String householdId);

  /// Saves a new single-use invite code (owners and admins only) and
  /// returns it.
  Future<String> createInvite({
    required String householdId,
    required String userId,
    required MemberRole role,
  });

  /// Uses an invite code; returns the household joined.
  Future<String> joinWithCode(String code);

  /// Deletes [householdId] if [userId] is its only member (the empty
  /// household made at sign-up, left behind after joining another one).
  Future<void> deleteIfAlone({
    required String householdId,
    required String userId,
  });

  Future<void> updateProfile({
    required String userId,
    required String name,
    required String phone,
  });
}
