import 'package:flutter_kinori/presentation/profile/pages/notification_settings/notification_setting_ctrl.dart';
import 'package:get/get.dart';

class NotificationSettingsBinding extends Bindings{
  @override
  void dependencies() {
    Get.lazyPut(() => NotificationSettingCtrl());
  }
}