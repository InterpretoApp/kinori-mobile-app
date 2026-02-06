import 'package:flutter_kinori/domain/repositories/profile_repo.dart';
import 'package:get/get.dart';

import '../../../../core/constants/string_constants.dart';
import '../../../../core/utils/logger.dart';
import '../../../utils/custom_toast_and_loader_component.dart';
import '../../../utils/toast_view.dart';

class NotificationSettingCtrl extends GetxController {
  final ProfileRepository profileRepo;

  NotificationSettingCtrl(this.profileRepo);

  final RxBool isLoading = true.obs;
  final RxBool groupUpdates = false.obs;
  final RxBool messagesChatAlerts = false.obs;
  final RxBool appAnnouncements = false.obs;

  final RxList<int> selectedPreferences = <int>[].obs;

  @override
  void onInit() {
    _fetchNotificationPreferences();
    super.onInit();
  }

  Future<void> _fetchNotificationPreferences() async {
    try {
      isLoading.value = true;

      final response = await profileRepo.getNotificationPreferencesApi();

      if (response.isSuccess && response.data != null) {
        final preferencesData = response.data;

        if (preferencesData is List) {
          selectedPreferences.clear();

          for (var pref in preferencesData) {
            if (pref is Map<String, dynamic>) {
              final id = pref['id'];
              final subscribed = pref['subscribed'];

              if (subscribed == 1 && id != null) {
                selectedPreferences.add(id is int ? id : int.parse(id.toString()));
              }
            }
          }

          groupUpdates.value = selectedPreferences.contains(1);
          messagesChatAlerts.value = selectedPreferences.contains(2);
          appAnnouncements.value = selectedPreferences.contains(4);
        }
      }
    } catch (e) {
      logger.e('Error fetching notification preferences: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _updatePreferences() async {
    try {
      final preferencesString = selectedPreferences.join(',');
      final data = {'preferences': preferencesString};

      final response = await profileRepo.updateNotificationPreferencesApi(data: data);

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
      logger.e('Error updating notification preferences: $e');
      /*CustomToastMessage.showToast(
        StrConst.somethingWentWrong.tr,
        ToastType.error,
      );*/
    }
  }

  void onGroupUpdatesChanged(bool value) {
    groupUpdates.value = value;
    if (value) {
      if (!selectedPreferences.contains(1)) {
        selectedPreferences.add(1);
      }
    } else {
      selectedPreferences.remove(1);
    }
    _updatePreferences();
  }

  void onMessagesChatAlertsChanged(bool value) {
    messagesChatAlerts.value = value;
    if (value) {
      if (!selectedPreferences.contains(2)) {
        selectedPreferences.add(2);
      }
    } else {
      selectedPreferences.remove(2);
    }
    _updatePreferences();
  }

  void onAppAnnouncementsChanged(bool value) {
    appAnnouncements.value = value;
    if (value) {
      if (!selectedPreferences.contains(4)) {
        selectedPreferences.add(4);
      }
    } else {
      selectedPreferences.remove(4);
    }
    _updatePreferences();
  }
}