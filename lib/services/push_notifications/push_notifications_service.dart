import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';

import 'notifications_model.dart';

enum NotificationPermissionStatus {
  granted,
  notDetermined,
  alreadDenied,
  denied,
}

class PushNotificationsRepository {
  static final PushNotificationsRepository instance =
      PushNotificationsRepository._internal();
  factory PushNotificationsRepository() => instance;
  PushNotificationsRepository._internal();

  static late FirebaseMessaging messaging;
  static final StreamController<NotificationDto> _onNotificationTapped =
      StreamController<NotificationDto>.broadcast();

  static Stream<NotificationDto> get onNotificationTapped =>
      _onNotificationTapped.stream;
  late final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;

  static void init() {
    if (kDebugMode) {
      print('initializing firebase push notification service');
    }

    messaging = FirebaseMessaging.instance;
    messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    getFcmToken();
    subscribeToTopic();
    foregroundMessageHandler();
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  }

  final AndroidNotificationChannel channel = const AndroidNotificationChannel(
    'high_importance_channel', // id
    'High Importance Notifications', // title
    description:
        'This channel is used for important notifications.', // description
    importance: Importance.high,
  );

  Future<NotificationPermissionStatus> requestPermissions() async {
    return _requestPermissionAndroid();
  }

  Future<NotificationPermissionStatus> _requestPermissionAndroid() async {
    final status = await Permission.notification.status;
    final shouldShowRequestRationale =
        await Permission.notification.shouldShowRequestRationale;

    if (status == PermissionStatus.permanentlyDenied ||
        shouldShowRequestRationale) {
      return NotificationPermissionStatus.alreadDenied;
    } else if (status == PermissionStatus.denied) {
      PermissionStatus? request;
      try {
        request = await Permission.notification.request();
      } catch (e) {
        if (kDebugMode) {
          print('status $e');
        }
      }
      if (request?.isGranted ?? false) {
        return NotificationPermissionStatus.granted;
      } else {
        return NotificationPermissionStatus.denied;
      }
    } else {
      return NotificationPermissionStatus.granted;
    }
  }

  static Future<void> getFcmToken() async {
    final token = await messaging.getToken();
    if (kDebugMode) {
      print('Registration Token: $token');
    }
  }

  static void foregroundMessageHandler() {
    PushNotificationsRepository.instance.setupFlutterNotifications();
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      if (kDebugMode) {
        print('Got a message whilst in the foreground!');
        print('Message data: ${message.data}');
      }

      final notification = NotificationDto.fromRemoteMessage(message);
      print('notification data:$notification');
      if (message.notification != null) {
        PushNotificationsRepository.instance
            .showFlutterNotification(notification);
      }
    });
  }

  Future<void> handleBackgroundNotification({
    required RemoteMessage message,
  }) async {
    final newNotification = NotificationDto.fromRemoteMessage(
      message,
    );

    if (message.notification == null) {
      await showFlutterNotification(newNotification);
    }
  }

  Future<void> handleNotificationTap(
      NotificationResponse notificationResponse) async {
    if (kDebugMode) {
      print('Notification tapped with id: ${notificationResponse.id}');
    }
    if (notificationResponse.payload != null) {
      _onNotificationTapped.add(NotificationDto.fromPayload(
        notificationResponse.payload!,
      ));
    }
  }

  Future<void> setupFlutterNotifications() async {
    final initializationSettingsAndroid = InitializationSettings(
      android: const AndroidInitializationSettings('mipmap/launcher_icon'),
      iOS: DarwinInitializationSettings(
          notificationCategories: [],
          onDidReceiveLocalNotification: (id, title, body, payload) {
            if (payload != null) {
              _onNotificationTapped.add(NotificationDto.fromPayload(
                payload,
              ));
            }
          }),
    );

    flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
    await flutterLocalNotificationsPlugin.initialize(
      initializationSettingsAndroid,
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
      onDidReceiveNotificationResponse: handleNotificationTap,
    );
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  Future<void> showFlutterNotification(NotificationDto notification) async {
    await flutterLocalNotificationsPlugin.show(
      notification.id.hashCode,
      notification.title,
      notification.body,
      NotificationDetails(
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
        android: AndroidNotificationDetails(
          channel.id,
          channel.name,
          channelDescription: channel.description,
          icon: 'assets/app_logo.png',
          colorized: true,
          importance: Importance.max,
          visibility: NotificationVisibility.public,
          priority: Priority.high,
        ),
      ),
      payload: notification.toPayload,
    );
  }

  @pragma('vm:entry-point')
  static Future<void> notificationTapBackground(
      NotificationResponse notificationResponse) async {
    if (kDebugMode) {
      print(
          'handling notification tap background ${notificationResponse.toString()}');
    }
  }

  static Future<void> subscribeToTopic() async {
    await FirebaseMessaging.instance.subscribeToTopic('anouncements');
  }
}

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (kDebugMode) {
    print('Handling a background message: ${message.messageId}');
  }
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }

    final notificationService = PushNotificationsRepository();

    await notificationService.setupFlutterNotifications();
    await notificationService.handleBackgroundNotification(
      message: message,
    );
  } catch (e) {
    if (kDebugMode) {
      print('Error in firebaseMessagingBackgroundHandler: $e');
    }
    rethrow;
  }
}
