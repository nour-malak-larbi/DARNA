import 'package:darna_app/data/demo_store.dart';
import 'package:darna_app/features/family/data/models/member.dart';
import 'package:darna_app/core/router/app_shell.dart';
import 'package:darna_app/features/bills/presentation/screens/bills_screens.dart';
import 'package:darna_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_app.dart';

Finder _serviceCard(String label) =>
    find.byKey(ValueKey('home-service-$label'));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a service with one bill opens that bill', (tester) async {
    await pumpWithStore(tester, const AppShell());

    await _tap(tester, _serviceCard('gas'));

    expect(find.byType(BillDetailsScreen), findsOneWidget);
    expect(find.text('GAS · JUNE 2026'), findsOneWidget);
    expect(find.text('2,100 DZD'), findsOneWidget);
  });

  testWidgets('each card opens its own service', (tester) async {
    await pumpWithStore(tester, const AppShell());

    for (final (key, heading) in [
      ('electricity', 'ELECTRICITY · JUNE 2026'),
      ('water', 'WATER · JUNE 2026'),
      ('rent', 'RENT · JUNE 2026'),
      ('housingInstallments', 'HOUSING INSTALLMENTS · JUNE 2026'),
    ]) {
      await _tap(tester, _serviceCard(key));
      expect(find.text(heading), findsOneWidget, reason: key);
      await _tap(tester, find.byKey(const ValueKey('bill-details-back')));
    }
  });

  testWidgets('a service with several bills opens a filtered list',
      (tester) async {
    final store = DemoStore.seeded();
    store.addBill(
      service: DarnaServiceType.water,
      title: 'Water - shop',
      amount: 900,
      dueDate: DateTime(2026, 6, 25),
      responsibleId: 'm2',
    );
    await pumpWithStore(tester, const AppShell(), store: store);

    await _tap(tester, _serviceCard('water'));

    expect(find.byType(AllBillsScreen), findsOneWidget);
    expect(find.text('Water'), findsWidgets);
    expect(find.text('Water - shop'), findsOneWidget);
    expect(find.text('Electricity'), findsNothing);
    expect(find.text('Rent'), findsNothing);
  });

  testWidgets('a service with no bill goes straight to Add bill',
      (tester) async {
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
      bills: const [],
      payments: const [],
    );
    await pumpWithStore(tester, const AppShell(), store: store);

    await _tap(tester, _serviceCard('gas'));

    expect(find.text('Add gas bill'), findsOneWidget);
  });
}
