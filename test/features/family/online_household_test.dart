import 'package:darna_app/core/utils/app_exception.dart';
import 'package:darna_app/features/auth/logic/auth_state.dart';
import 'package:darna_app/features/family/data/models/member.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_backend.dart';
import '../../helpers/pump_app.dart';

/// Real accounts and the online household (Phase 6), on a pretend backend.
void main() {
  late FakeServer server;

  setUp(() => server = FakeServer());

  /// A phone on [server] with the demo data, signed out.
  Future<TestHousehold> phone() async {
    final store = TestHousehold.seeded(backend: server.phone());
    await store.ready;
    return store;
  }

  Future<TestHousehold> registered(String name, String email) async {
    final store = await phone();
    await store.auth.register(name: name, email: email, password: 'secret123');
    await store.family.load();
    return store;
  }

  group('accounts', () {
    test('register creates the account and its household online', () async {
      final a = await registered('Amina Benali', 'amina@x.dz');

      expect(a.auth.state.status, AuthStatus.signedIn);
      // The phone started empty: the account is its only member.
      expect(a.members, hasLength(1));
      expect(a.auth.state.memberId, a.me.id);
      expect(a.me.role, MemberRole.owner);
      expect(a.me.name, 'Amina Benali');
      expect(a.me.email, 'amina@x.dz');
      expect(a.me.remoteUserId, server.accounts['amina@x.dz']!.id);

      expect(server.households, hasLength(1));
      final household = server.households.keys.single;
      expect(server.roleOf(household, a.me.remoteUserId!), MemberRole.owner);
    });

    test('log in checks the password', () async {
      await registered('Amina', 'amina@x.dz');
      final p = await phone();

      await p.auth.signIn(login: 'amina@x.dz', password: 'wrong');
      expect(p.auth.state.status, AuthStatus.failure);
      expect(p.auth.state.error, AppError.wrongPassword);

      await p.auth.signIn(login: ' Amina@X.dz ', password: 'secret123');
      expect(p.auth.state.status, AuthStatus.signedIn);
    });

    test('logging in with a phone number asks for the email', () async {
      final p = await phone();
      await p.auth.signIn(login: '0555 12 34 56', password: 'secret123');
      expect(p.auth.state.error, AppError.useEmail);
    });

    test('an email already used gives a clear error', () async {
      await registered('Amina', 'amina@x.dz');
      final p = await phone();
      await p.auth.register(
          name: 'Other', email: 'amina@x.dz', password: 'secret123');
      expect(p.auth.state.error, AppError.emailTaken);
    });

    test('with "Confirm email" still on, sign-up explains it', () async {
      server.confirmEmail = true;
      final p = await phone();
      await p.auth.register(
          name: 'Amina', email: 'amina@x.dz', password: 'secret123');
      expect(p.auth.state.error, AppError.emailNotConfirmed);
    });

    test('the session is restored when the app reopens', () async {
      final backend = server.phone();
      final first = TestHousehold.seeded(backend: backend);
      await first.ready;
      await first.auth.register(
          name: 'Amina', email: 'amina@x.dz', password: 'secret123');

      // Same phone (same saved session), app started again.
      final reopened = TestHousehold.seeded(backend: backend);
      await reopened.ready;
      expect(reopened.auth.state.status, AuthStatus.signedIn);
      await reopened.family.load();
      expect(reopened.me.name, 'Amina');
      expect(reopened.auth.state.memberId, reopened.me.id);
    });

    test('log out ends the session', () async {
      final a = await registered('Amina', 'amina@x.dz');
      await a.auth.signOut();
      expect(a.auth.state.status, AuthStatus.signedOut);
      expect(a.deps.auth.currentMemberId(), completion(isNull));
    });

    test('forgot password sends the reset email', () async {
      final p = await phone();
      await p.auth.sendPasswordReset(' amina@x.dz ');
      expect(p.auth.state.status, AuthStatus.resetSent);
      expect(server.resetRequests, ['amina@x.dz']);
    });

    test('offline, log in shows "No connection"', () async {
      final p = await phone();
      server.offline = true;
      await p.auth.signIn(login: 'amina@x.dz', password: 'secret123');
      expect(p.auth.state.error, AppError.noConnection);
    });
  });

  group('invite and join', () {
    test('an invitation is saved online with the same code', () async {
      final a = await registered('Amina', 'amina@x.dz');
      final invited =
          await a.family.inviteMember(name: 'Karim', email: 'karim@x.dz');

      expect(invited.isPending, isTrue);
      expect(server.invites.keys, [invited.inviteCode]);
      expect(a.members.last.inviteCode, invited.inviteCode);
    });

    test('two phones: B joins A with the code, both list each other',
        () async {
      final a = await registered('Amina Benali', 'amina@x.dz');
      final householdOfA = server.households.keys.single;
      final invite =
          await a.family.inviteMember(name: 'Karim', email: 'karim@x.dz');
      final b = await registered('Karim Haddad', 'karim.h@x.dz');
      expect(server.households, hasLength(2));

      final name = await b.family.joinHousehold(invite.inviteCode!);

      // Phone B: in A's household now, A listed as owner.
      expect(name, a.family.state.householdName);
      expect(b.me.role, MemberRole.member);
      final aOnB = b.members.where((m) => m.remoteUserId == a.me.remoteUserId);
      expect(aOnB.single.name, 'Amina Benali');
      expect(aOnB.single.role, MemberRole.owner);
      // B's empty sign-up household was removed online.
      expect(server.households.keys, [householdOfA]);

      // Phone A: the pending invitation became Karim's real account.
      await a.family.load();
      final karimOnA = a.members.firstWhere((m) => m.id == invite.id);
      expect(karimOnA.isPending, isFalse);
      expect(karimOnA.name, 'Karim Haddad');
      expect(karimOnA.remoteUserId, b.me.remoteUserId);
      expect(a.family.state.pendingInviteCount, 0);
    });

    test('a code cannot be used twice', () async {
      final a = await registered('Amina', 'amina@x.dz');
      final invite =
          await a.family.inviteMember(name: 'Karim', email: 'karim@x.dz');
      final b = await registered('Karim', 'karim@x.dz');
      await b.family.joinHousehold(invite.inviteCode!);

      final c = await registered('Yasmine', 'yasmine@x.dz');
      await expectLater(
        c.family.joinHousehold(invite.inviteCode!),
        throwsA(isA<AppException>()
            .having((e) => e.code, 'code', AppError.invalidCode)),
      );
    });

    test('a plain member cannot invite', () async {
      final a = await registered('Amina', 'amina@x.dz');
      final invite =
          await a.family.inviteMember(name: 'Karim', email: 'karim@x.dz');
      final b = await registered('Karim', 'karim@x.dz');
      await b.family.joinHousehold(invite.inviteCode!);

      await expectLater(
        b.family.inviteMember(name: 'Lina', email: 'lina@x.dz'),
        throwsA(isA<AppException>()
            .having((e) => e.code, 'code', AppError.notAllowed)),
      );
    });

    test('without an online account, joining explains why', () async {
      final demo = TestHousehold.seeded();
      await demo.ready;
      await expectLater(
        demo.family.joinHousehold('DARNA-T1'),
        throwsA(isA<AppException>()
            .having((e) => e.code, 'code', AppError.needsAccount)),
      );
    });
  });

  group('offline', () {
    test('the household still loads from the phone', () async {
      final a = await registered('Amina', 'amina@x.dz');
      server.offline = true;
      await a.family.load();
      expect(a.family.state.status.isLoaded, isTrue);
      expect(a.me.name, 'Amina');
    });

    test('inviting fails cleanly and adds nothing', () async {
      final a = await registered('Amina', 'amina@x.dz');
      final before = a.members.length;
      server.offline = true;
      await expectLater(
        a.family.inviteMember(name: 'Karim', email: 'karim@x.dz'),
        throwsA(isA<AppException>()
            .having((e) => e.code, 'code', AppError.noConnection)),
      );
      expect(a.members.length, before);
    });

    test('a profile change is saved online, or not at all', () async {
      final a = await registered('Amina', 'amina@x.dz');
      await a.family.updateProfile(
          name: 'Amina B.', email: 'amina@x.dz', phone: '0555 11 22 33');
      final id = a.me.remoteUserId!;
      expect(server.profiles[id]!.name, 'Amina B.');
      expect(server.profiles[id]!.phone, '0555 11 22 33');

      server.offline = true;
      await expectLater(
        a.family.updateProfile(
            name: 'Changed', email: 'amina@x.dz', phone: ''),
        throwsA(isA<AppException>()),
      );
      expect(a.me.name, 'Amina B.');
    });
  });
}
