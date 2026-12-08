import 'package:darna_app/core/utils/app_exception.dart';
import 'package:darna_app/features/auth/data/auth_gateway.dart';
import 'package:darna_app/features/auth/data/auth_repository.dart';
import 'package:darna_app/features/family/data/synced_family_repository.dart';
import 'package:flutter/foundation.dart';

/// Real accounts (Supabase Auth through [AuthGateway]).
///
/// - The password is checked online; a wrong one gives
///   `AppError.wrongPassword`.
/// - Registering creates the account, then its household online (the
///   backend makes the user its owner).
/// - The session is saved on the phone and restored at start-up, even
///   offline.
/// - The account is linked to a member on the phone, whose id is returned.
class OnlineAuthRepository implements AuthRepository {
  OnlineAuthRepository(this._gateway, this._family);

  final AuthGateway _gateway;
  final SyncedFamilyRepository _family;

  @override
  Future<String?> currentMemberId() async {
    final user = _gateway.currentUser;
    return user == null ? null : _family.linkAccount(user);
  }

  @override
  Future<String> signIn({
    required String login,
    required String password,
  }) async {
    final email = login.trim().toLowerCase();
    // Accounts use email; phone sign-in would need an SMS provider.
    if (!email.contains('@')) throw const AppException(AppError.useEmail);
    final user = await _gateway.signIn(email: email, password: password);
    return _afterSignIn(user);
  }

  @override
  Future<String> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final address = email.trim().toLowerCase();
    if (!address.contains('@')) throw const AppException(AppError.useEmail);
    final user = await _gateway.signUp(
      name: name.trim(),
      email: address,
      password: password,
    );
    return _afterSignIn(user);
  }

  /// Links the account and fetches (or, after sign-up, creates) its
  /// household. If that fails, the account is still signed in: the next
  /// household load ([SyncedFamilyRepository.sync]) tries again.
  Future<String> _afterSignIn(AccountUser user) async {
    final memberId = await _family.linkAccount(user);
    try {
      await _family.sync();
    } on AppException catch (e) {
      // Retried by FamilyCubit.load.
      debugPrint('OnlineAuthRepository: household not synced yet: $e');
    }
    return memberId;
  }

  @override
  Future<void> signOut() => _gateway.signOut();

  @override
  Future<void> sendPasswordReset(String email) =>
      _gateway.sendPasswordReset(email.trim().toLowerCase());
}
