import 'package:darna_app/core/utils/app_exception.dart';
import 'package:darna_app/features/auth/data/auth_gateway.dart';
import 'package:darna_app/features/family/data/family_repository.dart';
import 'package:darna_app/features/family/data/household_remote.dart';
import 'package:darna_app/features/family/data/models/member.dart';

/// The household with an online account: the backend is the reference for
/// the household and its members, and the phone keeps a copy so screens
/// (and bills and tasks, which stay on the phone) always have it, even
/// offline.
///
/// - Every account that signs in on the phone has its own household space
///   there (members, bills, tasks), so a new account starts empty and
///   never sees another account's household; see
///   `LocalFamilyRepository.openAccountSpace`.
/// - The signed-in account becomes a member of its space: the first one
///   in a space that starts empty, or the demo owner's seat; see
///   [linkAccount].
/// - [sync] copies the online household name and members to the phone.
///   Someone who joined with a code fills the pending invitation that had
///   that code; anyone else is added; accounts no longer in the online
///   household are removed (unless bills or tasks still name them).
/// - Invites, profile changes and joining go online first, so a failure
///   (e.g. no connection) changes nothing.
///
/// Demo members that exist only on the phone stay as they are.
class SyncedFamilyRepository implements FamilyRepository {
  SyncedFamilyRepository({
    required this._local,
    required this._remote,
    required this._auth,
  });

  final LocalFamilyRepository _local;
  final HouseholdRemote _remote;
  final AuthGateway _auth;

  @override
  Future<String> fetchHouseholdName() => _local.fetchHouseholdName();

  @override
  Future<List<Member>> fetchMembers() => _local.fetchMembers();

  /// Links [user] to a member on the phone and returns that member's id.
  /// Works offline.
  Future<String> linkAccount(AccountUser user) async {
    await _local.openAccountSpace(user.id);
    final members = await _local.fetchMembers();
    for (final m in members) {
      if (m.remoteUserId == user.id) return m.id;
    }
    // A phone that starts empty (real accounts): the account is its first
    // member, as owner until the online household says otherwise.
    if (members.isEmpty) {
      final me = await _local.addMember(
        name: user.name.isEmpty ? user.email : user.name,
        email: user.email,
        role: MemberRole.owner,
        remoteUserId: user.id,
      );
      return me.id;
    }
    final seat = members.first;
    if (seat.remoteUserId == null && !seat.isPending) {
      await _local.updateMember(
        seat.copyWith(
          name: user.name.isEmpty ? null : user.name,
          email: user.email,
          remoteUserId: user.id,
        ),
      );
      return seat.id;
    }
    // The owner seat belongs to another account that used this phone.
    final added = await _local.addMember(
      name: user.name.isEmpty ? user.email : user.name,
      email: user.email,
      role: MemberRole.member,
      remoteUserId: user.id,
    );
    return added.id;
  }

  /// Copies the online household to the phone. Creates the household if
  /// the account has none yet (e.g. sign-up was interrupted). Does nothing
  /// when signed out. Throws `AppException` (e.g. offline).
  @override
  Future<void> sync() async {
    final user = _auth.currentUser;
    if (user == null) return;
    final householdId =
        await _remote.currentHouseholdId(user.id) ??
        await _remote.createHousehold(
          userId: user.id,
          name: await _newHouseholdName(user),
        );
    await _pull(user, householdId);
  }

  /// The phone's household name, or (on a phone that starts empty) one
  /// made from the account's name: "Amina Benali" -> "Benali household".
  Future<String> _newHouseholdName(AccountUser user) async {
    final local = (await _local.fetchHouseholdName()).trim();
    if (local.isNotEmpty) return local;
    final words = user.name.trim().split(RegExp(r'\s+'));
    final family = words.length > 1 ? words.last : words.first;
    return family.isEmpty ? 'My household' : '$family household';
  }

  @override
  Future<Member> inviteMember({
    required String name,
    required String email,
    required MemberRole role,
    String? code,
  }) async {
    final user = _requireUser();
    final householdId = await _householdId(user);
    final savedCode = await _remote.createInvite(
      householdId: householdId,
      userId: user.id,
      role: role,
    );
    return _local.inviteMember(
      name: name,
      email: email,
      role: role,
      code: savedCode,
    );
  }

  @override
  Future<void> updateMember(Member member) async {
    final user = _auth.currentUser;
    if (user != null && member.remoteUserId == user.id) {
      await _remote.updateProfile(
        userId: user.id,
        name: member.name,
        phone: member.phone,
      );
    }
    await _local.updateMember(member);
  }

  @override
  Future<void> joinHousehold(String code) async {
    final user = _requireUser();
    final previous = await _local.fetchRemoteHouseholdId();
    final joined = await _remote.joinWithCode(code);
    if (previous != null && previous != joined) {
      try {
        await _remote.deleteIfAlone(householdId: previous, userId: user.id);
      } on AppException {
        // Only tidying up; the join itself worked.
      }
    }
    await _pull(user, joined);
  }

  AccountUser _requireUser() =>
      _auth.currentUser ?? (throw const AppException(AppError.needsAccount));

  Future<String> _householdId(AccountUser user) async {
    final linked = await _local.fetchRemoteHouseholdId();
    if (linked != null) return linked;
    await sync();
    return (await _local.fetchRemoteHouseholdId())!;
  }

  Future<void> _pull(AccountUser user, String householdId) async {
    final household = await _remote.fetchHousehold(householdId);
    await _local.saveRemoteHousehold(id: household.id, name: household.name);
    await linkAccount(user);

    final codeOf = {
      for (final e in household.usedInvites.entries) e.value: e.key,
    };
    for (final remote in household.members) {
      final members = await _local.fetchMembers();
      final match =
          _find(members, (m) => m.remoteUserId == remote.userId) ??
          _find(
            members,
            (m) =>
                m.isPending &&
                m.inviteCode != null &&
                m.inviteCode == codeOf[remote.userId],
          ) ??
          _find(
            members,
            (m) =>
                m.isPending &&
                m.email.toLowerCase() == remote.email.toLowerCase(),
          );
      if (match == null) {
        await _local.addMember(
          name: remote.name.isEmpty ? remote.email : remote.name,
          email: remote.email,
          phone: remote.phone,
          role: remote.role,
          remoteUserId: remote.userId,
        );
        continue;
      }
      final updated = match.copyWith(
        name: remote.name.isEmpty ? null : remote.name,
        email: remote.email.isEmpty ? null : remote.email,
        phone: remote.phone.isEmpty ? null : remote.phone,
        role: remote.role,
        isPending: false,
        remoteUserId: remote.userId,
      );
      if (updated != match) await _local.updateMember(updated);
    }

    // Accounts that left (or were never in) this online household.
    final online = {for (final r in household.members) r.userId};
    for (final m in await _local.fetchMembers()) {
      final id = m.remoteUserId;
      if (m.isPending || id == null || id == user.id) continue;
      if (!online.contains(id)) await _local.removeMember(m.id);
    }
  }

  static Member? _find(List<Member> members, bool Function(Member) test) {
    for (final m in members) {
      if (test(m)) return m;
    }
    return null;
  }
}
