import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_kinori/core/constants/app_assets.dart';
import 'package:flutter_kinori/core/constants/app_colors.dart';
import 'package:flutter_kinori/domain/entities/onboarding_entity.dart';
import 'package:flutter_kinori/core/routes/app_routes.dart';

import '../../core/services/prefs_service.dart';

class OnBoardingCtrl extends GetxController {
  final PageController pageController = PageController();
  RxInt currentIndex = 0.obs;

  late final List<OnBoardingEntity> pages;

  @override
  void onInit() {
    super.onInit();

    pages = [
      OnBoardingEntity(
        image: AppAssets.onboarding1Img,
        titleSpans: [
          _white("Find Your People, "),
          _primary("Anywhere"),
        ],
        description:
        "Connect with people who share your roots—no matter where you are in the world.",
      ),
      OnBoardingEntity(
        image: AppAssets.onboarding2Img,
        titleSpans: [
          _white("Your "),
          _primary("Origin"),
          _white(" Matters"),
        ],
        description:
        "Add your hometown and background to discover meaningful connections nearby.",
      ),
      OnBoardingEntity(
        image: AppAssets.onboarding3Img,
        titleSpans: [
          _white("Build Your "),
          _primary("Kin"),
          _white(" Circle"),
        ],
        description:
        "Chat, meet, and join communities with people who truly feel like home.",
      ),
    ];
  }

  TextSpan _white(String text) => TextSpan(
    text: text,
    style: const TextStyle(color: Colors.white),
  );

  TextSpan _primary(String text) => TextSpan(
    text: text,
    style: const TextStyle(color: AppColors.primaryColor),
  );

  void onPageChanged(int index) => currentIndex.value = index;

  void onNext() async {
    if (currentIndex.value < pages.length - 1) {
      pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    } else {
      await prefs.isFirstStart(false);
      Get.offAllNamed(AppRoutes.loginScr);
    }
  }

  void onSkip() async{
    await prefs.isFirstStart(false);
    Get.offAllNamed(AppRoutes.loginScr);
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
