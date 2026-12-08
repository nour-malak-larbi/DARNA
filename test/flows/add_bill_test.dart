import 'package:darna_app/data/demo_store.dart';
import 'package:darna_app/core/router/app_shell.dart';
import 'package:darna_app/features/bills/presentation/screens/bills_screens.dart';
import 'package:darna_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_app.dart';

const _amountError = 'Enter an amount greater than 0 DZD.';

Finder _field(String key) => find.byKey(ValueKey(key));

Future<void> _tapSave(WidgetTester tester) async {
  await tester.tap(find.text('Save Bill'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Home: add an obligation end to end', (tester) async {
    final store = await pumpWithStore(tester, const AppShell());

    await tester.tap(find.text('Add an obligation'));
    await tester.pumpAndSettle();
    expect(find.text('What are we adding?'), findsOneWidget);

    await tester.tap(find.text('Water'));
    await tester.pumpAndSettle();
    expect(find.text('Add water bill'), findsOneWidget);

    await tester.enterText(_field('add-bill-name'), 'Water - flat 2');
    await tester.enterText(_field('add-bill-amount'), '1800');
    await _tapSave(tester);

    expect(find.text('Water - flat 2 is on the list.'), findsOneWidget);
    expect(find.text('1,800 DZD'), findsOneWidget);
    expect(store.bills.length, 6);

    await tester.tap(find.text('Back to All Bills'));
    await tester.pumpAndSettle();

    expect(find.text('Find a bill'), findsOneWidget);
    expect(find.text('Water - flat 2'), findsOneWidget);
    expect(find.text('June total · 6 bills'), findsOneWidget);
  });

  testWidgets('All Bills + opens the service chooser', (tester) async {
    await pumpWithStore(tester, const AppShell());
    await tester.tap(find.text('All bills'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Bill'));
    await tester.pumpAndSettle();

    expect(find.text('What are we adding?'), findsOneWidget);
  });

  testWidgets('View Bill Details opens the new bill', (tester) async {
    await pumpWithStore(tester, const AppShell());
    await tester.tap(find.text('Add an obligation'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gas'));
    await tester.pumpAndSettle();
    await tester.enterText(_field('add-bill-amount'), '2500');
    await _tapSave(tester);

    await tester.tap(find.text('View Bill Details'));
    await tester.pumpAndSettle();

    expect(find.byType(BillDetailsScreen), findsOneWidget);
  });

  group('Add bill form', () {
    testWidgets('rejects empty, non-numeric, zero and negative amounts',
        (tester) async {
      String? savedId;
      final store = await pumpWithStore(
        tester,
        AddBillScreen(
          service: DarnaServiceType.water,
          onSaveBill: (id) => savedId = id,
        ),
      );

      for (final bad in ['', 'abc', '0', '-5']) {
        await tester.enterText(_field('add-bill-amount'), bad);
        await _tapSave(tester);
        expect(find.text(_amountError), findsOneWidget, reason: 'input "$bad"');
      }
      expect(savedId, isNull);
      expect(store.bills.length, 5);
    });

    testWidgets('falls back to the expected amount when actual is empty',
        (tester) async {
      String? savedId;
      final store = await pumpWithStore(
        tester,
        AddBillScreen(
          service: DarnaServiceType.electricity,
          onSaveBill: (id) => savedId = id,
        ),
      );

      await tester.enterText(_field('add-bill-expected'), '5,200');
      await _tapSave(tester);

      expect(store.billById(savedId!).amount, 5200);
    });

    testWidgets('rejects an empty bill name', (tester) async {
      String? savedId;
      await pumpWithStore(
        tester,
        AddBillScreen(
          service: DarnaServiceType.gas,
          onSaveBill: (id) => savedId = id,
        ),
      );

      await tester.enterText(_field('add-bill-name'), '   ');
      await tester.enterText(_field('add-bill-amount'), '2100');
      await _tapSave(tester);

      expect(find.text('Enter a bill name.'), findsOneWidget);
      expect(savedId, isNull);
    });

    testWidgets('error clears once the input is fixed', (tester) async {
      String? savedId;
      await pumpWithStore(
        tester,
        AddBillScreen(
          service: DarnaServiceType.water,
          onSaveBill: (id) => savedId = id,
        ),
      );

      await _tapSave(tester);
      expect(find.text(_amountError), findsOneWidget);

      await tester.enterText(_field('add-bill-amount'), '1600');
      await _tapSave(tester);
      expect(find.text(_amountError), findsNothing);
      expect(savedId, isNotNull);
    });

    testWidgets('fixed services show a single amount field', (tester) async {
      await pumpWithStore(
        tester,
        const AddBillScreen(service: DarnaServiceType.rent),
      );

      expect(find.text('Add rent bill'), findsOneWidget);
      expect(find.text('Amount · DZD'), findsOneWidget);
      expect(_field('add-bill-expected'), findsNothing);
    });

    testWidgets('saves default due date, responsible and provider',
        (tester) async {
      String? savedId;
      final store = await pumpWithStore(
        tester,
        AddBillScreen(
          service: DarnaServiceType.water,
          onSaveBill: (id) => savedId = id,
        ),
      );
      expect(find.text('June 23, 2026'), findsOneWidget);

      await tester.enterText(_field('add-bill-provider'), 'SEAAL');
      await tester.enterText(_field('add-bill-amount'), '1600');
      await _tapSave(tester);

      final bill = store.billById(savedId!);
      expect(bill.title, 'Water');
      expect(bill.provider, 'SEAAL');
      expect(bill.dueDate, DateTime(2026, 6, 23));
      expect(bill.responsibleId, 'm1');
      expect(bill.service, DarnaServiceType.water);
    });

    testWidgets('due date and responsible can be changed', (tester) async {
      String? savedId;
      final store = await pumpWithStore(
        tester,
        AddBillScreen(
          service: DarnaServiceType.gas,
          onSaveBill: (id) => savedId = id,
        ),
      );

      await tester.tap(_field('add-bill-due-date'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('25'));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text('June 25, 2026'), findsOneWidget);

      await tester.ensureVisible(_field('add-bill-responsible'));
      await tester.tap(_field('add-bill-responsible'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Omar Larbi').last);
      await tester.pumpAndSettle();

      await tester.enterText(_field('add-bill-amount'), '2100');
      await _tapSave(tester);

      final bill = store.billById(savedId!);
      expect(bill.dueDate, DateTime(2026, 6, 25));
      expect(bill.responsibleId, 'm2');
    });

    testWidgets('a long bill title does not overflow anywhere',
        (tester) async {
      const longTitle = 'Electricity for the upstairs flat and shop';
      final store = DemoStore.seeded();
      String? savedId;
      await pumpWithStore(
        tester,
        AddBillScreen(
          service: DarnaServiceType.electricity,
          onSaveBill: (id) => savedId = id,
        ),
        store: store,
      );
      await tester.enterText(_field('add-bill-name'), longTitle);
      await tester.enterText(_field('add-bill-amount'), '4800');
      await _tapSave(tester);

      await pumpWithStore(
        tester,
        BillCreatedScreen(billId: savedId!),
        store: store,
      );
      expect(tester.takeException(), isNull);

      await pumpWithStore(tester, const AllBillsScreen(), store: store);
      expect(tester.takeException(), isNull);
      expect(find.text(longTitle), findsOneWidget);
    });
  });
}
