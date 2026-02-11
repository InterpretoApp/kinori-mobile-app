import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/app_assets.dart';
import 'package:flutter_kinori/core/constants/string_constants.dart';
import 'package:flutter_kinori/presentation/chat/chat_ctrl.dart';
import 'package:flutter_kinori/presentation/chat/chat_scr.dart';
import 'package:flutter_kinori/presentation/community/community_ctrl.dart';
import 'package:flutter_kinori/presentation/community/community_scr.dart';
import 'package:flutter_kinori/presentation/groups/groups_ctrl.dart';
import 'package:flutter_kinori/presentation/groups/groups_scr.dart';
import 'package:flutter_kinori/presentation/home/home_scr.dart';
import 'package:flutter_kinori/presentation/profile/profile_scr.dart';
import 'package:get/get.dart';

import '../../core/services/init_service.dart';
import '../home/home_ctrl.dart';

class BottomNavigationCtrl extends GetxController {
  final int index;
  BottomNavigationCtrl({this.index = 0});
  RxInt bottomIndex = 0.obs;

  final RxInt chatUnreadCount = 0.obs;
  final RxInt groupsUnreadCount = 0.obs;

  @override
  void onInit() {
    init();
    _setupUnreadCountListeners();
    super.onInit();
  }

  init() async {
    bottomIndex.value = index;
    app.addFcmTokenApi();
    await app.getUserDetails();
  }

  void _setupUnreadCountListeners() {
    ever(Get.find<ChatCtrl>().chatList, (_) {
      _updateChatUnreadCount();
    });

    ever(Get.find<GroupsCtrl>().chatList, (_) {
      _updateGroupsUnreadCount();
    });
  }

  void _updateChatUnreadCount() {
    try {
      final chatCtrl = Get.find<ChatCtrl>();
      int total = 0;
      for (var chat in chatCtrl.chatList) {
        total += chat.unreadCount;
      }
      chatUnreadCount.value = total;
    } catch (e) {
      chatUnreadCount.value = 0;
    }
  }

  void _updateGroupsUnreadCount() {
    try {
      final groupsCtrl = Get.find<GroupsCtrl>();
      int total = 0;
      for (var group in groupsCtrl.chatList) {
        total += group.unreadCount;
      }
      groupsUnreadCount.value = total;
    } catch (e) {
      groupsUnreadCount.value = 0;
    }
  }

  final List<Widget> screens = [
    HomeScr(),
    ChatScr(),
    CommunityScr(),
    GroupsScr(),
    ProfileScr(),
  ];

  List<String> get titles => [
    StrConst.tabHome.tr,
    StrConst.tabChat.tr,
    StrConst.tabCommunity.tr,
    StrConst.tabGroups.tr,
    StrConst.tabProfile.tr,
  ];

  final List<String> icons = [
    AppAssets.homeTabIcon,
    AppAssets.chatTabIcon,
    AppAssets.communityTabIcon,
    AppAssets.groupsTabIcon,
    AppAssets.profileTabIcon,
  ];

  int getUnreadCount(int index) {
    if (index == 1) return chatUnreadCount.value;
    if (index == 3) return groupsUnreadCount.value;
    return 0;
  }

  void changeBottomIndex(int index) {
    bottomIndex.value = index;

    if (bottomIndex.value == 0) {
      if (Get.isRegistered<HomeCtrl>()) {
        final homeCtrl = Get.find<HomeCtrl>();
        homeCtrl.resetToListView();
        homeCtrl.refreshData();
      }
    }

    if (bottomIndex.value == 1) {
      Get.find<ChatCtrl>().fetchChatLists();
    }

    if (bottomIndex.value == 2) {
      Get.find<CommunityCtrl>().fetchRecommendedCommunities();
    }

    if (bottomIndex.value == 3) {
      Get.find<GroupsCtrl>().fetchChatLists();
    }
  }
}