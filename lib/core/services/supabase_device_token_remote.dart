import 'package:darna_app/core/services/device_token_remote.dart';
import 'package:darna_app/core/utils/app_exception.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// [DeviceTokenRemote] on the Supabase `device_tokens` table (migration 5).
class SupabaseDeviceTokenRemote implements DeviceTokenRemote {
  SupabaseDeviceTokenRemote(this._client);

  final SupabaseClient _client;

  @override
  Future<void> save(
    String token, {
    String platform = 'android',
    String language = 'en',
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;
    try {
      await _client.from('device_tokens').upsert({
        'token': token,
        'user_id': userId,
        'platform': platform,
        'language': language,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      });
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<void> remove(String token) async {
    if (_client.auth.currentUser == null) return;
    try {
      await _client.from('device_tokens').delete().eq('token', token);
    } catch (e) {
      throw AppException.from(e);
    }
  }
}
