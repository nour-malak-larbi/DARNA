/// Where the signed-in account's push tokens are kept online (the
/// `device_tokens` table), so a server can later send it reminders.
/// Each account can see and change only its own tokens.
abstract class DeviceTokenRemote {
  /// Saves [token] for the signed-in account, with the app's [language]
  /// (`en`, `fr` or `ar`) so server messages come in it. Does nothing when
  /// signed out.
  Future<void> save(
    String token, {
    String platform = 'android',
    String language = 'en',
  });

  /// Forgets [token] (on log out, so the next account on this phone does
  /// not receive the previous one's messages).
  Future<void> remove(String token);
}
