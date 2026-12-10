import 'dart:async';

import 'package:darna_app/core/services/device_token_remote.dart';
import 'package:darna_app/core/services/notification_service.dart';
import 'package:darna_app/features/profile/logic/notifications_state.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Push notifications: the permission, this device's token (saved online
/// for the signed-in account) and bills to open from tapped notifications.
/// Nothing here can stop the app: every failure is only logged.
class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit(this._service, {this._devices})
      : super(const NotificationsState());

  final NotificationService _service;
  final DeviceTokenRemote? _devices;
  final _subscriptions = <StreamSubscription<Object?>>[];
  bool _signedIn = false;

  /// Waits at most this long for the server on log out.
  static const _logOutTimeout = Duration(seconds: 5);

  /// Reads the permission and token, and starts listening for new tokens
  /// and tapped notifications.
  Future<void> start() async {
    try {
      await _service.init();
      final permission = await _service.permission();
      if (isClosed) return;
      emit(state.copyWith(permission: permission));
      _subscriptions
        ..add(_service.tokenChanges.listen(_setToken))
        ..add(_service.openedBills.listen(
            (id) => emit(state.copyWith(openBillId: () => id))));
      final token = await _service.token();
      if (token != null) await _setToken(token);
    } catch (e) {
      debugPrint('NotificationsCubit: not started: $e');
    }
  }

  /// Asks the user (Android 13+ shows the system prompt).
  Future<void> requestPermission() async {
    if (!state.isSupported || state.asking) return;
    emit(state.copyWith(asking: true));
    try {
      final permission = await _service.requestPermission();
      if (isClosed) return;
      emit(state.copyWith(permission: permission, asking: false));
      if (state.token == null) {
        final token = await _service.token();
        if (token != null) await _setToken(token);
      }
    } catch (e) {
      debugPrint('NotificationsCubit: permission: $e');
      if (!isClosed) emit(state.copyWith(asking: false));
    }
  }

  /// Signing in saves this device's token for the account.
  Future<void> accountChanged({required bool signedIn}) async {
    _signedIn = signedIn;
    if (signedIn) await _saveToken();
  }

  /// Before log out: forgets the token online, so the next account on this
  /// phone does not get this one's messages. Never blocks log out for long.
  Future<void> forgetToken() async {
    final token = state.token;
    _signedIn = false;
    if (token == null || _devices == null) return;
    try {
      await _devices.remove(token).timeout(_logOutTimeout);
    } catch (e) {
      debugPrint('NotificationsCubit: token not removed: $e');
    }
  }

  /// The app opened [NotificationsState.openBillId].
  void billOpened() => emit(state.copyWith(openBillId: () => null));

  Future<void> _setToken(String token) async {
    if (isClosed) return;
    // Debug builds only: easy to copy from the `flutter run` terminal for a
    // test message in the Firebase console.
    if (kDebugMode) debugPrint('FCM token: $token');
    emit(state.copyWith(token: token));
    await _saveToken();
  }

  Future<void> _saveToken() async {
    final token = state.token;
    if (!_signedIn || token == null || _devices == null) return;
    try {
      await _devices.save(token);
    } catch (e) {
      // Offline or not allowed: tried again at the next sign-in or start.
      debugPrint('NotificationsCubit: token not saved: $e');
    }
  }

  @override
  Future<void> close() async {
    for (final s in _subscriptions) {
      await s.cancel();
    }
    return super.close();
  }
}
