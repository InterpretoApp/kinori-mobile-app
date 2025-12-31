import 'dart:convert';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import '../../data/models/notification_model.dart';
import '../utils/logger.dart';
import 'package:permission_handler/permission_handler.dart';

import 'init_service.dart';

final FirebaseMessaging fMessaging = FirebaseMessaging.instance;

final _notification = FlutterLocalNotificationsPlugin();

const _details = NotificationDetails(
  android: AndroidNotificationDetails(
    'Cueillettee',
    'Cueillettee',
    channelDescription: 'Cueillettee',
    importance: Importance.max,
    priority: Priority.max,
    channelShowBadge: true,
    fullScreenIntent: true,
    visibility: NotificationVisibility.private,
    // autoCancel: true,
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
    logger.w('permission asked');
    PermissionStatus? notificationPermissionStatus = await Permission
        .notification
        .request();
    logger.w('permission status: $notificationPermissionStatus');
    if (notificationPermissionStatus != PermissionStatus.granted) {
      await fMessaging.requestPermission();
    } else if (notificationPermissionStatus == PermissionStatus.granted) {
      logger.w('Notification permission granted');
    }
    logger.w('permission saved');
    await instance.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
    logger.w('INIT NOTIFICATION');
    await _notification.initialize(
      _setting,
      onDidReceiveNotificationResponse:
          (NotificationResponse? notificationResponse) {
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

    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      onMessage(message);
    });

    FirebaseMessaging.instance.getInitialMessage().then((message) {
      if (message == null) return;
      logger.w(message.data);
      onMessage(message);
    });
  } catch (e) {
    logger.e('$e');
  }
}

Future<void> onBackgroundMessage(RemoteMessage message) async {
  await Firebase.initializeApp();
  logger.w(message.toMap());
}

Future<void> onForegroundMessage(RemoteMessage message) async {
  final RemoteNotification? notification = message.notification;
  logger.w('onForegroundMessage: ${message.toMap()}');
  //final noti = NotificationModel.fromJson(message.data);
  //app.addBadge(noti.orderCount);
  if (Platform.isIOS) {
    if (app.isIosNtfVrnCnt) {
      _notification.show(
        notification.hashCode,
        notification!.title,
        notification.body,
        _details,
        payload: json.encode(message.data),
      );
    }
  } else {
    _notification.show(
      notification.hashCode,
      notification!.title,
      notification.body,
      _details,
      payload: json.encode(message.data),
    );
  }
}

Future<void> onMessage(RemoteMessage? message) async {
  try {
    logger.i('on message');

    Map<String, dynamic> payload = message!.data;
    logger.w('Payload: $payload');
    //Received Message
    if (payload.isNotEmpty) {
      final noti = NotificationModel.fromJson(payload);
    /*  if (noti.type == 2||noti.type==3) {
        Get.toNamed(
          '/bottomNavBarSeller/orderPrepareScr/orderDetailSellerScr',
          arguments: noti.typeId,
        )?.whenComplete(() {
          Get.offAllNamed('/bottomNavBarSeller');
        });
      } else if (noti.type == 4) {
        Get.toNamed(
          '/bottomNavBarBuyer/collectionPointDetailScr',
          arguments: CollectionPointModel(id: noti.typeId),
        )?.whenComplete(() {
          Get.offAllNamed('/bottomNavBarBuyer');
        });
      }*/
    }
  } catch (e) {
    logger.e("onMessage : $e");
  }
}
