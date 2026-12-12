import 'dart:async';

/// Whether the app may show notifications.
enum NotificationPermission {
  /// This platform has no push notifications in Darna (Windows, web,
  /// tests): only Android has them.
  unsupported,

  /// Not asked yet.
  notAsked,
  granted,
  denied,
}

/// Push notifications (Firebase Cloud Messaging on Android).
///
/// The service shows notifications itself, in every app state: a banner
/// while the app is open, the system tray otherwise. The app only needs the
/// permission, the token, which bill a tapped notification names, and
/// household news (data `type: member_joined`, sent by the server when
/// someone joins).
abstract class NotificationService {
  /// Prepares the notification channel and the message listeners. Call once,
  /// before the other methods.
  Future<void> init();

  Future<NotificationPermission> permission();

  /// Shows the system prompt (Android 13+) and returns the answer.
  Future<NotificationPermission> requestPermission();

  /// This device's address for push messages, or null when there is none
  /// (unsupported platform, or Firebase not reachable yet).
  Future<String?> token();

  /// A new token, when Firebase replaces the old one.
  Stream<String> get tokenChanges;

  /// The bill id of each tapped notification that names one (data key
  /// `bill_id`), including the one that started the app.
  Stream<String> get openedBills;

  /// A household message (someone joined) arrived while the app was open:
  /// the household should be read again.
  Stream<void> get householdUpdates;

  /// A household message was tapped (including the one that started the
  /// app): show the Family tab.
  Stream<void> get openedHousehold;
}

/// The data a server message carries (see `supabase/functions/send-push`).
abstract final class PushData {
  /// What the message is about.
  static const type = 'type';

  /// [type] of "someone joined your household".
  static const memberJoined = 'member_joined';

  /// The bill to open when tapped.
  static const billId = 'bill_id';
}

/// No notifications: Windows, web and tests.
class NoNotificationService implements NotificationService {
  const NoNotificationService();

  @override
  Future<void> init() async {}

  @override
  Future<NotificationPermission> permission() async =>
      NotificationPermission.unsupported;

  @override
  Future<NotificationPermission> requestPermission() async =>
      NotificationPermission.unsupported;

  @override
  Future<String?> token() async => null;

  @override
  Stream<String> get tokenChanges => const Stream.empty();

  @override
  Stream<String> get openedBills => const Stream.empty();

  @override
  Stream<void> get householdUpdates => const Stream.empty();

  @override
  Stream<void> get openedHousehold => const Stream.empty();
}
