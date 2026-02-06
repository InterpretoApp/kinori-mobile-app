import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/string_constants.dart';
import 'package:flutter_kinori/data/models/community_model.dart';
import 'package:flutter_kinori/data/models/community_member_model.dart';
import 'package:flutter_kinori/domain/repositories/community_repo.dart';
import 'package:flutter_kinori/presentation/utils/custom_toast_and_loader_component.dart';
import 'package:flutter_kinori/presentation/utils/toast_view.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/services/init_service.dart';
import '../../../core/services/socket_service.dart';
import '../../../core/utils/logger.dart';

class CommunityDetailCtrl extends GetxController {
  final CommunityRepo communityRepo;

  CommunityDetailCtrl(this.communityRepo);

  late CommunityModel community;
  RxBool isJoining = false.obs;
  RxBool isLeaving = false.obs;
  RxBool isLoadingMembers = false.obs;
  RxBool isAlreadyMember = false.obs;

  RxList<CommunityMemberModel> owners = <CommunityMemberModel>[].obs;
  RxList<CommunityMemberModel> admins = <CommunityMemberModel>[].obs;
  RxList<CommunityMemberModel> members = <CommunityMemberModel>[].obs;

  @override
  void onInit() {
    if (Get.arguments is Map) {
      community = (Get.arguments as Map)['community'] as CommunityModel;
    } else {
      community = Get.arguments as CommunityModel;
    }
    isAlreadyMember.value = community.isAlreadyMember;
    fetchCommunityMembers();
    super.onInit();
  }

  Future<void> fetchCommunityMembers() async {
    try {
      isLoadingMembers.value = true;

      final response = await communityRepo.getCommunityMembers(
        communityId: community.communityId,
      );

      if (response.isSuccess && response.data != null) {
        final List membersData = response.data as List;

        final List<CommunityMemberModel> allMembers = membersData
            .map((json) => CommunityMemberModel.fromJson(json))
            .toList();

        owners.value = allMembers.where((m) => m.isOwner).toList();
        admins.value = allMembers.where((m) => m.isAdmin).toList();
        members.value = allMembers.where((m) => m.isMember).toList();

        final currentUserId = app.userModel.value.id;
        isAlreadyMember.value = allMembers.any((m) => m.id == currentUserId);
      } else {
        CustomToastMessage.showToast(
          response.message,
          ToastType.error,
        );
      }
    } catch (e) {
      /*CustomToastMessage.showToast(
      StrConst.somethingWentWrong.tr,
      ToastType.error,
    );*/
    } finally {
      isLoadingMembers.value = false;
    }
  }

  Future<void> joinCommunity() async {
    if (isJoining.value) return;

    try {
      isJoining.value = true;

      final response = await communityRepo.joinCommunity(
        communityId: community.communityId,
      );

      if (response.isSuccess) {
        CustomToastMessage.showToast(
          response.message,
          ToastType.success,
        );

        final fromGroupChat = Get.arguments is Map &&
            (Get.arguments as Map)['fromGroupChat'] == true;

        if (fromGroupChat) {
          Get.back();
          Get.back();
        } else {
          isAlreadyMember.value = true;
          await fetchCommunityMembers();
        }
      } else {
        CustomToastMessage.showToast(
          response.message,
          ToastType.error,
        );
      }
    } catch (e) {
      /*CustomToastMessage.showToast(
      StrConst.somethingWentWrong.tr,
      ToastType.error,
    );*/
    } finally {
      isJoining.value = false;
    }
  }

  Future<void> leaveCommunity() async {
    if (isLeaving.value) return;

    try {
      isLeaving.value = true;

      final response = await communityRepo.leaveCommunity(
        communityId: community.communityId,
      );

      if (response.isSuccess) {
        CustomToastMessage.showToast(
          response.message,
          ToastType.success,
        );
        final fromGroupChat = Get.arguments is Map &&
            (Get.arguments as Map)['fromGroupChat'] == true;

        if (fromGroupChat) {
          // If coming from group chat, also leave the socket room
          final roomId = (Get.arguments as Map)['roomId'];
          if (roomId != null) {
            logger.f('🔴 [LEAVE_ROOM] Leaving room from community detail: $roomId');
            connectSocket.leaveRoom(roomId);
          }

          Get.back(); // Close community detail screen
          Get.back(); // Close group chat room screen
        } else {
          Get.back();
        }
      } else {
        CustomToastMessage.showToast(
          response.message,
          ToastType.error,
        );
      }
    } catch (e) {
      /*CustomToastMessage.showToast(
        StrConst.somethingWentWrong.tr,
        ToastType.error,
      );*/
    } finally {
      isLeaving.value = false;
    }
  }


}


