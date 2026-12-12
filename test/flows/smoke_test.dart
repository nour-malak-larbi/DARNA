import 'package:darna_app/core/router/app_shell.dart';
import 'package:darna_app/features/profile/presentation/screens/profile_screens.dart';
import 'package:darna_app/features/salary/presentation/screens/salary_screens.dart';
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

const _salaryMessage = 'Salary planning is coming after the MVP.';

Future<void> _logIn(WidgetTester tester) async {
  await _tap(tester, find.text('Log In'));
  await tester.enterText(find.byType(TextField).at(0), 'maya.larbi@example.com');
  await tester.enterText(find.byType(TextField).at(1), 'secret123');
  await _tap(tester, find.text('Log In'));
}

void main() {
  group('Out-of-MVP screens are safe', () {
    testWidgets('salary edits explain instead of looping', (tester) async {
      await pumpWithStore(tester, const AppShell());

      await _tap(tester, find.text('Salary\nDistribution'));
      expect(find.byType(SalaryDistributionScreen), findsOneWidget);

      await _tap(tester, find.text('Edit all'));
      expect(find.text(_salaryMessage), findsOneWidget);
      // Still exactly one salary screen on the stack.
      expect(find.byType(SalaryDistributionScreen, skipOffstage: false),
          findsOneWidget);

      await _tap(tester, find.byKey(const ValueKey('salary-back')));
      expect(find.byType(SalaryDistributionScreen), findsNothing);
    });

    testWidgets('salary bottom nav returns to the shell tab', (tester) async {
      await pumpWithStore(tester, const AppShell());
      await _tap(tester, find.text('Salary\nDistribution'));

      await _tap(tester, find.text('Planner'));

      expect(find.byType(SalaryDistributionScreen), findsNothing);
      expect(find.text('The little things'), findsOneWidget);
    });

    testWidgets('financial details → salary works too', (tester) async {
      await pumpWithStore(tester, const AppShell());
      await _tap(tester, find.text('Dashboard'));
      await _tap(tester, find.text('View financial details'));
      await _tap(tester, find.text('Salary Distribution'));

      await _tap(tester, find.text('Edit all'));
      expect(find.text(_salaryMessage), findsOneWidget);
    });

    testWidgets('help & support gives feedback', (tester) async {
      await pumpWithStore(tester, const AppShell());
      await _tap(tester, find.text('Profile'));

      await _tap(tester, find.text('Help & support'));

      expect(find.text('Help & support is coming after the MVP.'),
          findsOneWidget);
    });

    testWidgets('settings show the Algerian time zone', (tester) async {
      await pumpWithStore(tester, const AppShell());
      await _tap(tester, find.text('Profile'));
      await _tap(tester, find.text('Settings'));

      expect(find.text('9:00 AM · Africa/Algiers'), findsOneWidget);
      expect(find.textContaining('America/New_York'), findsNothing);
    });

    testWidgets('every settings row answers when tapped', (tester) async {
      await pumpWithStore(tester, const AppShell());
      await _tap(tester, find.text('Profile'));
      await _tap(tester, find.text('Settings'));

      for (final (key, message) in [
        ('settings-reminder-time', 'Bill reminders are coming after the MVP.'),
        ('settings-privacy', 'This is coming after the MVP.'),
        ('settings-security', 'This is coming after the MVP.'),
        ('settings-help', 'Help & support is coming after the MVP.'),
        ('settings-terms', 'This is coming after the MVP.'),
      ]) {
        await _tap(tester, find.byKey(ValueKey(key)));
        expect(find.text(message), findsOneWidget, reason: key);
      }
      // Currency is information only: DZD is shown, with no arrow to follow.
      expect(find.text('DZD · Algeria'), findsOneWidget);
    });

    for (final (tab, shown) in [
      ('Home', 'Your services'),
      ('Planner', 'The little things'),
    ]) {
      testWidgets('settings bottom nav opens $tab', (tester) async {
        await pumpWithStore(tester, const AppShell());
        await _tap(tester, find.text('Profile'));
        await _tap(tester, find.text('Settings'));
        expect(find.byType(SettingsScreen), findsOneWidget);

        await _tap(tester, find.text(tab));

        expect(find.byType(SettingsScreen), findsNothing);
        expect(find.text(shown), findsOneWidget);
      });
    }
  });

  testWidgets('auth screens fit a phone screen', (tester) async {
    tester.view.physicalSize = const Size(430 * 3, 932 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(TestHousehold.seeded().app());
    await tester.pumpAndSettle();

    await _tap(tester, find.text('Get Started'));
    expect(find.text('Create account'), findsOneWidget);

    await _tap(tester, find.text('Already part of Darna? Log In'));
    await _tap(tester, find.text('Forgot Password?'));
    expect(find.text("Let's get you back in"), findsOneWidget);
    // Layout overflows fail the test on their own.
  });

  group('Log out', () {
    testWidgets('asks first; "Stay" keeps you in', (tester) async {
      await tester.pumpWidget(TestHousehold.seeded().app());
      await tester.pumpAndSettle();
      await _logIn(tester);
      await _tap(tester, find.text('Profile'));
      await _tap(tester, find.text('Settings'));

      await _tap(tester, find.text('Log Out'));
      expect(find.text('Log out of Darna?'), findsOneWidget);

      await _tap(tester, find.text('Stay in Darna'));
      expect(find.text('Log out of Darna?'), findsNothing);
      expect(find.text('SETTINGS'), findsOneWidget);
    });
  });

  testWidgets('primary use cases end to end', (tester) async {
    tester.view.physicalSize = const Size(430 * 3, 932 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final store = TestHousehold.seeded();
    await tester.pumpWidget(store.app());
    await tester.pumpAndSettle();

    // 1. Sign in.
    await _logIn(tester);
    expect(find.text('Your services'), findsOneWidget);

    // 2. Add a bill.
    await _tap(tester, find.text('Add an obligation'));
    await _tap(tester, find.text('Gas'));
    await tester.enterText(_field('add-bill-name'), 'Gas - shop');
    await tester.enterText(_field('add-bill-amount'), '2500');
    await _tap(tester, find.text('Save Bill'));
    expect(find.text('Gas - shop is on the list.'), findsOneWidget);

    // 3. Record a payment for it.
    await _tap(tester, find.text('View Bill Details'));
    await _tap(tester, find.text('Mark as Paid'));
    await _tap(tester, find.text('Confirm payment record'));
    expect(find.text('Paid · recorded'), findsOneWidget);
    await _tap(tester, _field('bill-details-back'));
    // Let the "Payment recorded" snackbar clear the bottom nav.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // 4. Create a task and complete it.
    await _tap(tester, find.text('Planner'));
    await _tap(tester, find.text('Add Task'));
    await tester.enterText(_field('task-title'), 'Buy bread');
    await _tap(tester, find.text('Create Task'));
    await _tap(tester, find.text('Back to To-do List'));
    await _tap(tester, find.text('Buy bread'));
    expect(find.text('Completed Jun 16 · Maya'), findsWidgets);

    // 5. Invite a member.
    await _tap(tester, find.text('Family'));
    await _tap(tester, find.text('+ Invite'));
    await tester.enterText(_field('invite-name'), 'Samira Larbi');
    await tester.enterText(_field('invite-email'), 'samira@example.com');
    await _tap(tester, find.text('Create invitation'));
    await _tap(tester, find.text('Back to Family Space'));
    expect(find.text('3 members · 1 pending'), findsOneWidget);

    // 6. Dashboard reflects everything.
    await _tap(tester, find.text('Dashboard'));
    expect(find.text('64% of 58,500 DZD recorded as paid'), findsOneWidget);

    // 7. Out-of-MVP salary screen is safe.
    await _tap(tester, find.text('Home'));
    await _tap(tester, find.text('Salary\nDistribution'));
    await _tap(tester, find.text('Edit all'));
    expect(find.text(_salaryMessage), findsOneWidget);
    await _tap(tester, find.byKey(const ValueKey('salary-back')));
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // 8. Log out.
    await _tap(tester, find.text('Profile'));
    await _tap(tester, find.text('Settings'));
    await _tap(tester, find.text('Log Out'));
    await _tap(tester, find.text('Log Out').last);
    expect(find.text('A little more calm.\nA lot more home.'), findsOneWidget);

    expect(tester.takeException(), isNull);
  });
}
