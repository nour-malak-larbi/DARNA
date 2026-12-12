import 'package:darna_app/core/router/app_shell.dart';
import 'package:darna_app/features/family/presentation/screens/family_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_app.dart';

Finder _field(String key) => find.byKey(ValueKey(key));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _openFamilyTab(WidgetTester tester) async {
  await _tap(tester, find.text('Family'));
}

void main() {
  group('Family Space', () {
    testWidgets('lists household members with roles', (tester) async {
      await pumpWithStore(tester, const FamilySpaceScreen());

      expect(find.text('Larbi household'), findsOneWidget);
      expect(find.text('3 members'), findsOneWidget);
      for (final name in ['Maya Larbi', 'Omar Larbi', 'Lina Larbi']) {
        expect(find.text(name), findsOneWidget, reason: name);
      }
      expect(find.text('Household owner'), findsOneWidget);
      expect(find.text('Admin'), findsOneWidget);
      expect(find.text('Member'), findsOneWidget);
    });

    testWidgets('weekly card is computed from the store', (tester) async {
      await pumpWithStore(tester, const FamilySpaceScreen());

      expect(find.text('Jun 16–22'), findsOneWidget);
      expect(find.text('Bills to record'), findsOneWidget);
      expect(find.text('21,000 DZD'), findsOneWidget);
      expect(
        find.text(
            'Electricity is due June 18. Could someone help Omar with it this week?'),
        findsOneWidget,
      );
    });

    testWidgets('shared bills show unpaid first and the paid record',
        (tester) async {
      await pumpWithStore(tester, const FamilySpaceScreen());

      expect(find.text('Jun 12 · Omar'), findsOneWidget); // Gas, overdue
      expect(find.text('Overdue'), findsOneWidget);
      expect(
        find.text('Rent · 35,000 DZD · Maya · paid record added Jun 01'),
        findsOneWidget,
      );
    });

    testWidgets('shared tasks can be ticked off', (tester) async {
      final store = await pumpWithStore(tester, const FamilySpaceScreen());

      await _tap(tester, find.text('Pick up pantry essentials'));

      expect(store.taskById('t1').isDone, isTrue);
      expect(find.text('Pick up pantry essentials'), findsNothing);
    });

    testWidgets('a long member name does not overflow', (tester) async {
      final store = TestHousehold.seeded();
      await store.inviteMember(
        name: 'Samira Benali-Larbi Abdelkader Mohamed Ali',
        email: 'samira@example.com',
      );
      await pumpWithStore(tester, const FamilySpaceScreen(), store: store);

      expect(find.text('Samira Benali-Larbi Abdelkader Mohamed Ali'),
          findsOneWidget);
      expect(find.text('3 members · 1 pending'), findsOneWidget);
    });
  });

  group('Invite member', () {
    testWidgets('Family → Invite → send → pending member listed',
        (tester) async {
      final store = await pumpWithStore(tester, const AppShell());
      await _openFamilyTab(tester);

      await _tap(tester, find.text('+ Invite'));
      expect(find.text('Home is better shared'), findsOneWidget);

      await tester.enterText(_field('invite-name'), 'Samira Larbi');
      await tester.enterText(_field('invite-email'), 'samira@example.com');
      await _tap(tester, find.text('Create invitation'));

      final code = store.members.last.inviteCode!;
      expect(find.text('Invitation created'), findsOneWidget);
      expect(find.text('Share this code: $code'), findsOneWidget);
      expect(find.text('Pending acceptance'), findsWidgets);

      await _tap(tester, find.text('Back to Family Space'));
      expect(find.text('Samira Larbi'), findsOneWidget);
      expect(find.text('Invitation pending · $code'), findsOneWidget);
      expect(find.text('3 members · 1 pending'), findsOneWidget);
    });

    testWidgets('rejects empty name, bad email and existing members',
        (tester) async {
      final store =
          await pumpWithStore(tester, const InviteMemberScreen());

      await _tap(tester, find.text('Create invitation'));
      expect(find.text('Enter their name.'), findsOneWidget);
      expect(find.text('Enter a valid email address.'), findsOneWidget);

      await tester.enterText(_field('invite-name'), 'Omar');
      await tester.enterText(_field('invite-email'), 'samira');
      await _tap(tester, find.text('Create invitation'));
      expect(find.text('Enter a valid email address.'), findsOneWidget);

      await tester.enterText(_field('invite-email'), 'omar.larbi@example.com');
      await _tap(tester, find.text('Create invitation'));
      expect(find.text('This person is already in the household.'),
          findsOneWidget);

      expect(store.members.length, 3);
    });

    testWidgets('the new code can be shared and copied', (tester) async {
      final shared = <(String, String)>[];
      final store = await pumpWithStore(
        tester,
        InviteMemberScreen(onShare: (s, m) => shared.add((s, m))),
      );
      String? clipboard;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            clipboard = (call.arguments as Map)['text'] as String;
          }
          return null;
        },
      );

      await tester.enterText(_field('invite-name'), 'Samira Larbi');
      await tester.enterText(_field('invite-email'), 'samira@example.com');
      await _tap(tester, find.text('Create invitation'));
      final code = store.members.last.inviteCode!;
      // Nothing is sent by the app: the text says so.
      expect(find.textContaining('Send this code to Samira'), findsOneWidget);

      await _tap(tester, find.byKey(const ValueKey('invite-share')));
      expect(shared, hasLength(1));
      expect(shared.single.$1, 'Join our household on Darna');
      expect(shared.single.$2, contains('Hi Samira!'));
      expect(shared.single.$2, contains('“Larbi household”'));
      expect(shared.single.$2, contains(code));

      await _tap(tester, find.byKey(const ValueKey('invite-copy')));
      expect(clipboard, code);
      expect(find.text('Invite code copied'), findsOneWidget);
    });

    testWidgets('the share message is translated', (tester) async {
      final shared = <String>[];
      final store = await pumpWithStore(
        tester,
        InviteMemberScreen(onShare: (_, m) => shared.add(m)),
        locale: const Locale('fr'),
      );
      await tester.enterText(_field('invite-name'), 'Samira');
      await tester.enterText(_field('invite-email'), 'samira@example.com');
      await _tap(tester, find.text('Créer l’invitation'));
      await _tap(tester, find.byKey(const ValueKey('invite-share')));
      expect(shared.single, startsWith('Bonjour Samira !'));
      expect(shared.single, contains(store.members.last.inviteCode!));
    });
  });

  group('Member details', () {
    testWidgets('shows the member\'s bills and tasks', (tester) async {
      await pumpWithStore(
        tester,
        const FamilyMemberDetailsScreen(memberId: 'm2'),
      );

      expect(find.text('Omar Larbi'), findsOneWidget);
      expect(find.text('2 bills · 1 pending task'), findsOneWidget);
      expect(find.text('Next: Jun 12'), findsOneWidget);
      expect(find.text('6,900 DZD'), findsOneWidget);
      expect(find.text('Check meter reading'), findsOneWidget);
      expect(find.text('Compare electricity statements'), findsOneWidget);
    });

    testWidgets('Family → member → Assign another → new task',
        (tester) async {
      final store = await pumpWithStore(tester, const AppShell());
      await _openFamilyTab(tester);

      await _tap(tester, find.text('Omar Larbi'));
      await _tap(tester, find.text('Assign another responsibility'));
      expect(find.text('Assigning to Omar'), findsOneWidget);

      await _tap(tester, find.text('Task'));
      await tester.enterText(_field('assign-title'), 'Call the plumber');
      await _tap(tester, find.text('Confirm assignment'));

      expect(find.text('Responsibility assigned'), findsOneWidget);
      expect(find.text('Call the plumber'), findsOneWidget);
      expect(store.tasksFor('m2').map((t) => t.title),
          contains('Call the plumber'));
    });
  });

  group('Assign responsibility', () {
    testWidgets('moves a bill to another member', (tester) async {
      var confirmed = false;
      final store = await pumpWithStore(
        tester,
        AssignResponsibilityScreen(
          memberId: 'm3',
          onConfirmAssignment: () => confirmed = true,
        ),
      );

      await _tap(tester, _field('assign-bill'));
      await tester.tap(find.text('Water · 1,600 DZD · Jun 20').last);
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Water moves from Maya to Lina'),
        findsOneWidget,
      );
      await _tap(tester, find.text('Confirm assignment'));

      expect(confirmed, isTrue);
      expect(store.billById('b2').responsibleId, 'm3');
    });

    testWidgets('a purchase needs a title', (tester) async {
      var confirmed = false;
      final store = await pumpWithStore(
        tester,
        AssignResponsibilityScreen(onConfirmAssignment: () => confirmed = true),
      );

      await _tap(tester, find.text('Purchase'));
      await _tap(tester, find.text('Confirm assignment'));

      expect(find.text('Give the task a title.'), findsOneWidget);
      expect(confirmed, isFalse);
      expect(store.tasks.length, 5);
    });

    testWidgets('choosing another member updates the summary',
        (tester) async {
      await pumpWithStore(tester, const AssignResponsibilityScreen());

      await _tap(tester, find.text('Lina Larbi'));

      expect(find.text('Assigning to Lina'), findsOneWidget);
      expect(find.text('Lina will see the assignment'), findsOneWidget);
    });
  });
}
