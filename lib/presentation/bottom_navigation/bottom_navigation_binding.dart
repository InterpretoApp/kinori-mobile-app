import 'package:flutter_kinori/data/irepository/chat_impl.dart';
import 'package:flutter_kinori/data/irepository/home_impl.dart';
import 'package:flutter_kinori/data/irepository/notification_impl.dart';
import 'package:flutter_kinori/domain/repositories/chat_repo.dart';
import 'package:flutter_kinori/domain/repositories/home_repo.dart';
import 'package:flutter_kinori/domain/repositories/notification_repo.dart';
import 'package:flutter_kinori/presentation/chat/chat_ctrl.dart';
import 'package:flutter_kinori/presentation/community/community_ctrl.dart';
import 'package:flutter_kinori/presentation/groups/groups_ctrl.dart';
import 'package:flutter_kinori/presentation/home/home_ctrl.dart';
import 'package:flutter_kinori/presentation/home/notification/notification_ctrl.dart';
import 'package:flutter_kinori/presentation/profile/profile_ctrl.dart';
import 'package:get/get.dart';

import '../../data/irepository/community_impl.dart';
import '../../domain/repositories/community_repo.dart';
import 'bottom_navigation_ctrl.dart';

class BottomNavigationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => BottomNavigationCtrl(index: Get.arguments ?? 0));

    HomeRepo homeRepository = Get.put(HomeImpl());
    NotificationRepo notificationRepository = Get.put(NotificationImpl());
    Get.put(HomeCtrl(homeRepository), permanent: true);
    Get.put(NotificationCtrl(notificationRepository));

    ChatRepo chatRepository = Get.put(ChatImpl());
    Get.lazyPut(() => ChatCtrl(chatRepository));

    CommunityRepo communityRepository = Get.put(CommunityImpl());
    Get.lazyPut(() => CommunityCtrl(communityRepository));

    Get.lazyPut(() => GroupsCtrl(chatRepository));

    Get.lazyPut(() => ProfileCtrl());
  }
}