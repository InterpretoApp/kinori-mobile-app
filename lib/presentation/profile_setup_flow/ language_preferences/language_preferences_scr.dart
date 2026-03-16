import 'package:flutter/material.dart';
import 'package:flutter_kinori/presentation/profile_setup_flow/%20language_preferences/language_preferences_ctrl.dart';
import 'package:flutter_kinori/presentation/utils/main_scaffold.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/string_constants.dart';
import '../../../core/services/init_service.dart';
import '../../../presentation/utils/button_component.dart';
import '../profile_setup_flow_ctrl.dart';
import '../profile_setup_flow_scr.dart';

class LanguagePreferencesScr extends StatelessWidget {
  LanguagePreferencesScr({super.key});

  final setupCtrl = Get.find<ProfileSetupFlowCtrl>();
  final c = Get.put(LanguagePreferencesCtrl());

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            children: [
              16.h.verticalSpace,

              /// Title
              Text(
                StrConst.languagePreferencesTitle.tr,
                style: context.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),

              10.h.verticalSpace,

              /// Progress Bar
              ProfileProgressBar(),

              15.h.verticalSpace,

              /// Language Grid
              GridView.builder(
                itemCount: c.languages.length,
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 2.6,
                ),
                itemBuilder: (_, index) {
                  return Obx(() {
                    final language = c.languages[index];
                    final isSelected = c.selectedLanguage.value == language;
                    return GestureDetector(
                      onTap: () => c.selectLanguage(language),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected && !Get.isDarkMode
                                ? AppColors.primaryColor
                                : Colors.transparent,
                          ),
                          gradient: isSelected && Get.isDarkMode
                              ? LinearGradient(
                                  colors: [
                                    AppColors.primary2,
                                    AppColors.primary3,
                                  ],
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                )
                              : null,
                          color: !Get.isDarkMode
                              ? Colors.white.withValues(alpha: 0.5)
                              : Get.isDarkMode && !isSelected
                              ? Colors.white.withValues(alpha: 0.1)
                              : null,
                        ),
                        child: Text(
                          language,
                          style: context.textTheme.headlineMedium?.copyWith(
                            fontSize: 16.sp,
                            color: isSelected
                                ? AppColors.secondaryColor
                                : Get.isDarkMode
                                ? AppColors.warmColor
                                : AppColors.secondaryColor.withValues(
                                    alpha: 0.7,
                                  ),
                          ),
                        ),
                      ),
                    );
                  });
                },
              ),

              25.h.verticalSpace,

              /// Bottom Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlineButtonComponent(
                      btnText: StrConst.back.tr,
                      onBtnPressed: setupCtrl.back,
                    ),
                  ),
                  12.w.horizontalSpace,
                  Expanded(
                    child: ButtonComponent(
                      StrConst.finish.tr,
                      onBtnPressed: () async {
                        await c.submitLanguagePreference();

                        if(app.userModel().langPreference.isNotEmpty){
                          setupCtrl.completeSetup();
                        }
                      },
                    ),
                  ),
                ],
              ),

              20.h.verticalSpace,
            ],
          ),
        ),
      ),
    );
  }
}
