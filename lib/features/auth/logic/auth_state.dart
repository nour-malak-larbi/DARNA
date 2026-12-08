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
  final String? error;

  bool get isSignedIn => status == AuthStatus.signedIn;

  @override
  List<Object?> get props => [status, memberId, error];
}
