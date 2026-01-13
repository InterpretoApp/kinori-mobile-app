import 'package:flutter_kinori/presentation/home/notification/notification_ctrl.dart';
import 'package:get/get.dart';

import 'home_ctrl.dart';

class HomeBinding extends Bindings{
  @override
  void dependencies() {
   Get.lazyPut(() => HomeCtrl());
   Get.lazyPut(() => NotificationCtrl());
  }
}