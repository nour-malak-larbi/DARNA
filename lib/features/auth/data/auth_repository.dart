/// Signs people in and out.
///
/// A signed-in account is linked to one household member; methods return
/// that member's id.
abstract class AuthRepository {
  /// The member id of the current session, or null when signed out.
  Future<String?> currentMemberId();

  /// [login] is an email address or a phone number.
  Future<String> signIn({required String login, required String password});

  Future<String> register({
    required String name,
    required String email,
    required String password,
  });

  Future<void> signOut();

  Future<void> sendPasswordReset(String email);
}
