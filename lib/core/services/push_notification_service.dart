import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Push notifications (FCM).
///
/// Setup once: `flutterfire configure`, uncomment `Firebase.initializeApp(...)`
/// in main.dart, then call `FcmPushNotificationService().init()` after login.
/// See PUSH_SETUP.txt.
abstract class PushNotificationService {
  Future<void> init();
  Future<String?> deviceToken();

  /// Every pushed message: {id, title, body, data, receivedAt}.
  Stream<Map<String, dynamic>> get onMessage;
}

class NoopPushNotificationService implements PushNotificationService {
  @override
  Future<void> init() async {}
  @override
  Future<String?> deviceToken() async => null;
  @override
  Stream<Map<String, dynamic>> get onMessage => const Stream.empty();
}

/// Real implementation on top of firebase_messaging.
///
/// - App OPEN: FCM shows nothing by itself, so we show a local notification
///   and emit the message on [onMessage].
/// - App in BACKGROUND / CLOSED: the system tray shows it automatically (the
///   message must contain a `notification` block). When the user taps it we
///   emit the message so the app can store it.
///
/// The service stays in `core`: it only emits plain maps. The notifications
/// feature turns them into `NotificationModel`s (see PUSH_SETUP.txt).
class FcmPushNotificationService implements PushNotificationService {
  /// Messages emitted before anyone listens (e.g. the notification that
  /// opened a closed app) wait here and are flushed on the first listener.
  final _pending = <Map<String, dynamic>>[];

  late final _controller = StreamController<Map<String, dynamic>>.broadcast(
    onListen: () => scheduleMicrotask(_flushPending),
  );

  final _local = FlutterLocalNotificationsPlugin();

  /// FCM is available on Android / iOS only. On Windows and Chrome [init]
  /// does nothing, so the app still runs there.
  static bool get supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  Future<void> init() async {
    if (!supported) return;

    final fcm = FirebaseMessaging.instance;
    await fcm.requestPermission(); // iOS + Android 13+

    await _local.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
    );

    FirebaseMessaging.onMessage.listen((message) {
      _emit(message);
      _showLocal(message);
    });
    FirebaseMessaging.onMessageOpenedApp.listen(_emit);

    // App was closed and opened by tapping a notification.
    final initial = await fcm.getInitialMessage();
    if (initial != null) _emit(initial);
  }

  /// Send this token to your server so it can notify this device.
  @override
  Future<String?> deviceToken() async =>
      supported ? FirebaseMessaging.instance.getToken() : null;

  @override
  Stream<Map<String, dynamic>> get onMessage => _controller.stream;

  void _emit(RemoteMessage m) {
    final map = {
      'id': m.messageId ?? DateTime.now().microsecondsSinceEpoch.toString(),
      'title': m.notification?.title,
      'body': m.notification?.body,
      'data': Map<String, dynamic>.from(m.data),
      'receivedAt': m.sentTime,
    };
    if (_controller.hasListener) {
      _controller.add(map);
    } else {
      _pending.add(map); // nobody listening yet, keep it
    }
  }

  void _flushPending() {
    for (final map in _pending) {
      _controller.add(map);
    }
    _pending.clear();
  }

  Future<void> _showLocal(RemoteMessage m) async {
    final n = m.notification;
    if (n == null) return;
    await _local.show(
      m.hashCode,
      n.title,
      n.body,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'tabibak_default',
          'تنبيهات طبيبك',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  Future<void> dispose() => _controller.close();
}