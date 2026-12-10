import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Firebase Cloud Messaging for "new order in your zone" notifications.
///
/// When the app is in the background or closed, Android shows the
/// notification itself (on the high-priority `new_orders` channel created in
/// MainActivity.kt). When the app is open, [onNewOrder] is called instead so
/// the list can refresh right away.
class PushNotificationService {
  PushNotificationService({FirebaseMessaging? messaging})
      : _messaging = messaging ?? FirebaseMessaging.instance;

  final FirebaseMessaging _messaging;
  final List<StreamSubscription<dynamic>> _subs = [];
  bool _listening = false;

  /// Starts listening. Safe to call more than once.
  Future<void> start({
    required Future<void> Function(String token) onToken,
    required void Function(String? orderId) onNewOrder,
    required void Function(String? orderId) onOpened,
  }) async {
    if (_listening) return;
    _listening = true;

    // getToken/onTokenRefresh/deleteToken are marked deprecated in favour of the
    // new FID-based register()/onRegistered API. We keep the classic FCM
    // registration token on purpose: it's what firebase-admin's send() on the
    // backend targets.
    // ignore: deprecated_member_use
    _subs.add(_messaging.onTokenRefresh.listen((token) {
      unawaited(onToken(token));
    }));
    _subs.add(FirebaseMessaging.onMessage.listen((message) {
      if (message.data['type'] == 'NEW_ORDER') {
        onNewOrder(message.data['order_id']);
      }
    }));
    _subs.add(FirebaseMessaging.onMessageOpenedApp.listen((message) {
      onOpened(message.data['order_id']);
    }));

    // App launched by tapping a notification while it was closed.
    final initial = await _messaging.getInitialMessage();
    if (initial != null) {
      onOpened(initial.data['order_id']);
    }
  }

  /// Asks for notification permission (Android 13+) and returns the device
  /// token, or null if the driver refused or Firebase isn't reachable.
  Future<String?> requestPermissionAndGetToken() async {
    try {
      final settings = await _messaging.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        return null;
      }
      // ignore: deprecated_member_use
      return await _messaging.getToken();
    } catch (e) {
      debugPrint('Push token unavailable: $e');
      return null;
    }
  }

  /// Called on logout so the next driver on this phone gets a fresh token.
  Future<void> deleteToken() async {
    try {
      // ignore: deprecated_member_use
      await _messaging.deleteToken();
    } catch (_) {}
  }
}
