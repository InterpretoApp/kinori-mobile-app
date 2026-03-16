import 'package:get/get.dart';
import 'package:flutter/material.dart';

import '../../core/services/init_service.dart';
import '../../core/services/prefs_service.dart';

class ProfileCtrl extends GetxController {
  RxBool isDarkMode = Get.isDarkMode.obs;

  @override
  Future<void> onInit() async {
    super.onInit();

    // ✅ Sync switch with saved theme
    isDarkMode.value = prefs.getThemeMode();
    await app.loadUserInterests();
  }

  void toggleDarkMode(bool value) {
    isDarkMode.value = value;

    prefs.setThemeMode(value);

    Get.changeThemeMode(
      value ? ThemeMode.dark : ThemeMode.light,
    );


  }
}
