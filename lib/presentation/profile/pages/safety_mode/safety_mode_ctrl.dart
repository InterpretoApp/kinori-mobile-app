import 'package:flutter_kinori/domain/repositories/profile_repo.dart';
import 'package:get/get.dart';

import '../../../../core/constants/string_constants.dart';
import '../../../../core/utils/logger.dart';
import '../../../utils/custom_toast_and_loader_component.dart';
import '../../../utils/toast_view.dart';

class SafetyModeCtrl extends GetxController {
  final ProfileRepository profileRepo;

  SafetyModeCtrl(this.profileRepo);

  final RxBool isLoading = true.obs;
  final RxBool hideDistance = false.obs;
  final RxBool hideExactLocation = false.obs;
  final RxBool showApproximateArea = false.obs;

  @override
  void onInit() {
    _fetchSafetyPreferences();
    super.onInit();
  }

  Future<void> _fetchSafetyPreferences() async {
    try {
      isLoading.value = true;

      final response = await profileRepo.getSafetyPreferencesApi();

      if (response.isSuccess && response.data != null) {
        final data = response.data;
        hideDistance.value = data['hide_distance'] == 1;
        hideExactLocation.value = data['hide_exact_location'] == 1;
        showApproximateArea.value = data['show_approximate_area'] == 1;
      }
    } catch (e) {
      logger.e('Error fetching safety preferences: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updatePreference(String key, bool value) async {
    try {
      final data = {key: value ? 1 : 0};

      final response = await profileRepo.updateSafetyPreferencesApi(data: data);

      if (response.isSuccess) {
        CustomToastMessage.showToast(
          response.message,
          ToastType.success,
        );
      } else {
        CustomToastMessage.showToast(
          response.message,
          ToastType.error,
        );
      }
    } catch (e) {
      logger.e('Error updating safety preference: $e');
      /*CustomToastMessage.showToast(
        StrConst.somethingWentWrong.tr,
        ToastType.error,
      );*/
    }
  }

  void onHideDistanceChanged(bool value) {
    hideDistance.value = value;
    updatePreference('hide_distance', value);
  }

  void onHideExactLocationChanged(bool value) {
    hideExactLocation.value = value;
    updatePreference('hide_exact_location', value);
  }

  void onShowApproximateAreaChanged(bool value) {
    showApproximateArea.value = value;
    updatePreference('show_approximate_area', value);
  }
}