import 'dart:async';

class IncomingNotification {
  const IncomingNotification({
    required this.title,
    required this.body,
    this.articleId,
    this.articleUrl,
  });

  final String title;
  final String body;
  final String? articleId;
  final String? articleUrl;
}

abstract class NotificationService {
  static const String breakingNewsTopic = 'breaking_sports_ar';

  Future<void> initialize();
  Future<bool> requestPermission();
  Future<String?> getDeviceToken();
  Future<void> subscribeToTopic(String topic);
  Future<void> unsubscribeFromTopic(String topic);
  Stream<IncomingNotification> get onNotificationTap;
  Future<void> dispose();
}

class LocalNotificationService implements NotificationService {
  LocalNotificationService();

  final StreamController<IncomingNotification> _tapController =
      StreamController<IncomingNotification>.broadcast();
  final Set<String> _subscribedTopics = <String>{};
  bool _initialized = false;

  bool get isInitialized => _initialized;
  Set<String> get subscribedTopics => Set.unmodifiable(_subscribedTopics);

  @override
  Future<void> initialize() async {
    _initialized = true;
  }

  @override
  Future<bool> requestPermission() async {
    return true;
  }

  @override
  Future<String?> getDeviceToken() async {
    return null;
  }

  @override
  Future<void> subscribeToTopic(String topic) async {
    _subscribedTopics.add(topic);
  }

  @override
  Future<void> unsubscribeFromTopic(String topic) async {
    _subscribedTopics.remove(topic);
  }

  @override
  Stream<IncomingNotification> get onNotificationTap => _tapController.stream;

  @override
  Future<void> dispose() async {
    await _tapController.close();
  }
}
