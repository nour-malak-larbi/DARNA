import 'package:darna_app/data/demo_store.dart';
import 'package:darna_app/app.dart';
import 'package:darna_app/features/profile/presentation/screens/profile_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_app.dart';

Finder _field(String key) => find.byKey(ValueKey(key));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<DemoStore> _startApp(WidgetTester tester) async {
  tester.view.physicalSize = const Size(430 * 3, 932 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  final store = DemoStore.seeded();
  await tester.pumpWidget(DarnaApp(store: store));
  await tester.pumpAndSettle();
  return store;
}

Future<void> _logIn(WidgetTester tester, String email) async {
  await _tap(tester, find.text('Log In'));
  await tester.enterText(find.byType(TextField).at(0), email);
  await tester.enterText(find.byType(TextField).at(1), 'secret123');
  await _tap(tester, find.text('Log In'));
}

Future<void> _logOut(WidgetTester tester) async {
  await _tap(tester, find.text('Profile'));
  await _tap(tester, find.text('Settings'));
  await _tap(tester, find.text('Log Out'));
  await _tap(tester, find.text('Log Out').last);
}

void main() {
  testWidgets('login screen no longer assumes a name', (tester) async {
    await _startApp(tester);
    await _tap(tester, find.text('Log In'));

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.textContaining('Nour'), findsNothing);
  });

  testWidgets('logging in as a member shows their name everywhere',
      (tester) async {
    await _startApp(tester);
    await _logIn(tester, 'omar.larbi@example.com');

    expect(find.text('Omar'), findsOneWidget); // Home greeting

    await _tap(tester, find.text('Profile'));
    expect(find.text('Omar Larbi'), findsOneWidget);
    expect(find.text('omar.larbi@example.com'), findsOneWidget);
    expect(find.text('Admin'), findsOneWidget);
  });

  testWidgets('registering uses the typed name', (tester) async {
    await _startApp(tester);
    await _tap(tester, find.text('Get Started'));

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Nour Larbi');
    await tester.enterText(fields.at(1), 'nour@darna.dz');
    await tester.enterText(fields.at(2), 'secret123');
    await tester.enterText(fields.at(3), 'secret123');
    await _tap(tester, find.text('Create account'));

    expect(find.text('Nour'), findsOneWidget);
    await _tap(tester, find.text('Family'));
    expect(find.text('Nour Larbi'), findsOneWidget);
    expect(find.text('Maya Larbi'), findsNothing);
  });

  testWidgets('log out, then log in as someone else', (tester) async {
    await _startApp(tester);
    await _logIn(tester, 'maya.larbi@example.com');
    expect(find.text('Maya'), findsOneWidget);

    await _logOut(tester);
    await _logIn(tester, 'sara.k@x.dz');

    expect(find.text('Sara'), findsOneWidget);
    await _tap(tester, find.text('Profile'));
    expect(find.text('Sara K'), findsOneWidget);
    expect(find.textContaining('Maya'), findsNothing);
  });

  group('Edit profile', () {
    testWidgets('saves and updates every screen', (tester) async {
      final store = await _startApp(tester);
      await _logIn(tester, 'maya.larbi@example.com');
      await _tap(tester, find.text('Profile'));

      await _tap(tester, find.text('Edit Profile'));
      await tester.enterText(_field('profile-name'), 'Mayssa Larbi');
      await tester.enterText(_field('profile-phone'), '+213 661 22 33 44');
      await _tap(tester, find.text('Save'));

      expect(find.text('Profile saved'), findsOneWidget);
      expect(find.text('Mayssa Larbi'), findsOneWidget);
      expect(find.text('+213 661 22 33 44'), findsOneWidget);
      expect(store.me.name, 'Mayssa Larbi');

      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Home'));
      expect(find.text('Mayssa'), findsOneWidget);
    });

    testWidgets('validates name and email', (tester) async {
      final store = await pumpWithStore(tester, const ProfileScreen());

      await _tap(tester, find.text('Edit Profile'));
      await tester.enterText(_field('profile-name'), '  ');
      await tester.enterText(_field('profile-email'), 'maya');
      await _tap(tester, find.text('Save'));
      expect(find.text('Enter your name.'), findsOneWidget);
      expect(find.text('Enter a valid email address.'), findsOneWidget);

      await tester.enterText(_field('profile-name'), 'Maya');
      await tester.enterText(_field('profile-email'), 'omar.larbi@example.com');
      await _tap(tester, find.text('Save'));
      expect(find.text('This email belongs to another member.'),
          findsOneWidget);

      expect(store.me.name, 'Maya Larbi');
    });

    testWidgets('cancel keeps the profile unchanged', (tester) async {
      final store = await pumpWithStore(tester, const ProfileScreen());

      await _tap(tester, find.text('Edit Profile'));
      await tester.enterText(_field('profile-name'), 'Somebody Else');
      await _tap(tester, find.text('Cancel'));

      expect(store.me.name, 'Maya Larbi');
      expect(find.text('Maya Larbi'), findsOneWidget);
    });
  });

  testWidgets('profile household card lists the real members',
      (tester) async {
    final store = DemoStore.seeded();
    store.inviteMember(name: 'Samira Larbi', email: 'samira@example.com');
    await pumpWithStore(tester, const ProfileScreen(), store: store);

    expect(find.text('Maya, Omar and Lina · 3 people sharing the everyday.'),
        findsOneWidget);
  });
}
