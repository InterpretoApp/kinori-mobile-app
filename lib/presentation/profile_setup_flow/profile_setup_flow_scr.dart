import 'package:flutter/material.dart';
import 'package:flutter_kinori/presentation/profile_setup_flow/%20language_preferences/language_preferences_scr.dart';
import 'package:flutter_kinori/presentation/profile_setup_flow/profile_setup_flow_ctrl.dart';
import 'package:flutter_kinori/presentation/profile_setup_flow/select_country/select_country_scr.dart';
import 'package:flutter_kinori/presentation/profile_setup_flow/set_location/set_location_scr.dart';
import 'package:flutter_kinori/presentation/profile_setup_flow/setup_profile/setup_profile_scr.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../core/constants/app_colors.dart';

class ProfileSetupScr extends StatelessWidget {
  ProfileSetupScr({super.key});

  final c = Get.put(ProfileSetupFlowCtrl());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: c.pageController,
        physics: const NeverScrollableScrollPhysics(),
        onPageChanged: c.onPageChanged,
        children: [
          SelectCountryScr(),
          SetLocationScr(),
          SetupProfileScr(),
          LanguagePreferencesScr(),
        ],
      ),
    );
  }
}

class ProfileProgressBar extends StatelessWidget {
   ProfileProgressBar({super.key});

  final setupCtrl = Get.find<ProfileSetupFlowCtrl>();

  @override
  Widget build(BuildContext context) {

    return Obx(() {
      return Row(
        children: List.generate(
          setupCtrl.totalSteps,
              (index) => Expanded(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: 8.h,
              margin: EdgeInsets.symmetric(horizontal: 4.w),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: index <= setupCtrl.currentStep.value
                    ? AppColors.primaryColor
                    : AppColors.whiteColor
              ),
            ),
          ),
        ),
      );
    });
  }
}

