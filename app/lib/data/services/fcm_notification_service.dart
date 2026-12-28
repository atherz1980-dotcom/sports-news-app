import 'dart:async';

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
Future<void> nabdSportBackgroundMessageHandler(
  Map<String, dynamic> messageData,
) async {
  final notification = IncomingNotification(
    title: messageData['title']?.toString() ?? '',
    body: messageData['body']?.toString() ?? '',
    articleId: messageData['articleId']?.toString(),
    articleUrl: messageData['articleUrl']?.toString(),
  );
  if (notification.title.isEmpty && notification.body.isEmpty) {
    return;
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
    if (fcmEnabled && fcmGateway != null) {
      return FcmNotificationService(gateway: fcmGateway);
    }
    return LocalNotificationService();
  }
}
