import 'package:flutter_kinori/domain/repositories/community_repo.dart';
import 'package:get/get.dart';

import 'create_group_ctrl.dart';

class CreateGroupBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => CreateGroupCtrl(Get.find<CommunityRepo>()));
  }
}