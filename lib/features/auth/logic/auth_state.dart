import 'package:darna_app/core/utils/app_exception.dart';
import 'package:equatable/equatable.dart';

enum AuthStatus {
  /// The saved session has not been checked yet.
  unknown,
  signedOut,
  loading,
  signedIn,
  failure,

  /// A password-reset email was sent.
  resetSent,
}

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.memberId,
    this.error,
  });

  final AuthStatus status;

  /// The member linked to the signed-in account.
  final String? memberId;

  /// Why the last action failed (shown translated on the login screens).
  final AppError? error;

  bool get isSignedIn => status == AuthStatus.signedIn;
  bool get isLoading => status == AuthStatus.loading;

  @override
  List<Object?> get props => [status, memberId, error];
}
