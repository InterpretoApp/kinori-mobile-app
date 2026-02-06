import 'package:flutter_kinori/data/irepository/home_impl.dart';
import 'package:flutter_kinori/data/irepository/notification_impl.dart';
import 'package:flutter_kinori/domain/repositories/home_repo.dart';
import 'package:flutter_kinori/domain/repositories/notification_repo.dart';
import 'package:flutter_kinori/presentation/home/notification/notification_ctrl.dart';
import 'package:get/get.dart';

import 'home_ctrl.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    HomeRepo homeRepository = Get.put(HomeImpl());
    NotificationRepo notificationRepository = Get.put(NotificationImpl());

    Get.lazyPut(() => HomeCtrl(homeRepository));
    Get.put(NotificationCtrl(notificationRepository));
  }
}