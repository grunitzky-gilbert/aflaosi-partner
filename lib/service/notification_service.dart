import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:partners/authenticationFiles/login.dart';
import 'package:partners/firebase_options.dart';
import 'package:partners/service/api_calls.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Best practice: Reuse the channel details consistently
  const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
    "aflaosi_general",
    "aflaosi",
    channelDescription: "aflaosi general notifications",
    icon: 'launch_background',
    importance: Importance.max,
    priority: Priority.high,
    ticker: 'ticker',
  );

  if (message.notification != null && !kIsWeb) {
    final FlutterLocalNotificationsPlugin localPlugin =
        FlutterLocalNotificationsPlugin();
    await localPlugin.show(
      id: message.notification.hashCode ?? 0,
      title: message.notification?.title ?? '',
      body: message.notification?.body ?? '',
      notificationDetails: const NotificationDetails(android: androidDetails),
      payload: jsonEncode(message.data), // Serialize complete data map
    );
  }
  print('Handling a background message ${message.messageId}');
}

class NotificationService {
  NotificationService._internal();
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;

  static final _fcm = FirebaseMessaging.instance;
  static final _local = FlutterLocalNotificationsPlugin();
  final call_api callCenter = call_api();

  bool isFlutterLocalNotificationsInitialized = false;

  // Unified Android Notification Details config
  static const AndroidNotificationDetails _androidDetails =
      AndroidNotificationDetails(
        "aflaosi_general",
        "aflaosi",
        channelDescription: "aflaosi general notifications",
        icon: 'launch_background',
        importance: Importance.max,
        priority: Priority.high,
        ticker: 'ticker',
      );

  Future<void> init() async {
    await _fcm.requestPermission();

    if (!kIsWeb) {
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const DarwinInitializationSettings initializationSettingsDarwin =
          DarwinInitializationSettings(
            requestAlertPermission: true,
            requestBadgePermission: true,
            requestSoundPermission: true,
          );

      const InitializationSettings settings = InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsDarwin,
      );

      // Setup channels for Android foreground heads-up display
      final androidPlugin = _local
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      if (androidPlugin != null) {
        await androidPlugin.createNotificationChannel(
          const AndroidNotificationChannel(
            "aflaosi_general",
            "aflaosi",
            description: "aflaosi general notifications",
            importance: Importance.max,
          ),
        );
      }

      await _local.initialize(
        settings: settings,
        onDidReceiveNotificationResponse: _onNotificationClick,
      );

      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    }

    await _fcm.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    FirebaseMessaging.onMessage.listen(_showInApp);
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNavigation);

    final message = await _fcm.getInitialMessage();
    if (message != null) {
      _handleNavigation(message);
    }
  }

  static void _showInApp(RemoteMessage message) {
    if (kIsWeb) {
      Get.snackbar(
        message.notification?.title ?? "New Message",
        message.notification?.body ?? "",
        snackPosition: SnackPosition.TOP,
        onTap: (_) => _handleInAppClick(message),
      );
    } else {
      _local.show(
        id: message.notification.hashCode ?? 0,
        title: message.notification?.title ?? '',
        body: message.notification?.body ?? '',
        notificationDetails: const NotificationDetails(
          android: _androidDetails,
        ),
        payload: jsonEncode(message.data), // Keep payload format standardized
      );
    }
  }

  static void _handleInAppClick(RemoteMessage message) {
    // Since _handleNavigation is instance-based, you might need
    // to make it static or use a service locator.
    NotificationService()._handleNavigation(message);
  }

  void _onNotificationClick(NotificationResponse response) {
    NotificationService()._handleNavigation(
      RemoteMessage(data: jsonDecode(response.payload ?? '{}')),
    );
  }

  void _handleNavigation(RemoteMessage message) {
    Get.offAll(() => LoginScreen());
  }
}
