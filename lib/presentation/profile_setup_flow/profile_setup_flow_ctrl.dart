import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_kinori/core/routes/app_routes.dart';

import '../../core/services/prefs_service.dart';

class ProfileSetupFlowCtrl extends GetxController {
  final PageController pageController = PageController();

  RxInt currentStep = 0.obs;
  final int totalSteps = 4;

  void next() {
    if (currentStep.value < totalSteps - 1) {
      currentStep.value++;
      pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      completeSetup();
    }
  }

  void back() {
    if (currentStep.value > 0) {
      currentStep.value--;
      pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void onPageChanged(int index) {
    currentStep.value = index;
  }

  /// 🔥 Called after last step
  void completeSetup() {
    prefs.setValue<bool>(
      key: PrefKeys.profileSetupCompleted,
      value: true,
    );

    Get.offAllNamed(AppRoutes.bottomNavigationScr);
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
