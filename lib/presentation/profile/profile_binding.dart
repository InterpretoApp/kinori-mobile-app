import 'package:get/get.dart';

import 'profile_ctrl.dart';

class ProfileBinding extends Bindings{
  @override
  void dependencies() {
   Get.lazyPut(() => ProfileCtrl());
  }
}