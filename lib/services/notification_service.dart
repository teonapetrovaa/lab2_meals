import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
  FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;


    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinInit = DarwinInitializationSettings();

    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: darwinInit,
      macOS: darwinInit,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        debugPrint('Notification tapped: ${response.payload}');
      },
    );


    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );


    final token = await _messaging.getToken();
    debugPrint('FCM token: $token');


    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _showLocalNotificationFromMessage(message);
    });

    _initialized = true;
  }

  Future<void> _showLocalNotificationFromMessage(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    const androidDetails = AndroidNotificationDetails(
      'fcm_channel',
      'Firebase messages',
      channelDescription: 'Notifications from Firebase Cloud Messaging',
      importance: Importance.max,
      priority: Priority.high,
    );

    const details = NotificationDetails(
      android: androidDetails,
    );

    await _localNotifications.show(
      notification.hashCode,
      notification.title,
      notification.body,
      details,
      payload: 'from_fcm',
    );
  }

  Future<void> scheduleDailyReminder() async {
    const androidDetails = AndroidNotificationDetails(
      'daily_channel',
      'Daily reminders',
      channelDescription: 'Daily reminder to see recipe of the day',
      importance: Importance.max,
      priority: Priority.high,
    );

    const details = NotificationDetails(
      android: androidDetails,
    );

    await _localNotifications.periodicallyShow(
      0,
      'Recipe of the day',
      'Отвори ја апликацијата и види случаен рецепт за денес',
      RepeatInterval.daily,
      details,
      androidAllowWhileIdle: true,
    );
  }

  /// 🔔 Рачна тест нотификација – веднаш
  Future<void> showTestNotificationNow() async {
    const androidDetails = AndroidNotificationDetails(
      'test_channel',
      'Test notifications',
      channelDescription: 'Channel for manual test notifications',
      importance: Importance.max,
      priority: Priority.high,
    );

    const details = NotificationDetails(
      android: androidDetails,
    );

    await _localNotifications.show(
      999,
      'Test notification',
      'Ова е тест нотификација од апликацијата 🙂',
      details,
      payload: 'test',
    );
  }
}
