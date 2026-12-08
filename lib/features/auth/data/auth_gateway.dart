import 'package:equatable/equatable.dart';

/// A signed-in online account.
class AccountUser extends Equatable {
  const AccountUser({required this.id, required this.email, this.name = ''});

  final String id;
  final String email;
  final String name;

  @override
  List<Object?> get props => [id, email, name];
}

/// The online account service (Supabase Auth in the app, a fake in tests).
///
/// Errors are thrown as `AppException`.
abstract class AuthGateway {
  /// The saved session's account, or null when signed out.
  AccountUser? get currentUser;

  Future<AccountUser> signIn({required String email, required String password});

  /// Creates the account and signs in. Throws `AppError.emailNotConfirmed`
  /// when the project still asks new users to confirm their email.
  Future<AccountUser> signUp({
    required String name,
    required String email,
    required String password,
  });

  Future<void> signOut();

  Future<void> sendPasswordReset(String email);
}
