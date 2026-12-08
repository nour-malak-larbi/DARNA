import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

/// What went wrong, in words the screens can translate
/// (`context.l10n.error(code)`).
enum AppError {
  noConnection,
  wrongPassword,
  emailTaken,
  weakPassword,
  emailNotConfirmed,

  /// Logging in with a phone number (accounts use email).
  useEmail,
  invalidCode,
  notAllowed,
  tooManyRequests,

  /// Something that only works with an online account (Supabase keys).
  needsAccount,
  unknown,
}

/// An error the app expects and can explain. Repositories turn Supabase and
/// network errors into this with [AppException.from], so Cubits and screens
/// never see raw backend errors.
class AppException implements Exception {
  const AppException(this.code, [this.details]);

  final AppError code;

  /// The original error, for logs only (never shown to the user).
  final Object? details;

  factory AppException.from(Object error) {
    if (error is AppException) return error;
    if (_isOffline(error)) return AppException(AppError.noConnection, error);
    if (error is AuthException) return AppException(_authCode(error), error);
    if (error is PostgrestException) {
      return AppException(_databaseCode(error), error);
    }
    return AppException(AppError.unknown, error);
  }

  static AppError _authCode(AuthException e) {
    final code = e.code ?? '';
    final message = e.message.toLowerCase();
    if (code == 'invalid_credentials' || message.contains('invalid login')) {
      return AppError.wrongPassword;
    }
    if (code == 'user_already_exists' ||
        code == 'email_exists' ||
        message.contains('already registered')) {
      return AppError.emailTaken;
    }
    if (e is AuthWeakPasswordException || code == 'weak_password') {
      return AppError.weakPassword;
    }
    if (code == 'email_not_confirmed') return AppError.emailNotConfirmed;
    if (code.startsWith('over_') || e.statusCode == '429') {
      return AppError.tooManyRequests;
    }
    return AppError.unknown;
  }

  static AppError _databaseCode(PostgrestException e) {
    if (e.message.contains('Invalid or expired invitation code')) {
      return AppError.invalidCode;
    }
    // 42501: blocked by a security rule.
    if (e.code == '42501') return AppError.notAllowed;
    return AppError.unknown;
  }

  /// No internet, DNS failure or timeout. Matched by name so this file does
  /// not need `dart:io` (which the web build lacks).
  static bool _isOffline(Object e) {
    if (e is AuthRetryableFetchException || e is TimeoutException) return true;
    final text = '${e.runtimeType} $e';
    return text.contains('SocketException') ||
        text.contains('ClientException') ||
        text.contains('Failed host lookup') ||
        text.contains('Connection refused') ||
        text.contains('Network is unreachable');
  }

  @override
  String toString() => 'AppException($code${details == null ? '' : ': $details'})';
}
