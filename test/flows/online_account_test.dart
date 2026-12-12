import 'package:darna_app/features/family/presentation/screens/family_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_backend.dart';
import '../helpers/fake_notifications.dart';
import '../helpers/pump_app.dart';

/// The login, join and invite screens with real accounts (pretend backend).
void main() {
  late FakeServer server;

  setUp(() => server = FakeServer());

  Future<TestHousehold> pumpSignedOutApp(WidgetTester tester,
      {String? language}) async {
    final store = TestHousehold.seeded(backend: server.phone());
    await store.ready;
    if (language != null) await store.settings.setLocale(language);
    tester.view.physicalSize = const Size(430 * 3, 932 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(store.app());
    await tester.pumpAndSettle();
    return store;
  }

  Future<void> logIn(WidgetTester tester, String login, String button,
      String email, String password) async {
    await tester.tap(find.text(login));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), email);
    await tester.enterText(find.byType(TextField).at(1), password);
    await tester.tap(find.text(button));
    await tester.pumpAndSettle();
  }

  Future<TestHousehold> registeredStore(String name, String email) async {
    final store = TestHousehold.seeded(backend: server.phone());
    await store.ready;
    await store.auth.register(name: name, email: email, password: 'secret123');
    await store.family.load();
    return store;
  }

  testWidgets('a wrong password shows a clear message, then logs in',
      (tester) async {
    await registeredStore('Amina', 'amina@x.dz');
    await pumpSignedOutApp(tester);

    await logIn(tester, 'Log In', 'Log In', 'amina@x.dz', 'wrong-pass');
    expect(find.text('Wrong email or password.'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(1), 'secret123');
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();
    expect(find.text('Your services'), findsOneWidget);
  });

  testWidgets('offline, login says so in the app language', (tester) async {
    await pumpSignedOutApp(tester, language: 'fr');
    server.offline = true;

    await logIn(tester, 'Se connecter', 'Se connecter', 'amina@x.dz',
        'secret123');
    expect(
      find.text('Pas de connexion. Vérifiez votre internet et réessayez.'),
      findsOneWidget,
    );
  });

  testWidgets('the error is gone after going back', (tester) async {
    await pumpSignedOutApp(tester);
    await logIn(tester, 'Log In', 'Log In', 'nobody@x.dz', 'secret123');
    expect(find.byKey(const ValueKey('auth-error')), findsOneWidget);

    await tester.tap(find.text('New to Darna? Create an account'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('auth-error')), findsNothing);
  });

  testWidgets('Family Space links to joining a household', (tester) async {
    var opened = false;
    await pumpWithStore(
      tester,
      FamilySpaceScreen(onJoin: () => opened = true),
    );
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('family-join')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(const ValueKey('family-join')));
    expect(opened, isTrue);
  });

  testWidgets('joining with a code, and with a wrong one', (tester) async {
    final a = await registeredStore('Amina Benali', 'amina@x.dz');
    final invite =
        await a.family.inviteMember(name: 'Karim', email: 'karim@x.dz');
    final b = await registeredStore('Karim', 'karim@x.dz');
    String? joined;
    await pumpWithStore(
      tester,
      JoinHouseholdScreen(onJoined: (h) => joined = h),
      store: b,
    );

    await tester.tap(find.text('Join household'));
    await tester.pumpAndSettle();
    expect(find.text('Enter the invite code.'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'DARNA-NOPE');
    await tester.tap(find.text('Join household'));
    await tester.pumpAndSettle();
    expect(find.text('This code is wrong, expired or already used.'),
        findsOneWidget);

    await tester.enterText(
        find.byType(TextField), invite.inviteCode!.toLowerCase());
    await tester.tap(find.text('Join household'));
    await tester.pumpAndSettle();
    expect(joined, a.family.state.householdName);
    expect(b.members.any((m) => m.name == 'Amina Benali'), isTrue);
  });

  testWidgets('inviting offline shows "No connection" and stays on the form',
      (tester) async {
    final a = await registeredStore('Amina', 'amina@x.dz');
    await pumpWithStore(tester, const InviteMemberScreen(), store: a);
    server.offline = true;

    await tester.enterText(
        find.byKey(const ValueKey('invite-name')), 'Karim');
    await tester.enterText(
        find.byKey(const ValueKey('invite-email')), 'karim@x.dz');
    await tester.ensureVisible(find.text('Create invitation'));
    await tester.tap(find.text('Create invitation'));
    await tester.pumpAndSettle();

    expect(find.text('No connection. Check your internet and try again.'),
        findsOneWidget);
    expect(find.text('Create invitation'), findsOneWidget);
  });

  testWidgets('a "someone joined" message updates the household while open',
      (tester) async {
    final push = FakeNotificationService();
    final amina =
        TestHousehold.seeded(backend: server.phone(), notifications: push);
    await amina.ready;
    await amina.auth.register(
        name: 'Amina Benali', email: 'amina@x.dz', password: 'secret123');
    await amina.family.load();
    final code = (await amina.inviteMember(
            name: 'Karim', email: 'karim@x.dz'))
        .inviteCode!;
    tester.view.physicalSize = const Size(430 * 3, 932 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(amina.app());
    await tester.pumpAndSettle();

    // Karim joins from his own phone.
    final karim = await registeredStore('Karim Haddad', 'karim@x.dz');
    await karim.family.joinHousehold(code);
    expect(amina.members.map((m) => m.name), isNot(contains('Karim Haddad')));

    // The server's push arrives while Amina has the app open.
    push.receiveHouseholdUpdate();
    await tester.pumpAndSettle();
    expect(amina.members.map((m) => m.name), contains('Karim Haddad'));
    expect(amina.members.where((m) => m.isPending), isEmpty);
  });
}
