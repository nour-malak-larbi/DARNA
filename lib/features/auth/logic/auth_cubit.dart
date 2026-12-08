import 'package:darna_app/features/auth/data/auth_repository.dart';
import 'package:darna_app/features/auth/logic/auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Signs the user in and out. The app shows the login screens or the main
/// shell depending on this Cubit's state.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository) : super(const AuthState());

  final AuthRepository _repository;

  /// Restores a saved session, if any.
  Future<void> checkSession() async {
    final memberId = await _repository.currentMemberId();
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
    await _repository.signOut();
    emit(const AuthState(status: AuthStatus.signedOut));
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _repository.sendPasswordReset(email.trim());
      emit(const AuthState(status: AuthStatus.resetSent));
    } catch (e) {
      emit(AuthState(status: AuthStatus.failure, error: '$e'));
    }
  }

  Future<void> _run(Future<String> Function() action) async {
    emit(const AuthState(status: AuthStatus.loading));
    try {
      final memberId = await action();
      emit(AuthState(status: AuthStatus.signedIn, memberId: memberId));
    } catch (e) {
      emit(AuthState(status: AuthStatus.failure, error: '$e'));
    }
  }
}
