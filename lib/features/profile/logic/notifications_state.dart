import 'package:darna_app/core/services/notification_service.dart';
import 'package:equatable/equatable.dart';

/// Push notifications as Settings shows them, plus a bill to open after a
/// notification was tapped.
class NotificationsState extends Equatable {
  const NotificationsState({
    this.permission = NotificationPermission.unsupported,
    this.token,
    this.openBillId,
    this.asking = false,
  });

  final NotificationPermission permission;

  /// This device's push address (shown in Settings, with Copy).
  final String? token;

  /// Set when a tapped notification names a bill; the app opens it, then
  /// calls `NotificationsCubit.billOpened`.
  final String? openBillId;

  /// The permission prompt is open.
  final bool asking;

  bool get isSupported => permission != NotificationPermission.unsupported;

  NotificationsState copyWith({
    NotificationPermission? permission,
    String? token,
    String? Function()? openBillId,
    bool? asking,
  }) =>
      NotificationsState(
        permission: permission ?? this.permission,
        token: token ?? this.token,
        openBillId: openBillId == null ? this.openBillId : openBillId(),
        asking: asking ?? this.asking,
      );

  @override
  List<Object?> get props => [permission, token, openBillId, asking];
}
