import 'package:flutter_kinori/core/constants/string_constants.dart';
import 'package:flutter_kinori/data/models/community_model.dart';
import 'package:flutter_kinori/domain/repositories/community_repo.dart';
import 'package:flutter_kinori/presentation/utils/custom_toast_and_loader_component.dart';
import 'package:flutter_kinori/presentation/utils/toast_view.dart';
import 'package:get/get.dart';

class CommunityCtrl extends GetxController {
  final CommunityRepo communityRepo;

  CommunityCtrl(this.communityRepo);

  RxList<CommunityModel> communities = <CommunityModel>[].obs;
  RxBool isLoading = false.obs;
  RxInt currentSkip = 0.obs;
  RxBool hasMoreCommunities = true.obs;
  RxInt joiningCommunityId = 0.obs;
  final int pageLimit = 20;

  @override
  void onInit() {
    fetchRecommendedCommunities();
    super.onInit();
  }

  Future<void> fetchRecommendedCommunities({bool isPagination = false}) async {
    if (isLoading.value || (!hasMoreCommunities.value && isPagination)) return;

    try {
      isLoading.value = true;

      final queryParams = {
        'skip': isPagination ? currentSkip.value : 0,
        'limit': pageLimit,
      };

      final response = await communityRepo.getRecommendedCommunities(
        queryParams: queryParams,
      );

      if (response.isSuccess && response.data != null) {
        final List communitiesData = response.data as List;

        final List<CommunityModel> newCommunities = communitiesData
            .map((json) => CommunityModel.fromJson(json))
            .toList();

        if (isPagination) {
          if (newCommunities.isEmpty) {
            hasMoreCommunities.value = false;
          } else {
            communities.addAll(newCommunities);
            currentSkip.value += newCommunities.length;

            if (newCommunities.length < pageLimit) {
              hasMoreCommunities.value = false;
            }
          }
        } else {
          communities.value = newCommunities;
          currentSkip.value = newCommunities.length;

          if (newCommunities.isEmpty) {
            hasMoreCommunities.value = false;
          } else if (newCommunities.length < pageLimit) {
            hasMoreCommunities.value = false;
          }
        }
      } else {
        CustomToastMessage.showToast(response.message, ToastType.error);
      }
    } catch (e) {
      /*CustomToastMessage.showToast(
        StrConst.somethingWentWrong.tr,
        ToastType.error,
      );*/
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> joinCommunity(int communityId) async {
    if (joiningCommunityId.value == communityId) return;

    try {
      joiningCommunityId.value = communityId;

      final response = await communityRepo.joinCommunity(
        communityId: communityId,
      );

      if (response.isSuccess) {
        CustomToastMessage.showToast(
          response.message,
          ToastType.success,
        );
        await refreshCommunities();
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
      joiningCommunityId.value = 0;
    }
  }

  Future<void> refreshCommunities() async {
    currentSkip.value = 0;
    hasMoreCommunities.value = true;
    communities.clear();
    await fetchRecommendedCommunities();
  }

  void loadMore() {
    if (!isLoading.value && hasMoreCommunities.value) {
      fetchRecommendedCommunities(isPagination: true);
    }
  }
}