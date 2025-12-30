import 'package:get/get.dart';
import 'package:flutter/material.dart';

import '../../core/services/prefs_service.dart';

class ProfileCtrl extends GetxController {
  RxBool isDarkMode = Get.isDarkMode.obs;

  @override
  void onInit() {
    super.onInit();

    // ✅ Sync switch with saved theme
    isDarkMode.value = prefs.getThemeMode();
  }

  void toggleDarkMode(bool value) {
    isDarkMode.value = value;

    prefs.setThemeMode(value);

    Get.changeThemeMode(
      value ? ThemeMode.dark : ThemeMode.light,
    );


  }
}
