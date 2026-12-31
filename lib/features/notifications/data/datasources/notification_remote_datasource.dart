import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

abstract class NotificationRemoteDataSource {
  Future<bool> requestPermission();
  Future<String?> getDeviceToken();
  Future<void> subscribeToTopic(String topic);
  Future<void> unsubscribeFromTopic(String topic);
  Future<void> deleteToken();
}

class NotificationRemoteDataSourceImpl implements NotificationRemoteDataSource {
  static const String allUsersTopic = 'wassal_all';
  static const String adminAlertsTopic = 'admin_alerts_8cvwKNwZroQElQqKxyrMqgRtRv42';

  final FirebaseMessaging firebaseMessaging;

  NotificationRemoteDataSourceImpl({required this.firebaseMessaging});

  /// Converts arbitrary Arabic/Unicode city names into a valid FCM topic name
  /// (`[a-zA-Z0-9-_.~%]+`).
  static String cityTopicName(String city) {
    final normalized = city.trim().toLowerCase();
    final digest = sha1.convert(utf8.encode(normalized)).toString().substring(0, 12);
    return 'city_$digest';
  }

  @override
  Future<bool> requestPermission() async {
    final settings = await firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    return settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
  }

  @override
  Future<String?> getDeviceToken() async {
    return firebaseMessaging.getToken();
  }

  @override
  Future<void> subscribeToTopic(String topic) async {
    await firebaseMessaging.subscribeToTopic(topic);
  }

  @override
  Future<void> unsubscribeFromTopic(String topic) async {
    await firebaseMessaging.unsubscribeFromTopic(topic);
  }

  @override
  Future<void> deleteToken() async {
    await firebaseMessaging.deleteToken();
  }
}
