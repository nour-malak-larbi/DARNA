import 'dart:async';

import 'package:darna_app/core/utils/app_exception.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  AppError code(Object e) => AppException.from(e).code;

  test('Supabase Auth errors', () {
    expect(
      code(const AuthApiException('Invalid login credentials',
          statusCode: '400', code: 'invalid_credentials')),
      AppError.wrongPassword,
    );
    expect(
      code(const AuthApiException('User already registered',
          statusCode: '422', code: 'user_already_exists')),
      AppError.emailTaken,
    );
    expect(
      code(const AuthApiException('Email not confirmed',
          statusCode: '400', code: 'email_not_confirmed')),
      AppError.emailNotConfirmed,
    );
    expect(
      code(const AuthApiException('rate limit',
          statusCode: '429', code: 'over_email_send_rate_limit')),
      AppError.tooManyRequests,
    );
  });

  test('database errors', () {
    expect(
      code(const PostgrestException(
          message: 'Invalid or expired invitation code', code: 'P0001')),
      AppError.invalidCode,
    );
    expect(
      code(const PostgrestException(
          message: 'new row violates row-level security policy',
          code: '42501')),
      AppError.notAllowed,
    );
  });

  test('no internet', () {
    expect(code(AuthRetryableFetchException()), AppError.noConnection);
    expect(code(TimeoutException('slow')), AppError.noConnection);
    expect(
      code(Exception('SocketException: Failed host lookup: x.supabase.co')),
      AppError.noConnection,
    );
  });

  test('anything else is unknown; an AppException stays as it is', () {
    expect(code(StateError('boom')), AppError.unknown);
    const e = AppException(AppError.invalidCode);
    expect(identical(AppException.from(e), e), isTrue);
  });
}
