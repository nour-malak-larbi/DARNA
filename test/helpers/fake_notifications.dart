import 'dart:async';

import 'package:darna_app/core/services/notification_service.dart';

/// A pretend Firebase: the test decides the permission answer, the token,
/// and when a notification is tapped.
class FakeNotificationService implements NotificationService {
  FakeNotificationService({
    this.current = NotificationPermission.notAsked,
    this.answer = NotificationPermission.granted,
    this.currentToken = 'fcm-token-1',
  });

  NotificationPermission current;

  /// What the user picks in the permission prompt.
  NotificationPermission answer;
  String? currentToken;
  int prompts = 0;
  bool started = false;

  final _tokens = StreamController<String>.broadcast();
  final _bills = StreamController<String>.broadcast();
  final _householdUpdates = StreamController<void>.broadcast();
  final _openedHousehold = StreamController<void>.broadcast();

  /// A "someone joined" message arrives while the app is open.
  void receiveHouseholdUpdate() => _householdUpdates.add(null);

  /// The user taps a "someone joined" notification.
  void tapHousehold() => _openedHousehold.add(null);

  /// Firebase replaces the token.
  void refreshToken(String token) {
    currentToken = token;
    _tokens.add(token);
  }

  /// The user taps a notification naming [billId].
  void tap(String billId) => _bills.add(billId);

  @override
  Future<void> init() async => started = true;

  @override
  Future<NotificationPermission> permission() async => current;

  @override
  Future<NotificationPermission> requestPermission() async {
    prompts++;
    return current = answer;
  }

  @override
  Future<String?> token() async => currentToken;

  @override
  Stream<String> get tokenChanges => _tokens.stream;

  @override
  Stream<String> get openedBills => _bills.stream;

  @override
  Stream<void> get householdUpdates => _householdUpdates.stream;

  @override
  Stream<void> get openedHousehold => _openedHousehold.stream;
}
