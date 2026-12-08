import 'package:darna_app/core/router/app_shell.dart';
import 'package:darna_app/features/dashboard/presentation/screens/dashboard_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_app.dart';

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder _in(String key, Finder finder) =>
    find.descendant(of: find.byKey(ValueKey(key)), matching: finder);

void main() {
  group('Dashboard', () {
    testWidgets('hero card uses the month summary', (tester) async {
      await pumpWithStore(tester, const DashboardScreen());

      expect(find.text('JUNE 2026 · DZD'), findsOneWidget);
      expect(_in('dashboard-hero', find.text('21,000 DZD')), findsNWidgets(2));
      expect(_in('dashboard-hero', find.text('Paid · 1 bill')), findsOneWidget);
      expect(_in('dashboard-hero', find.text('35,000 DZD')), findsOneWidget);
      expect(_in('dashboard-hero', find.text('Unpaid · 4 bills')), findsOneWidget);
      expect(find.text('63% of 56,000 DZD recorded as paid'), findsOneWidget);
    });

    testWidgets('monthly payments come from recorded history',
        (tester) async {
      await pumpWithStore(tester, const DashboardScreen());

      expect(find.text('Monthly payments'), findsOneWidget);
      expect(_in('dashboard-monthly', find.text('3,600 DZD')), findsOneWidget);
      expect(_in('dashboard-monthly', find.text('54,750 DZD')), findsOneWidget);
      expect(_in('dashboard-monthly', find.text('Jun¹')), findsOneWidget);
    });

    testWidgets('housing plan progress', (tester) async {
      await pumpWithStore(tester, const DashboardScreen());

      expect(find.text('Paid toward 1,500,000 DZD'), findsOneWidget);
      expect(find.text('450,000 DZD'), findsOneWidget);
      expect(find.text('1,050,000 DZD'), findsOneWidget);
      expect(
        find.text(
            '36 of 120 payments recorded · 84 to go. Next: June 28, 2026.'),
        findsOneWidget,
      );
    });

    testWidgets('next due dates list unpaid bills, overdue first',
        (tester) async {
      String? opened;
      await pumpWithStore(
        tester,
        DashboardScreen(onBillTap: (id) => opened = id),
      );

      expect(_in('dashboard-due', find.text('Gas')), findsOneWidget);
      expect(_in('dashboard-due', find.text('Overdue')), findsOneWidget);
      expect(_in('dashboard-due', find.text('Rent')), findsNothing);

      await _tap(tester, _in('dashboard-due', find.text('Gas')));
      expect(opened, 'b3');
    });

    testWidgets('updates after a payment is recorded', (tester) async {
      final store = await pumpWithStore(tester, const DashboardScreen());

      await store.recordPayment(
        billId: 'b1',
        amount: 4800,
        paidOn: DateTime(2026, 6, 16),
        paidById: 'm1',
      );
      await tester.pumpAndSettle();

      expect(_in('dashboard-hero', find.text('16,200 DZD')), findsNWidgets(2));
      expect(find.text('71% of 56,000 DZD recorded as paid'), findsOneWidget);
      expect(_in('dashboard-due', find.text('Electricity')), findsNothing);
    });

    testWidgets('no leftover design numbers', (tester) async {
      await pumpWithStore(tester, const DashboardScreen());

      for (final junk in ['2229 DZD', '712340990 DZD', '123009 DZD', '148 DZD']) {
        expect(find.text(junk), findsNothing, reason: junk);
      }
    });
  });

  group('Financial details', () {
    testWidgets('obligations are grouped and totalled', (tester) async {
      await pumpWithStore(tester, const FinancialDetailsScreen());

      expect(find.text('Utilities · 3 bills'), findsOneWidget);
      expect(find.text('8,500 DZD'), findsOneWidget);
      expect(find.text('Rent · 1 bill'), findsOneWidget);
      expect(find.text('Housing · 1 installment'), findsOneWidget);
      expect(find.text('12,500 DZD'), findsOneWidget);
      expect(find.text('Total · 5 bills'), findsOneWidget);
      expect(find.text('56,000 DZD'), findsOneWidget);
      expect(find.text('Paid · 1 of 5'), findsOneWidget);
      expect(find.text('Unpaid · 4 of 5'), findsOneWidget);
      expect(find.text('21,000 DZD'), findsOneWidget);
      expect(find.text('3100ZD'), findsNothing);
    });

    testWidgets('recorded spending lists this month\'s payments',
        (tester) async {
      await pumpWithStore(tester, const FinancialDetailsScreen());

      expect(find.text('Rent · paid Jun 01'), findsOneWidget);
      expect(find.text('Total through Jun 16'), findsOneWidget);
    });

    testWidgets('salary plan is marked as a preview', (tester) async {
      await pumpWithStore(tester, const FinancialDetailsScreen());

      expect(find.text('Preview · after MVP'), findsOneWidget);
    });

    testWidgets('Dashboard → View financial details', (tester) async {
      await pumpWithStore(tester, const AppShell());
      await _tap(tester, find.text('Dashboard'));
      await _tap(tester, find.text('View financial details'));

      expect(find.text('Financial details'), findsOneWidget);
      expect(find.text('Total · 5 bills'), findsOneWidget);
    });
  });
}
