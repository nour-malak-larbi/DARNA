import 'package:darna_app/core/utils/app_exception.dart';
import 'package:darna_app/features/auth/data/auth_repository.dart';
import 'package:darna_app/features/auth/logic/auth_state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Signs the user in and out. The app shows the login screens or the main
/// shell depending on this Cubit's state. Failures become
/// [AuthStatus.failure] with an [AppError] the screens translate; nothing
/// is thrown to the screens.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository) : super(const AuthState());

  final AuthRepository _repository;

  /// Restores a saved session, if any.
  Future<void> checkSession() async {
    String? memberId;
    try {
      memberId = await _repository.currentMemberId();
    } catch (_) {
      memberId = null;
    }
    emit(memberId == null
        ? const AuthState(status: AuthStatus.signedOut)
        : AuthState(status: AuthStatus.signedIn, memberId: memberId));
  }

  Future<void> signIn({required String login, required String password}) =>
      _run(() => _repository.signIn(login: login, password: password));

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) =>
      _run(() => _repository.register(
            name: name,
            email: email,
            password: password,
          ));

  Future<void> signOut() async {
    try {
      await _repository.signOut();
    } catch (_) {
      // Signed out on this phone anyway.
    }
    emit(const AuthState(status: AuthStatus.signedOut));
  }

  Future<void> sendPasswordReset(String email) async {
    emit(const AuthState(status: AuthStatus.loading));
    try {
      await _repository.sendPasswordReset(email.trim());
      emit(const AuthState(status: AuthStatus.resetSent));
    } catch (e) {
      _fail(e);
    }
  }

  /// Back to signed out without an error (e.g. leaving a screen that
  /// showed one).
  void clearError() {
    if (state.status == AuthStatus.failure ||
        state.status == AuthStatus.resetSent) {
      emit(const AuthState(status: AuthStatus.signedOut));
    }
  }

  Future<void> _run(Future<String> Function() action) async {
    emit(const AuthState(status: AuthStatus.loading));
    try {
      final memberId = await action();
      emit(AuthState(status: AuthStatus.signedIn, memberId: memberId));
    } catch (e) {
      _fail(e);
    }
  }

  void _fail(Object e) {
    final error = AppException.from(e);
    // The real cause, for the developer (the screen shows a short message).
    debugPrint('AuthCubit: $error');
    emit(AuthState(status: AuthStatus.failure, error: error.code));
  }
}
