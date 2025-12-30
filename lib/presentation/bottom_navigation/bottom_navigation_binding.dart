import 'package:get/get.dart';

import 'bottom_navigation_ctrl.dart';

class BottomNavigationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => BottomNavigationCtrl(index: Get.arguments?? 0));
  }
}