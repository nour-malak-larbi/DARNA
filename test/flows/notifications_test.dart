import 'package:darna_app/core/router/app_shell.dart';
import 'package:darna_app/core/services/notification_service.dart';
import 'package:darna_app/features/bills/presentation/screens/bills_screens.dart';
import 'package:darna_app/features/family/presentation/screens/family_screens.dart';
import 'package:darna_app/features/profile/presentation/screens/profile_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fake_notifications.dart';
import '../helpers/pump_app.dart';

/// Settings → Push notifications, and tapped notifications (pretend
/// Firebase; demo household).
void main() {
  testWidgets('without Firebase, Settings says it is in the Android app',
      (tester) async {
    await pumpWithStore(tester, const SettingsScreen());
    expect(find.text('Push notifications'), findsOneWidget);
    expect(find.text('Available in the Android app'), findsOneWidget);
    expect(find.byKey(const ValueKey('push-allow')), findsNothing);
    expect(find.byKey(const ValueKey('push-token')), findsNothing);
  });

  testWidgets('Allow asks for permission; the token can be copied',
      (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null));

    final push = FakeNotificationService(currentToken: 'fcm-abc');
    await pumpWithStore(tester, const SettingsScreen(),
        store: TestHousehold.seeded(notifications: push));

    expect(find.text('Not allowed yet'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('push-allow')));
    await tester.pumpAndSettle();
    expect(push.prompts, 1);
    expect(find.text('Allowed on this phone'), findsOneWidget);
    expect(find.byKey(const ValueKey('push-allow')), findsNothing);

    expect(find.text('fcm-abc'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('push-copy')));
    await tester.pumpAndSettle();
    expect(copied, 'fcm-abc');
    expect(find.text('Token copied'), findsOneWidget);
  });

  testWidgets('refused: Settings says how to allow them, in Arabic too',
      (tester) async {
    final push =
        FakeNotificationService(current: NotificationPermission.denied);
    await pumpWithStore(tester, const SettingsScreen(),
        store: TestHousehold.seeded(notifications: push),
        locale: const Locale('ar'));
    expect(find.text('محظورة. اسمح بها من إعدادات الهاتف'), findsOneWidget);
    expect(find.text('السماح'), findsOneWidget);
  });

  testWidgets('tapping a notification that names a bill opens that bill',
      (tester) async {
    final push = FakeNotificationService();
    final store = await pumpWithStore(tester, const AppShell(),
        store: TestHousehold.seeded(notifications: push));
    final bill = store.bills.first;

    push.tap(bill.id);
    await tester.pumpAndSettle();
    expect(find.byType(BillDetailsScreen), findsOneWidget);
    expect(store.notificationsCubit.state.openBillId, isNull);
  });

  testWidgets('a notification naming an unknown bill only opens the app',
      (tester) async {
    final push = FakeNotificationService();
    final store = await pumpWithStore(tester, const AppShell(),
        store: TestHousehold.seeded(notifications: push));

    push.tap('not-on-this-phone');
    await tester.pumpAndSettle();
    expect(find.byType(BillDetailsScreen), findsNothing);
    expect(store.notificationsCubit.state.openBillId, isNull);
  });

  testWidgets('tapping a "someone joined" notification opens the Family tab',
      (tester) async {
    final push = FakeNotificationService();
    final store = await pumpWithStore(tester, const AppShell(),
        store: TestHousehold.seeded(notifications: push));
    expect(find.byType(FamilySpaceScreen), findsNothing);

    push.tapHousehold();
    await tester.pumpAndSettle();
    expect(find.byType(FamilySpaceScreen), findsOneWidget);
    expect(store.notificationsCubit.state.openFamily, isFalse);
  });
}
