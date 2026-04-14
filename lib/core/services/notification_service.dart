// ignore_for_file: unawaited_futures

import 'package:feedback_to_vfd/core/utils/custom_log_file.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';

class NotificationService {
  NotificationService._internal();
  static final NotificationService _notificationService =
      NotificationService._internal();

  static NotificationService get instance => _notificationService;

  AndroidNotificationChannel androidChannel = const AndroidNotificationChannel(
    'high_importance_channel',
    'High Importance Notifications',
    description: 'This channel is used for important notifications.',
    importance: Importance.high,
  );

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> initializeNotifications({bool isDev = false}) async {
    if (_initialized) {
      return;
    }

    // Only enable debug logging in development mode
    if (isDev) {
      OneSignal.Debug.setLogLevel(OSLogLevel.verbose);
    }

    OneSignal.initialize('e28b7aca-f093-4262-9019-3369d29be7dd');
    await OneSignal.Notifications.requestPermission(true);
    OneSignal.User.pushSubscription.optIn();

    OneSignal.User.addObserver((state) {
      final userState = state.jsonRepresentation();
      kLogs('OneSignal user changed: $userState');
    });

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const iosSettings = DarwinInitializationSettings(
      requestProvisionalPermission: true,
    );
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await flutterLocalNotificationsPlugin.initialize(settings: initSettings);

    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(androidChannel);

    OneSignal.Notifications.addForegroundWillDisplayListener((
      event,
    ) {
      // Handle incoming push notification and show using
      //Flutter Local Notifications
      _showLocalNotification(event.notification.title, event.notification.body);
    });

    OneSignal.Notifications.addClickListener((event) {
      kLogs('Notification clicked: ${event.notification.title}');
    });

    await OneSignal.Notifications.lifecycleInit();
    _initialized = true;
  }

  Future<void> loginUser(String externalId) async {
    if (!_initialized) {
      return;
    }

    await OneSignal.login(externalId);
  }

  Future<void> logoutUser() async {
    if (!_initialized) {
      return;
    }

    await OneSignal.logout();
  }

  Future<void> showFeedbackNotification({
    required String title,
    required String body,
  }) {
    return _showLocalNotification(title, body);
  }

  Future<void> _showLocalNotification(String? title, String? body) async {
    const androidDetails = AndroidNotificationDetails(
      'high_importance_channel',
      'High Importance Notifications',
      channelDescription: 'This channel is used for important notifications.',
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );
    const generalNotificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await flutterLocalNotificationsPlugin.show(
      id: 0,
      title: title,
      body: body,
      notificationDetails: generalNotificationDetails,
    );
  }
}
