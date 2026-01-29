import 'package:flutter_kinori/core/constants/string_constants.dart';
import 'package:flutter_kinori/data/models/community_model.dart';
import 'package:flutter_kinori/domain/repositories/community_repo.dart';
import 'package:flutter_kinori/presentation/utils/custom_toast_and_loader_component.dart';
import 'package:flutter_kinori/presentation/utils/toast_view.dart';
import 'package:get/get.dart';

class CommunityDetailCtrl extends GetxController {
  final CommunityRepo communityRepo;

  CommunityDetailCtrl(this.communityRepo);

  late CommunityModel community;
  RxBool isJoining = false.obs;

  final admins = [
    'https://i.pravatar.cc/150?img=1',
    'https://i.pravatar.cc/150?img=2',
  ];

  final members = [
    MemberModel(
      name: 'Alina Rose',
      location: 'San Francisco, CA',
      image: 'https://i.pravatar.cc/150?img=5',
    ),
    MemberModel(
      name: 'David Chen',
      location: 'Austin, TX',
      image: 'https://i.pravatar.cc/150?img=6',
    ),
    MemberModel(
      name: 'Maria Garcia',
      location: 'Miami, FL',
      image: 'https://i.pravatar.cc/150?img=7',
    ),
  ];

  @override
  void onInit() {
    community = Get.arguments as CommunityModel;
    super.onInit();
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
      isJoining.value = false;
    }
  }
}

class MemberModel {
  final String name;
  final String location;
  final String image;

  MemberModel({
    required this.name,
    required this.location,
    required this.image,
  });
}