import 'package:darna_app/data/demo_store.dart';
import 'package:darna_app/features/family/data/models/member.dart';
import 'package:darna_app/features/bills/data/models/bill.dart';
import 'package:darna_app/features/bills/data/models/payment.dart';
import 'package:darna_app/core/router/app_shell.dart';
import 'package:darna_app/core/widgets/widgets.dart';
import 'package:darna_app/features/bills/presentation/screens/bills_screens.dart';
import 'package:darna_app/features/home/presentation/screens/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_app.dart';

/// Filter tabs render before the bill rows, whose status badges can share
/// the same label (e.g. "Overdue"), so the first match is the tab.
Finder filterTab(String label) => find.text(label).first;

void main() {
  group('All bills', () {
    testWidgets('lists seeded bills from the store', (tester) async {
      await pumpWithStore(tester, const AllBillsScreen());

      for (final title in ['Electricity', 'Water', 'Gas', 'Rent']) {
        expect(find.text(title), findsOneWidget);
      }
      expect(find.text('4,800 DZD'), findsOneWidget);
      expect(find.text('Jun 18 · Omar'), findsOneWidget);
      expect(find.text('Housing installments'), findsOneWidget);
    });

    testWidgets('summary card uses month summary', (tester) async {
      await pumpWithStore(tester, const AllBillsScreen());

      expect(find.text('June total · 5 bills'), findsOneWidget);
      expect(find.text('56,000 DZD'), findsOneWidget);
      expect(find.text('Unpaid · 4'), findsOneWidget);
      expect(find.text('21,000 DZD'), findsOneWidget);
      expect(find.text('Paid · 1'), findsOneWidget);
      // Rent row + paid summary line.
      expect(find.text('35,000 DZD'), findsNWidgets(2));
    });

    testWidgets('Overdue filter shows only Gas', (tester) async {
      await pumpWithStore(tester, const AllBillsScreen());

      await tester.tap(filterTab('Overdue'));
      await tester.pumpAndSettle();

      expect(find.text('Gas'), findsOneWidget);
      expect(find.text('Water'), findsNothing);
      expect(find.text('Rent'), findsNothing);
      expect(find.text('Home obligations'), findsNothing);
    });

    testWidgets('Paid filter shows only Rent', (tester) async {
      await pumpWithStore(tester, const AllBillsScreen());

      await tester.tap(filterTab('Paid'));
      await tester.pumpAndSettle();

      expect(find.text('Rent'), findsOneWidget);
      expect(find.text('Electricity'), findsNothing);
      expect(find.text('Utilities'), findsNothing);
    });

    testWidgets('search filters by title, case-insensitive', (tester) async {
      await pumpWithStore(tester, const AllBillsScreen());

      await tester.enterText(find.byType(TextField), 'WAT');
      await tester.pumpAndSettle();

      expect(find.text('Water'), findsOneWidget);
      expect(find.text('Electricity'), findsNothing);
      expect(find.text('Gas'), findsNothing);
    });

    testWidgets('search with no matches shows empty state', (tester) async {
      await pumpWithStore(tester, const AllBillsScreen());

      await tester.enterText(find.byType(TextField), 'zzz');
      await tester.pumpAndSettle();

      expect(find.text('No bills match "zzz"'), findsOneWidget);
      expect(find.text('Utilities'), findsNothing);
    });

    testWidgets('tapping a row reports the bill id', (tester) async {
      String? tapped;
      await pumpWithStore(
        tester,
        AllBillsScreen(onBillTap: (id) => tapped = id),
      );

      await tester.tap(find.text('Gas'));
      expect(tapped, 'b3');
    });
  });

  group('Home', () {
    testWidgets('next-up card shows the next unpaid bill', (tester) async {
      await pumpWithStore(tester, const HomeScreen());

      expect(find.text('NEXT UP · IN 2 DAYS'), findsOneWidget);
      expect(find.text('Electricity is due June 18'), findsOneWidget);
      expect(find.text('4,800 DZD'), findsOneWidget);
      expect(find.text('Omar is on it'), findsOneWidget);
    });

    testWidgets('Review bill reports the bill id', (tester) async {
      String? reviewed;
      await pumpWithStore(
        tester,
        HomeScreen(onReviewBill: (id) => reviewed = id),
      );

      await tester.tap(find.text('Review bill'));
      expect(reviewed, 'b1');
    });

    testWidgets('next-up card hidden when nothing is due', (tester) async {
      final due = DateTime(2026, 6, 20);
      final store = DemoStore(
        today: DateTime(2026, 6, 16),
        householdName: 'Test household',
        members: const [
          Member(
            id: 'm1',
            name: 'Maya Larbi',
            email: 'maya@example.com',
            role: MemberRole.owner,
            avatarAsset: 'assets/images/avatar_maya.png',
          ),
        ],
        bills: [
          Bill(
            id: 'b1',
            service: DarnaServiceType.water,
            title: 'Water',
            provider: 'SEAAL',
            amount: 1600,
            dueDate: due,
            responsibleId: 'm1',
          ),
        ],
        payments: [
          Payment(
            id: 'p1',
            billId: 'b1',
            amount: 1600,
            paidOn: DateTime(2026, 6, 15),
            forDueDate: due,
            paidById: 'm1',
          ),
        ],
      );
      await pumpWithStore(tester, const HomeScreen(), store: store);

      expect(find.text('Review bill'), findsNothing);
      expect(find.text('Your services'), findsOneWidget);
    });
  });

  testWidgets('shell: All bills -> tap row opens bill details', (tester) async {
    await pumpWithStore(tester, const AppShell());

    await tester.tap(find.text('All bills'));
    await tester.pumpAndSettle();
    expect(find.text('Find a bill'), findsOneWidget);

    await tester.tap(find.text('Water'));
    await tester.pumpAndSettle();
    expect(find.byType(BillDetailsScreen), findsOneWidget);
  });
}
