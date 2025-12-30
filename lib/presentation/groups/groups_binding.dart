import 'package:get/get.dart';

import 'groups_ctrl.dart';

class GroupsBinding extends Bindings{
  @override
  void dependencies() {
   Get.lazyPut(() => GroupsCtrl());
  }
}