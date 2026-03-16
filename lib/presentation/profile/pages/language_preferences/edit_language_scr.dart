import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/string_constants.dart';
import '../../../../core/services/init_service.dart';
import '../../../utils/button_component.dart';
import '../../../utils/common_appbar.dart';
import '../../../utils/main_scaffold.dart';
import 'edit_language_ctrl.dart';

class EditLanguageScr extends StatelessWidget {
   EditLanguageScr({super.key});

  final c = Get.find<EditLanguageCtrl>();

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      appBar: CommonScreenAppBar(title: StrConst.profileEditLanguage.tr),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            children: [
              15.h.verticalSpace,

              /// Language Grid
              GridView.builder(
                itemCount: c.languages.length,
                physics: NeverScrollableScrollPhysics(),
                shrinkWrap: true,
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
              ButtonComponent(
                StrConst.saveChanges.tr,
                onBtnPressed: () async {
                  await c.submitLanguagePreference();
                },
              ),

              20.h.verticalSpace,
            ],
          ),
        ),
      ),
    );
  }
}
