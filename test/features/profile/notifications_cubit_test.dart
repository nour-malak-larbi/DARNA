import 'package:darna_app/core/config/app_dependencies.dart';
import 'package:darna_app/core/services/notification_service.dart';
import 'package:darna_app/features/profile/logic/notifications_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_backend.dart';
import '../../helpers/fake_notifications.dart';

void main() {
  late FakeServer server;
  late Backend phone;
  late FakeNotificationService push;

  setUp(() {
    server = FakeServer();
    phone = server.phone();
    push = FakeNotificationService();
  });

  Future<NotificationsCubit> started() async {
    final cubit = NotificationsCubit(push, devices: phone.devices);
    addTearDown(cubit.close);
    await cubit.start();
    return cubit;
  }

  Future<String> signUp() async => (await phone.auth.signUp(
          name: 'Amina Benali', email: 'amina@x.dz', password: 'secret123'))
      .id;

  test('without Firebase (Windows, web, tests) it is "unsupported"', () async {
    final cubit = NotificationsCubit(const NoNotificationService());
    addTearDown(cubit.close);
    await cubit.start();
    expect(cubit.state.permission, NotificationPermission.unsupported);
    expect(cubit.state.isSupported, isFalse);
    expect(cubit.state.token, isNull);

    await cubit.requestPermission(); // does nothing
    expect(cubit.state.permission, NotificationPermission.unsupported);
  });

  test('start reads the permission and the token', () async {
    final cubit = await started();
    expect(push.started, isTrue);
    expect(cubit.state.permission, NotificationPermission.notAsked);
    expect(cubit.state.token, 'fcm-token-1');
    // Signed out: nothing saved online.
    expect(server.deviceTokens, isEmpty);
  });

  test('asking for permission: allowed or refused', () async {
    final cubit = await started();
    await cubit.requestPermission();
    expect(push.prompts, 1);
    expect(cubit.state.permission, NotificationPermission.granted);
    expect(cubit.state.asking, isFalse);

    push
      ..current = NotificationPermission.notAsked
      ..answer = NotificationPermission.denied;
    final other = await started();
    await other.requestPermission();
    expect(other.state.permission, NotificationPermission.denied);
  });

  test('signing in saves the token for the account; a new token too',
      () async {
    final cubit = await started();
    final userId = await signUp();

    await cubit.accountChanged(signedIn: true);
    expect(server.deviceTokens, {'fcm-token-1': userId});

    push.refreshToken('fcm-token-2');
    await pumpEventQueue();
    expect(cubit.state.token, 'fcm-token-2');
    expect(server.deviceTokens['fcm-token-2'], userId);
  });

  test('log out forgets the token online', () async {
    final cubit = await started();
    await signUp();
    await cubit.accountChanged(signedIn: true);

    await cubit.forgetToken();
    expect(server.deviceTokens, isEmpty);

    // Signed out: a new token is not saved.
    push.refreshToken('fcm-token-2');
    await pumpEventQueue();
    expect(server.deviceTokens, isEmpty);
  });

  test('offline, saving and forgetting the token fail quietly', () async {
    final cubit = await started();
    await signUp();
    server.offline = true;

    await cubit.accountChanged(signedIn: true);
    expect(server.deviceTokens, isEmpty);
    await cubit.forgetToken(); // must not throw or block log out
  });

  test('a token saved by another account is not taken over', () async {
    server.deviceTokens['fcm-token-1'] = 'someone-else';
    final cubit = await started();
    await signUp();
    await cubit.accountChanged(signedIn: true); // must not throw
    expect(server.deviceTokens, {'fcm-token-1': 'someone-else'});
  });

  test('a tapped notification asks to open its bill once', () async {
    final cubit = await started();
    push.tap('b1');
    await pumpEventQueue();
    expect(cubit.state.openBillId, 'b1');

    cubit.billOpened();
    expect(cubit.state.openBillId, isNull);
  });

  test('the token is saved with the app language, and again when it changes',
      () async {
    final cubit = await started();
    await signUp();
    await cubit.accountChanged(signedIn: true, language: 'fr');
    expect(server.tokenLanguages['fcm-token-1'], 'fr');

    await cubit.languageChanged('ar');
    expect(server.tokenLanguages['fcm-token-1'], 'ar');

    // Signed out: a language change saves nothing.
    await cubit.forgetToken();
    await cubit.languageChanged('en');
    expect(server.deviceTokens, isEmpty);
  });

  test('household news: counted when received, Family asked for when tapped',
      () async {
    final cubit = await started();
    push.receiveHouseholdUpdate();
    await pumpEventQueue();
    expect(cubit.state.householdUpdates, 1);
    push.receiveHouseholdUpdate();
    await pumpEventQueue();
    expect(cubit.state.householdUpdates, 2);

    push.tapHousehold();
    await pumpEventQueue();
    expect(cubit.state.openFamily, isTrue);
    cubit.familyOpened();
    expect(cubit.state.openFamily, isFalse);
  });
}
