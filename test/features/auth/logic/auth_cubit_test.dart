import 'package:bloc_test/bloc_test.dart';
import 'package:darna_app/core/database/seed_data.dart';
import 'package:darna_app/core/utils/app_exception.dart';
import 'package:darna_app/features/auth/data/auth_repository.dart';
import 'package:darna_app/features/auth/data/in_memory_auth_repository.dart';
import 'package:darna_app/features/auth/logic/auth_cubit.dart';
import 'package:darna_app/features/auth/logic/auth_state.dart';
import 'package:darna_app/features/family/data/in_memory_family_repository.dart';
import 'package:darna_app/features/family/data/models/member.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late InMemoryFamilyRepository family;

  setUp(() => family = InMemoryFamilyRepository(
        householdName: SeedData.householdName,
        members: SeedData.members(),
      ));

  AuthCubit build() => AuthCubit(InMemoryAuthRepository(family));
  Member member(String id) => family.members.firstWhere((m) => m.id == id);

  blocTest<AuthCubit, AuthState>(
    'starts signed out',
    build: build,
    act: (c) => c.checkSession(),
    expect: () => [const AuthState(status: AuthStatus.signedOut)],
  );

  blocTest<AuthCubit, AuthState>(
    'signIn with a member email becomes that member',
    build: build,
    act: (c) => c.signIn(login: ' Omar.Larbi@example.com ', password: 'x'),
    expect: () => [
      const AuthState(status: AuthStatus.loading),
      const AuthState(status: AuthStatus.signedIn, memberId: 'm2'),
    ],
  );

  test('signIn with an unknown email names the owner from it', () async {
    final cubit = build();
    await cubit.signIn(login: 'sara.k@x.dz', password: 'x');
    expect(cubit.state.memberId, 'm1');
    expect(member('m1').name, 'Sara K');
    expect(member('m1').email, 'sara.k@x.dz');
    expect(member('m1').role, MemberRole.owner);
  });

  test('signIn with a phone number keeps the owner as is', () async {
    final cubit = build();
    await cubit.signIn(login: '+213 555 0148', password: 'x');
    expect(cubit.state.memberId, 'm1');
    expect(member('m1').name, 'Maya Larbi');
  });

  test('register takes the owner seat with the typed name', () async {
    final cubit = build();
    await cubit.register(
      name: '  Nour Larbi ',
      email: 'Nour@darna.dz',
      password: 'x',
    );
    expect(cubit.state.isSignedIn, isTrue);
    expect(member('m1').name, 'Nour Larbi');
    expect(member('m1').email, 'nour@darna.dz');
  });

  blocTest<AuthCubit, AuthState>(
    'signOut ends the session',
    build: build,
    seed: () => const AuthState(status: AuthStatus.signedIn, memberId: 'm2'),
    act: (c) => c.signOut(),
    expect: () => [const AuthState(status: AuthStatus.signedOut)],
  );

  blocTest<AuthCubit, AuthState>(
    'sendPasswordReset reports that the email was sent',
    build: build,
    act: (c) => c.sendPasswordReset('maya.larbi@example.com'),
    expect: () => [
      const AuthState(status: AuthStatus.loading),
      const AuthState(status: AuthStatus.resetSent),
    ],
  );

  blocTest<AuthCubit, AuthState>(
    'a failure becomes an error code, not an exception',
    build: () => AuthCubit(_FailingAuth(const AppException(AppError.wrongPassword))),
    act: (c) => c.signIn(login: 'a@b.dz', password: 'x'),
    expect: () => [
      const AuthState(status: AuthStatus.loading),
      const AuthState(status: AuthStatus.failure, error: AppError.wrongPassword),
    ],
  );

  blocTest<AuthCubit, AuthState>(
    'an unexpected error is reported as unknown',
    build: () => AuthCubit(_FailingAuth(StateError('boom'))),
    act: (c) => c.register(name: 'A', email: 'a@b.dz', password: 'x'),
    expect: () => [
      const AuthState(status: AuthStatus.loading),
      const AuthState(status: AuthStatus.failure, error: AppError.unknown),
    ],
  );

  blocTest<AuthCubit, AuthState>(
    'clearError goes back to signed out',
    build: build,
    seed: () => const AuthState(
        status: AuthStatus.failure, error: AppError.noConnection),
    act: (c) => c.clearError(),
    expect: () => [const AuthState(status: AuthStatus.signedOut)],
  );
}

class _FailingAuth implements AuthRepository {
  _FailingAuth(this.error);

  final Object error;

  @override
  Future<String?> currentMemberId() async => null;

  @override
  Future<String> signIn({required String login, required String password}) =>
      Future.error(error);

  @override
  Future<String> register({
    required String name,
    required String email,
    required String password,
  }) =>
      Future.error(error);

  @override
  Future<void> signOut() async {}

  @override
  Future<void> sendPasswordReset(String email) => Future.error(error);
}
