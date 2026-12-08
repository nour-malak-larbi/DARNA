import 'package:darna_app/data/demo_store.dart';
import 'package:darna_app/core/router/app_shell.dart';
import 'package:darna_app/features/bills/presentation/screens/bills_screens.dart';
import 'package:darna_app/features/salary/presentation/screens/salary_screens.dart';
import 'package:darna_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_app.dart';

const _amountError = 'Enter an amount greater than 0 DZD.';

Finder _field(String key) => find.byKey(ValueKey(key));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  group('Bill details', () {
    testWidgets('shows the bill from the store', (tester) async {
      await pumpWithStore(tester, const BillDetailsScreen(billId: 'b1'));

      expect(find.text('ELECTRICITY · JUNE 2026'), findsOneWidget);
      expect(find.text('4,800 DZD'), findsOneWidget);
      expect(find.text('Due June 18, 2026'), findsOneWidget);
      expect(find.text('Unpaid · upcoming'), findsOneWidget);
      expect(find.text('Sonelgaz'), findsOneWidget);
      expect(find.text('Omar Larbi'), findsOneWidget);
      expect(find.text('May 18 · Paid · Omar'), findsOneWidget);
      expect(find.text('3,700 DZD'), findsOneWidget);
      expect(find.text('3,600 DZD'), findsWidgets); // Apr row + average
      expect(find.text('3-month average'), findsOneWidget);
    });

    testWidgets('flags a bill well above its recent average', (tester) async {
      await pumpWithStore(tester, const BillDetailsScreen(billId: 'b1'));

      expect(find.text('Worth a look'), findsOneWidget);
      expect(find.text('1,200 DZD higher than your usual bill'), findsOneWidget);
      expect(find.textContaining('+33% compared with your 3,600 DZD average'),
          findsOneWidget);
      expect(find.text('Review bill alert'), findsOneWidget);
    });

    testWidgets('Review bill alert opens the anomaly screen', (tester) async {
      await pumpWithStore(tester, const AppShell());
      await _tap(tester, find.text('Review bill'));
      await _tap(tester, find.text('Review bill alert'));

      // Layout overflows fail the test on their own.
      expect(find.byType(BillAnomalyAlertScreen), findsOneWidget);
    });

    testWidgets('no alert for a bill close to its average', (tester) async {
      await pumpWithStore(tester, const BillDetailsScreen(billId: 'b2'));

      expect(find.text('Worth a look'), findsNothing);
      expect(find.text('Review bill alert'), findsNothing);
    });

    testWidgets('overdue status', (tester) async {
      await pumpWithStore(tester, const BillDetailsScreen(billId: 'b3'));
      expect(find.text('Unpaid · overdue'), findsOneWidget);
    });

    testWidgets('paid bill cannot be marked paid again', (tester) async {
      var marked = false;
      await pumpWithStore(
        tester,
        BillDetailsScreen(billId: 'b4', onMarkPaid: () => marked = true),
      );

      expect(find.text('Paid · recorded'), findsOneWidget);
      expect(find.text('Mark as Paid'), findsNothing);
      await tester.tap(find.text('Payment recorded'));
      expect(marked, isFalse);
    });

    testWidgets('installment progress', (tester) async {
      final store = await pumpWithStore(
        tester,
        const BillDetailsScreen(billId: 'b5'),
      );
      expect(find.text('36 of 120 installments recorded'), findsOneWidget);

      store.recordPayment(
        billId: 'b5',
        amount: 12500,
        paidOn: DateTime(2026, 6, 16),
        paidById: 'm1',
      );
      await tester.pumpAndSettle();
      expect(find.text('37 of 120 installments recorded'), findsOneWidget);
    });

    testWidgets('a bill without history says so', (tester) async {
      final store = DemoStore.seeded();
      final bill = store.addBill(
        service: DarnaServiceType.gas,
        title: 'A very long gas bill title for the shop downstairs',
        amount: 900,
        dueDate: DateTime(2026, 6, 30),
        responsibleId: 'm3',
      );
      await pumpWithStore(
        tester,
        BillDetailsScreen(billId: bill.id),
        store: store,
      );

      expect(tester.takeException(), isNull);
      expect(find.text('No payments recorded yet.'), findsOneWidget);
      expect(find.text('3-month average'), findsNothing);
    });
  });

  group('Record payment', () {
    testWidgets('Home → Review bill → Mark as Paid → confirm', (tester) async {
      final store = await pumpWithStore(tester, const AppShell());

      await _tap(tester, find.text('Review bill'));
      await _tap(tester, find.text('Mark as Paid'));
      expect(find.text('Record a payment'), findsOneWidget);
      expect(find.text('Electricity · Paid · recorded'), findsOneWidget);

      await _tap(tester, find.text('Confirm payment record'));

      expect(find.text('Payment recorded'), findsWidgets); // footer + snackbar
      expect(find.text('Paid · recorded'), findsOneWidget);
      expect(find.text('Jun 16 · Paid · Maya'), findsOneWidget);
      expect(store.paymentsFor('b1').first.amount, 4800);

      await _tap(tester, _field('bill-details-back'));
      expect(find.text('Water is due June 20'), findsOneWidget);
    });

    testWidgets('rejects bad amounts', (tester) async {
      var confirmed = false;
      final store = await pumpWithStore(
        tester,
        ManualRecordPaymentScreen(
          billId: 'b1',
          onConfirmPayment: () => confirmed = true,
        ),
      );

      for (final bad in ['', 'abc', '0', '-5']) {
        await tester.enterText(_field('payment-amount'), bad);
        await _tap(tester, find.text('Confirm payment record'));
        expect(find.text(_amountError), findsOneWidget, reason: 'input "$bad"');
      }
      expect(confirmed, isFalse);
      expect(store.paymentsFor('b1').length, 3);
    });

    testWidgets('saves chosen amount, date, payer and note', (tester) async {
      final store = await pumpWithStore(
        tester,
        const ManualRecordPaymentScreen(billId: 'b2'),
      );
      expect(find.text('June 16, 2026'), findsOneWidget);

      await tester.enterText(_field('payment-amount'), '1,650');
      await _tap(tester, _field('payment-date'));
      await tester.tap(find.text('15'));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await _tap(tester, _field('payment-payer'));
      await tester.tap(find.text('Lina Larbi').last);
      await tester.pumpAndSettle();
      await tester.enterText(_field('payment-note'), 'Paid at SEAAL agency');
      await _tap(tester, find.text('Confirm payment record'));

      final p = store.paymentsFor('b2').first;
      expect(p.amount, 1650);
      expect(p.paidOn, DateTime(2026, 6, 15));
      expect(p.paidById, 'm3');
      expect(p.note, 'Paid at SEAAL agency');
    });
  });

  group('Edit bill', () {
    testWidgets('All bills → Water → Edit Bill → save new amount',
        (tester) async {
      await pumpWithStore(tester, const AppShell());
      await _tap(tester, find.text('All bills'));
      await _tap(tester, find.text('Water'));
      await _tap(tester, find.text('Edit Bill'));
      expect(find.text('Edit water bill'), findsOneWidget);

      await tester.enterText(_field('edit-bill-amount'), '1700');
      await _tap(tester, find.text('Save changes'));

      expect(find.text('Bill updated'), findsOneWidget);
      expect(find.text('1,700 DZD'), findsOneWidget);
    });

    testWidgets('rejects bad amount and empty name', (tester) async {
      var saved = false;
      final store = await pumpWithStore(
        tester,
        EditBillScreen(billId: 'b2', onSaveChanges: () => saved = true),
      );

      await tester.enterText(_field('edit-bill-amount'), '-5');
      await tester.enterText(_field('edit-bill-name'), '');
      await _tap(tester, find.text('Save changes'));

      expect(find.text(_amountError), findsOneWidget);
      expect(find.text('Enter a bill name.'), findsOneWidget);
      expect(saved, isFalse);
      expect(store.billById('b2').amount, 1600);
    });

    testWidgets('changes responsible, due date, provider and reference',
        (tester) async {
      final store = await pumpWithStore(
        tester,
        const EditBillScreen(billId: 'b2'),
      );
      expect(find.text('June 20, 2026'), findsOneWidget);

      await tester.enterText(_field('edit-bill-provider'), 'SEAAL Alger');
      await tester.enterText(_field('edit-bill-reference'), 'W-77');
      await _tap(tester, _field('edit-bill-due-date'));
      await tester.tap(find.text('22'));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await _tap(tester, _field('edit-bill-responsible'));
      await tester.tap(find.text('Omar Larbi').last);
      await tester.pumpAndSettle();
      await _tap(tester, find.text('Save changes'));

      final water = store.billById('b2');
      expect(water.provider, 'SEAAL Alger');
      expect(water.reference, 'W-77');
      expect(water.dueDate, DateTime(2026, 6, 22));
      expect(water.responsibleId, 'm2');
    });
  });
}
