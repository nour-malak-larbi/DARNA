/// Where the signed-in account's push tokens are kept online (the
/// `device_tokens` table), so a server can later send it reminders.
/// Each account can see and change only its own tokens.
abstract class DeviceTokenRemote {
  /// Saves [token] for the signed-in account. Does nothing when signed out.
  Future<void> save(String token, {String platform = 'android'});

  /// Forgets [token] (on log out, so the next account on this phone does
  /// not receive the previous one's messages).
  Future<void> remove(String token);
}
