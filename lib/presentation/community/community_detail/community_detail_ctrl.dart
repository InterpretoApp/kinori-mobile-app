import 'package:flutter_kinori/core/constants/string_constants.dart';
import 'package:flutter_kinori/data/models/community_model.dart';
import 'package:flutter_kinori/data/models/community_member_model.dart';
import 'package:flutter_kinori/domain/repositories/community_repo.dart';
import 'package:flutter_kinori/presentation/utils/custom_toast_and_loader_component.dart';
import 'package:flutter_kinori/presentation/utils/toast_view.dart';
import 'package:get/get.dart';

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
    community = Get.arguments as CommunityModel;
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
      } else {
        CustomToastMessage.showToast(
          response.message,
          ToastType.error,
        );
      }
    } catch (e) {
      CustomToastMessage.showToast(
        StrConst.somethingWentWrong.tr,
        ToastType.error,
      );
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
        isAlreadyMember.value = true;
        // Refresh members list to include the new member
        await fetchCommunityMembers();
      } else {
        CustomToastMessage.showToast(
          response.message,
          ToastType.error,
        );
      }
    } catch (e) {
      CustomToastMessage.showToast(
        StrConst.somethingWentWrong.tr,
        ToastType.error,
      );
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
        Get.back();
      } else {
        CustomToastMessage.showToast(
          response.message,
          ToastType.error,
        );
      }
    } catch (e) {
      CustomToastMessage.showToast(
        StrConst.somethingWentWrong.tr,
        ToastType.error,
      );
    } finally {
      isLeaving.value = false;
    }
  }
}