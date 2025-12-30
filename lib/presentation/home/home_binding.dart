import 'package:get/get.dart';

import 'home_ctrl.dart';

class HomeBinding extends Bindings{
  @override
  void dependencies() {
   Get.lazyPut(() => HomeCtrl());
  }
}