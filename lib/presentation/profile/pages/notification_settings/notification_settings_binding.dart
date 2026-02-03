import 'package:flutter_kinori/data/irepository/profile_impl.dart';
import 'package:flutter_kinori/domain/repositories/profile_repo.dart';
import 'package:flutter_kinori/presentation/profile/pages/notification_settings/notification_setting_ctrl.dart';
import 'package:get/get.dart';

class NotificationSettingsBinding extends Bindings {
  @override
  void dependencies() {
    ProfileRepository profileRepository = Get.put(ProfileImpl());
    Get.lazyPut(() => NotificationSettingCtrl(profileRepository));
  }
}