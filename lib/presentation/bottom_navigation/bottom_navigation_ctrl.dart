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

class BottomNavigationCtrl extends GetxController{
  final int index;
  BottomNavigationCtrl({this.index = 0});
  RxInt bottomIndex = 0.obs;

  @override
  void onInit() {
    init();
    super.onInit();
  }

  init() async {
    bottomIndex.value = index;
    app.addFcmTokenApi();
   await app.getUserDetails();
  }

  // Screens for each tab
  final List<Widget> screens = [
    HomeScr(),
    ChatScr(),
    CommunityScr(),
    GroupsScr(),
    ProfileScr(),
  ];

  final List <String> titles = [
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

  void changeBottomIndex(int index) {
    bottomIndex.value = index;

    if(bottomIndex.value==0){
      Get.find<HomeCtrl>().resetToListView();
    }

    if(bottomIndex.value==1){
      Get.find<ChatCtrl>().fetchChatLists();
    }

    if(bottomIndex.value==2){
      Get.find<CommunityCtrl>().fetchRecommendedCommunities();
    }

    if(bottomIndex.value==3){
      Get.find<GroupsCtrl>().fetchChatLists();
    }
  }
}