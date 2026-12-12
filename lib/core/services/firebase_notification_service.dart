import 'dart:async';

import 'package:darna_app/core/services/notification_service.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show Color;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Called by Firebase in a separate background isolate when a message
/// arrives while the app is in the background or closed. Must be a
/// top-level function.
///
/// Messages with a `notification` part (like the Firebase console's test
/// messages) are shown in the tray by Android itself, so there is nothing
/// to do here; it is registered so data-only messages wake the app too.
@pragma('vm:entry-point')
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {
  debugPrint('Push in background: ${message.messageId}');
}

/// Firebase Cloud Messaging, with `flutter_local_notifications` for the
/// banner while the app is open (Firebase does not show one by itself).
/// Android only.
class FirebaseNotificationService implements NotificationService {
  FirebaseNotificationService({
    FirebaseMessaging? messaging,
    FlutterLocalNotificationsPlugin? local,
  })  : _messaging = messaging ?? FirebaseMessaging.instance,
        _local = local ?? FlutterLocalNotificationsPlugin();

  final FirebaseMessaging _messaging;
  final FlutterLocalNotificationsPlugin _local;
  final _openedBills = StreamController<String>.broadcast();
  final _householdUpdates = StreamController<void>.broadcast();
  final _openedHousehold = StreamController<void>.broadcast();

  /// The "Darna reminders" channel. Android shows notifications on a
  /// high-importance channel as a banner.
  static const channel = AndroidNotificationChannel(
    'darna_reminders',
    'Darna reminders',
    description: 'Bill reminders and household updates',
    importance: Importance.high,
  );

  /// Tints the notification icon (DarnaColors.primary; the same value as
  /// `notification_color` in android/app/src/main/res/values/colors.xml).
  static const _darnaGreen = Color(0xFF0F4D46);

  /// The message key that names a bill to open when tapped.
  static const billIdKey = PushData.billId;

  /// The banner payload of a household message (a bill's payload is its id).
  static const _householdPayload = '#household';

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _local.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  @override
  Future<void> init() async {
    await _local.initialize(
      settings: const InitializationSettings(
        // White silhouette of the logo (android/app/src/main/res/drawable-*).
        android: AndroidInitializationSettings('@drawable/ic_notification'),
      ),
      // A tapped banner (shown while the app was open).
      onDidReceiveNotificationResponse: (response) =>
          _open(response.payload),
    );
    await _android?.createNotificationChannel(channel);

    // App open: Firebase only delivers the message, so show it ourselves.
    FirebaseMessaging.onMessage.listen((m) {
      if (_isHousehold(m)) _householdUpdates.add(null);
      _showBanner(m);
    });
    // App in the background: the tray notification was tapped.
    FirebaseMessaging.onMessageOpenedApp.listen((m) => _open(_payloadOf(m)));
    // App closed: the tray notification started it. Kept until the app
    // listens to [openedBills] / [openedHousehold].
    final initial = await _messaging.getInitialMessage();
    if (initial != null) {
      _launchHousehold = _isHousehold(initial);
      _launchBill = initial.data[billIdKey] as String?;
    }
  }

  /// The bill named by the notification that started the app.
  String? _launchBill;

  /// The notification that started the app was a household message.
  bool _launchHousehold = false;

  static bool _isHousehold(RemoteMessage m) =>
      m.data[PushData.type] == PushData.memberJoined;

  /// What tapping [m] should open: the household or a bill id.
  static String? _payloadOf(RemoteMessage m) =>
      _isHousehold(m) ? _householdPayload : m.data[billIdKey] as String?;

  void _open(String? payload) {
    if (payload == _householdPayload) {
      _openedHousehold.add(null);
    } else if (payload != null && payload.isNotEmpty) {
      _openedBills.add(payload);
    }
  }

  Future<void> _showBanner(RemoteMessage message) async {
    final n = message.notification;
    if (n == null) return;
    await _local.show(
      id: message.hashCode,
      title: n.title,
      body: n.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          channel.id,
          channel.name,
          channelDescription: channel.description,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@drawable/ic_notification',
          color: _darnaGreen,
        ),
      ),
      payload: _payloadOf(message),
    );
  }

  static NotificationPermission _fromStatus(AuthorizationStatus s) =>
      switch (s) {
        AuthorizationStatus.authorized ||
        AuthorizationStatus.provisional =>
          NotificationPermission.granted,
        AuthorizationStatus.denied ||
        AuthorizationStatus.deniedPermanently =>
          NotificationPermission.denied,
        AuthorizationStatus.notDetermined => NotificationPermission.notAsked,
      };

  @override
  Future<NotificationPermission> permission() async =>
      _fromStatus((await _messaging.getNotificationSettings())
          .authorizationStatus);

  @override
  Future<NotificationPermission> requestPermission() async =>
      _fromStatus((await _messaging.requestPermission()).authorizationStatus);

  // The classic FCM registration token: it is what the Firebase console's
  // "Send test message" expects. firebase_messaging 17 marks it deprecated
  // in favour of register()/onRegistered (an installation ID); move once
  // the console and server sending accept that ID.
  @override
  // ignore: deprecated_member_use
  Future<String?> token() => _messaging.getToken();

  @override
  // ignore: deprecated_member_use
  Stream<String> get tokenChanges => _messaging.onTokenRefresh;

  @override
  Stream<String> get openedBills async* {
    final launch = _launchBill;
    _launchBill = null;
    if (launch != null && launch.isNotEmpty) yield launch;
    yield* _openedBills.stream;
  }

  @override
  Stream<void> get householdUpdates => _householdUpdates.stream;

  @override
  Stream<void> get openedHousehold async* {
    final launch = _launchHousehold;
    _launchHousehold = false;
    if (launch) yield null;
    yield* _openedHousehold.stream;
  }
}
