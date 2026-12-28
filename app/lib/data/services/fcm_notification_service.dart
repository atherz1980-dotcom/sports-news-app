import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'notification_service.dart';

abstract class FcmGateway {
  Future<void> initializeApp();
  Future<bool> requestPermission();
  Future<String?> getToken();
  Future<void> subscribeToTopic(String topic);
  Future<void> unsubscribeFromTopic(String topic);
  void registerForegroundHandler(
    void Function(IncomingNotification notification) onMessage,
  );
  void registerOpenedAppHandler(
    void Function(IncomingNotification notification) onMessageOpenedApp,
  );
  Future<IncomingNotification?> getInitialMessage();
}

@pragma('vm:entry-point')
Future<void> nabdSportFirebaseBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } on Object catch (error) {
    debugPrint('FCM background init skipped: $error');
  }
}

IncomingNotification _mapRemoteMessage(RemoteMessage message) {
  return IncomingNotification(
    title: message.notification?.title ??
        message.data['title']?.toString() ??
        '',
    body:
        message.notification?.body ?? message.data['body']?.toString() ?? '',
    articleId: message.data['articleId']?.toString(),
    articleUrl: message.data['articleUrl']?.toString(),
  );
}

class FirebaseFcmGateway implements FcmGateway {
  FirebaseFcmGateway();

  FirebaseMessaging get _messaging => FirebaseMessaging.instance;

  @override
  Future<void> initializeApp() async {
    await Firebase.initializeApp();
    FirebaseMessaging.onBackgroundMessage(nabdSportFirebaseBackgroundHandler);
  }

  @override
  Future<bool> requestPermission() async {
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    return settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
  }

  @override
  Future<String?> getToken() async {
    try {
      final tokenFuture = _messaging.onRegistered.first.timeout(
        const Duration(seconds: 5),
      );
      await _messaging.register();
      return await tokenFuture;
    } on Object {
      return null;
    }
  }

  @override
  Future<void> subscribeToTopic(String topic) =>
      _messaging.subscribeToTopic(topic);

  @override
  Future<void> unsubscribeFromTopic(String topic) =>
      _messaging.unsubscribeFromTopic(topic);

  @override
  void registerForegroundHandler(
    void Function(IncomingNotification notification) onMessage,
  ) {
    FirebaseMessaging.onMessage.listen((message) {
      onMessage(_mapRemoteMessage(message));
    });
  }

  @override
  void registerOpenedAppHandler(
    void Function(IncomingNotification notification) onMessageOpenedApp,
  ) {
    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      onMessageOpenedApp(_mapRemoteMessage(message));
    });
  }

  @override
  Future<IncomingNotification?> getInitialMessage() async {
    final message = await _messaging.getInitialMessage();
    return message == null ? null : _mapRemoteMessage(message);
  }
}

class FcmNotificationService implements NotificationService {
  FcmNotificationService({required this._gateway});

  final FcmGateway _gateway;
  final StreamController<IncomingNotification> _tapController =
      StreamController<IncomingNotification>.broadcast();
  final StreamController<IncomingNotification> _foregroundController =
      StreamController<IncomingNotification>.broadcast();

  bool _initialized = false;

  bool get isInitialized => _initialized;
  Stream<IncomingNotification> get onForegroundMessage =>
      _foregroundController.stream;

  @override
  Future<void> initialize() async {
    if (_initialized) return;
    await _gateway.initializeApp();

    _gateway.registerForegroundHandler((notification) {
      if (!_foregroundController.isClosed) {
        _foregroundController.add(notification);
      }
    });

    _gateway.registerOpenedAppHandler((notification) {
      if (!_tapController.isClosed) {
        _tapController.add(notification);
      }
    });

    final initial = await _gateway.getInitialMessage();
    if (initial != null && !_tapController.isClosed) {
      _tapController.add(initial);
    }
    _initialized = true;
  }

  @override
  Future<bool> requestPermission() => _gateway.requestPermission();

  @override
  Future<String?> getDeviceToken() => _gateway.getToken();

  @override
  Future<void> subscribeToTopic(String topic) =>
      _gateway.subscribeToTopic(topic);

  @override
  Future<void> unsubscribeFromTopic(String topic) =>
      _gateway.unsubscribeFromTopic(topic);

  @override
  Stream<IncomingNotification> get onNotificationTap => _tapController.stream;

  @override
  Future<void> dispose() async {
    await _foregroundController.close();
    await _tapController.close();
  }
}

class NotificationServiceFactory {
  const NotificationServiceFactory._();

  static NotificationService create({
    required bool fcmEnabled,
    FcmGateway? fcmGateway,
  }) {
    if (fcmEnabled) {
      return FcmNotificationService(gateway: fcmGateway ?? FirebaseFcmGateway());
    }
    return LocalNotificationService();
  }

  static Future<NotificationService> createInitialized({
    required bool fcmEnabled,
    FcmGateway? fcmGateway,
  }) async {
    final candidate = create(fcmEnabled: fcmEnabled, fcmGateway: fcmGateway);
    try {
      await candidate.initialize();
      return candidate;
    } on Object catch (error) {
      debugPrint('FCM unavailable, falling back to local mode: $error');
      await candidate.dispose();
      final fallback = LocalNotificationService();
      await fallback.initialize();
      return fallback;
    }
  }
}
