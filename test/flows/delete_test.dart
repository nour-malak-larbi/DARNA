import 'package:darna_app/core/router/app_shell.dart';
import 'package:darna_app/features/bills/presentation/screens/bills_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_app.dart';

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

final _deleteBill = find.byKey(const ValueKey('bill-details-delete'));

/// "Review bill" on Home opens the Electricity bill (b1).
Future<TestHousehold> _openElectricity(WidgetTester tester) async {
  final store = await pumpWithStore(tester, const AppShell());
  await _tap(tester, find.text('Review bill'));
  expect(find.byType(BillDetailsScreen), findsOneWidget);
  return store;
}

void main() {
  group('Delete a bill', () {
    testWidgets('asks first; "Keep" keeps the bill', (tester) async {
      final store = await _openElectricity(tester);

      await _tap(tester, _deleteBill);
      expect(find.text('Delete Electricity?'), findsOneWidget);
      await _tap(tester, find.text('Keep'));

      expect(find.byType(BillDetailsScreen), findsOneWidget);
      expect(store.bills.map((b) => b.id), contains('b1'));
    });

    testWidgets('"Delete" removes it with its payments and closes the screen',
        (tester) async {
      final store = await _openElectricity(tester);
      expect(store.paymentsFor('b1'), isNotEmpty);

      await _tap(tester, _deleteBill);
      await _tap(tester, find.text('Delete'));

      expect(find.byType(BillDetailsScreen), findsNothing);
      expect(find.text('Electricity deleted'), findsOneWidget);
      expect(store.bills.map((b) => b.id), isNot(contains('b1')));
      expect(store.paymentsFor('b1'), isEmpty);
      expect(tester.takeException(), isNull);
    });

    testWidgets('in Arabic the button and dialog are translated',
        (tester) async {
      await pumpWithStore(tester, const AppShell(), locale: const Locale('ar'));
      await _tap(tester, find.text('مراجعة الفاتورة'));

      await _tap(tester, _deleteBill);
      expect(find.text('حذف'), findsOneWidget);
      expect(find.text('إبقاء'), findsOneWidget);
    });
  });

  group('Delete a task', () {
    testWidgets('the bin asks first, then removes only that task',
        (tester) async {
      final store = await pumpWithStore(tester, const AppShell());
      await _tap(tester, find.text('Planner'));

      await _tap(tester, find.byKey(const ValueKey('task-delete-t1')));
      expect(find.text('Delete "Pick up pantry essentials"?'), findsOneWidget);
      await _tap(tester, find.text('Keep'));
      expect(store.tasks.map((t) => t.id), contains('t1'));

      await _tap(tester, find.byKey(const ValueKey('task-delete-t1')));
      await _tap(tester, find.text('Delete'));

      expect(store.tasks.map((t) => t.id), isNot(contains('t1')));
      expect(store.tasks.length, 4);
      expect(find.text('Pick up pantry essentials'), findsNothing);
      expect(find.text('"Pick up pantry essentials" deleted'), findsOneWidget);
    });
  });
}
