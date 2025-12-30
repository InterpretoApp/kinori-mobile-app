import 'package:get/get.dart';

import 'community_ctrl.dart';

class CommunityBinding extends Bindings{
  @override
  void dependencies() {
   Get.lazyPut(() => CommunityCtrl());
  }
}