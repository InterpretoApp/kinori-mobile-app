import 'dart:convert';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../data/models/notification_model.dart';
import '../../presentation/home/notification/notification_ctrl.dart';
import '../utils/logger.dart';
import 'init_service.dart';

final FirebaseMessaging fMessaging = FirebaseMessaging.instance;

final _notification = FlutterLocalNotificationsPlugin();

const _details = NotificationDetails(
  android: AndroidNotificationDetails(
    'Kinori',
    'Kinori',
    channelDescription: 'Kinori',
    importance: Importance.max,
    priority: Priority.max,
    channelShowBadge: true,
    fullScreenIntent: true,
    visibility: NotificationVisibility.private,
    timeoutAfter: 30000,
    playSound: true,
    enableVibration: true,
    ongoing: true,
  ),
  iOS: DarwinNotificationDetails(
    presentAlert: true,
    presentSound: true,
    presentBadge: true,
  ),
);

const _setting = InitializationSettings(
  android: AndroidInitializationSettings('@mipmap/ic_launcher'),
  iOS: DarwinInitializationSettings(
    requestAlertPermission: false,
    requestBadgePermission: false,
    requestSoundPermission: false,
    defaultPresentSound: true,
  ),
);

Future<void> initNotification() async {
  try {
    final FirebaseMessaging instance = FirebaseMessaging.instance;

    logger.w('Requesting notification permission');
    PermissionStatus notificationPermissionStatus = await Permission.notification.request();
    logger.w('Permission status: $notificationPermissionStatus');

    if (notificationPermissionStatus != PermissionStatus.granted) {
      await fMessaging.requestPermission();
    } else {
      logger.w('Notification permission granted');
    }

    await instance.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );

    logger.w('Initializing local notifications');
    await _notification.initialize(
      _setting,
      onDidReceiveNotificationResponse: (NotificationResponse? notificationResponse) {
        if (notificationResponse == null) return;
        logger.w(notificationResponse);
        onMessage(
          RemoteMessage.fromMap({
            "data": json.decode(notificationResponse.payload ?? ''),
          }),
        );
      },
    );

    FirebaseMessaging.onMessage.listen(onForegroundMessage);
    FirebaseMessaging.onMessageOpenedApp.listen(onMessage);

    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      logger.w('Initial message: ${initialMessage.data}');
      onMessage(initialMessage);
    }

    FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
      logger.i('FCM Token refreshed: $newToken');
      if (app.userModel().id != 0) {
        await app.registerTokenWithBackend(newToken);
      }
    });

    logger.i('Notification service initialized successfully');
  } catch (e, stackTrace) {
    logger.e('Notification initialization failed: $e', stackTrace);
  }
}

Future<void> onBackgroundMessage(RemoteMessage message) async {
  await Firebase.initializeApp();
  logger.w('Background message: ${message.toMap()}');
}

Future<void> onForegroundMessage(RemoteMessage message) async {
  final RemoteNotification? notification = message.notification;
  logger.w('Foreground message: ${message.toMap()}');

  if (notification == null) return;

  final messageRoomId = int.tryParse(message.data['room_id']?.toString() ?? '');
  if (messageRoomId != null && messageRoomId == app.currentActiveRoomId) {
    logger.i('Suppressing notification - user is viewing this chat room');
    return;
  }

  try {
    final notificationCtrl = Get.find<NotificationCtrl>();
    notificationCtrl.incrementUnreadCount();
  } catch (e) {
    logger.w('NotificationCtrl not found, skipping count update: $e');
  }

  if (Platform.isIOS) {
    if (app.isIosNtfVrnCnt) {
      await _notification.show(
        notification.hashCode,
        notification.title,
        notification.body,
        _details,
        payload: json.encode(message.data),
      );
    }
  } else {
    await _notification.show(
      notification.hashCode,
      notification.title,
      notification.body,
      _details,
      payload: json.encode(message.data),
    );
  }
}

Future<void> onMessage(RemoteMessage? message) async {
  try {
    if (message == null) return;

    logger.i('Processing notification message');

    final Map<String, dynamic> payload = message.data;
    logger.w('Payload: $payload');

    if (payload.isNotEmpty) {
      final noti = NotificationModel.fromJson(payload);

      try {
        final notificationCtrl = Get.find<NotificationCtrl>();
        notificationCtrl.incrementUnreadCount();
      } catch (e) {
        logger.w('NotificationCtrl not found, skipping count update: $e');
      }
    }
  } catch (e, stackTrace) {
    logger.e('onMessage error: $e', stackTrace);
  }
}