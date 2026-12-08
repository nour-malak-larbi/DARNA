import 'package:darna_app/core/utils/app_exception.dart';
import 'package:darna_app/features/auth/data/auth_gateway.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// [AuthGateway] on Supabase Auth. The session is saved on the phone by
/// `supabase_flutter`, so it is restored when the app reopens.
class SupabaseAuthGateway implements AuthGateway {
  SupabaseAuthGateway(this._client);

  final SupabaseClient _client;

  GoTrueClient get _auth => _client.auth;

  @override
  AccountUser? get currentUser {
    final user = _auth.currentUser;
    return user == null ? null : _toAccount(user);
  }

  @override
  Future<AccountUser> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final response =
          await _auth.signInWithPassword(email: email, password: password);
      return _toAccount(response.user!);
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<AccountUser> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final AuthResponse response;
    try {
      // The database trigger copies full_name into `profiles`.
      response = await _auth.signUp(
        email: email,
        password: password,
        data: {'full_name': name},
      );
    } catch (e) {
      throw AppException.from(e);
    }
    // No session: "Confirm email" is still on in the Supabase project.
    if (response.session == null || response.user == null) {
      throw const AppException(AppError.emailNotConfirmed);
    }
    return _toAccount(response.user!);
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (_) {
      // Offline: the local session is cleared anyway.
    }
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.resetPasswordForEmail(email);
    } catch (e) {
      throw AppException.from(e);
    }
  }

  static AccountUser _toAccount(User user) => AccountUser(
        id: user.id,
        email: user.email ?? '',
        name: (user.userMetadata?['full_name'] as String?) ?? '',
      );
}
