import 'package:darna_app/core/services/notification_service.dart';
import 'package:equatable/equatable.dart';

/// Push notifications as Settings shows them, plus what a tapped or
/// received notification asks the app to do.
class NotificationsState extends Equatable {
  const NotificationsState({
    this.permission = NotificationPermission.unsupported,
    this.token,
    this.openBillId,
    this.asking = false,
    this.householdUpdates = 0,
    this.openFamily = false,
  });

  final NotificationPermission permission;

  /// This device's push address (shown in Settings, with Copy).
  final String? token;

  /// Set when a tapped notification names a bill; the app opens it, then
  /// calls `NotificationsCubit.billOpened`.
  final String? openBillId;

  /// The permission prompt is open.
  final bool asking;

  /// Counts household messages received while the app was open (someone
  /// joined); each new one makes the app read the household again.
  final int householdUpdates;

  /// Set when a household notification was tapped; the app shows the
  /// Family tab, then calls `NotificationsCubit.familyOpened`.
  final bool openFamily;

  bool get isSupported => permission != NotificationPermission.unsupported;

  NotificationsState copyWith({
    NotificationPermission? permission,
    String? token,
    String? Function()? openBillId,
    bool? asking,
    int? householdUpdates,
    bool? openFamily,
  }) =>
      NotificationsState(
        permission: permission ?? this.permission,
        token: token ?? this.token,
        openBillId: openBillId == null ? this.openBillId : openBillId(),
        asking: asking ?? this.asking,
        householdUpdates: householdUpdates ?? this.householdUpdates,
        openFamily: openFamily ?? this.openFamily,
      );

  @override
  List<Object?> get props =>
      [permission, token, openBillId, asking, householdUpdates, openFamily];
}
