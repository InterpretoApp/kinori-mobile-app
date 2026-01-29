import 'package:flutter_kinori/domain/repositories/community_repo.dart';
import 'package:flutter_kinori/presentation/community/community_ctrl.dart';
import 'package:flutter_kinori/presentation/community/community_detail/community_detail_ctrl.dart';
import 'package:get/get.dart';

import '../../data/irepository/community_impl.dart';

class CommunityBinding extends Bindings {
  @override
  void dependencies() {
    CommunityRepo communityRepository = Get.put(CommunityImpl());
    Get.lazyPut(() => CommunityCtrl(communityRepository));
    Get.lazyPut(() => CommunityDetailCtrl(communityRepository));
  }
}