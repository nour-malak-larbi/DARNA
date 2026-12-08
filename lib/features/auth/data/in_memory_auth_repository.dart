import 'package:darna_app/features/auth/data/auth_repository.dart';
import 'package:darna_app/features/family/data/family_repository.dart';

/// Demo sign-in with no password check, on the household in [FamilyRepository]
/// (memory or the local database). The session itself is kept in memory;
/// real accounts come with Supabase in Phase 6.
///
/// - A member's email or phone signs in as that member.
/// - Any other email takes over the owner seat, named from the email.
/// - Registering takes over the owner seat with the typed name.
class InMemoryAuthRepository implements AuthRepository {
  InMemoryAuthRepository(this._family);

  final FamilyRepository _family;
  String? _memberId;

  @override
  Future<String?> currentMemberId() async => _memberId;

  @override
  Future<String> signIn({
    required String login,
    required String password,
  }) async {
    final wanted = login.trim().toLowerCase();
    final members = await _family.fetchMembers();
    final match = members.where((m) =>
        !m.isPending &&
        (m.email.toLowerCase() == wanted ||
            (m.phone.isNotEmpty &&
                m.phone.replaceAll(' ', '') == wanted.replaceAll(' ', ''))));
    if (match.isNotEmpty) return _memberId = match.first.id;

    final owner = members.first;
    if (wanted.contains('@')) {
      await _family.updateMember(
        owner.copyWith(name: _nameFromEmail(wanted), email: wanted),
      );
    }
    return _memberId = owner.id;
  }

  @override
  Future<String> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final owner = (await _family.fetchMembers()).first;
    await _family.updateMember(owner.copyWith(
      name: name.trim(),
      email: email.trim().toLowerCase(),
    ));
    return _memberId = owner.id;
  }

  @override
  Future<void> signOut() async => _memberId = null;

  @override
  Future<void> sendPasswordReset(String email) async {}

  /// `sara.k@x.dz` -> `Sara K`.
  static String _nameFromEmail(String email) => email
      .split('@')
      .first
      .split(RegExp(r'[._\-+]+'))
      .where((p) => p.isNotEmpty)
      .map((p) => p[0].toUpperCase() + p.substring(1))
      .join(' ');
}
