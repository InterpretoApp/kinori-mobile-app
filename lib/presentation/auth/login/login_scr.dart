import 'package:animate_do/animate_do.dart';
import 'package:core_validation/core_validation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/routes/app_routes.dart';
import 'package:flutter_kinori/presentation/utils/text_field_component.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:flutter_kinori/presentation/auth/login/login_ctrl.dart';
import 'package:flutter_kinori/presentation/utils/main_scaffold.dart';
import 'package:flutter_kinori/presentation/utils/button_component.dart';
import 'package:flutter_kinori/presentation/utils/svg_icon_component.dart';

import 'package:flutter_kinori/core/constants/app_assets.dart';
import 'package:flutter_kinori/core/constants/app_colors.dart';
import 'package:flutter_kinori/core/constants/string_constants.dart';

import '../../../core/services/init_service.dart';

class LoginScr extends StatelessWidget {
  LoginScr({super.key});

  final LoginCtrl c = Get.find<LoginCtrl>();

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: Column(
          children: [
            Expanded(
              child: Form(
                key: c.formKey,
                child: GestureDetector(
                  onTap: () {
                    FocusScope.of(context).unfocus();
                  },
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        60.h.verticalSpace,

                        /// App Logo
                        Image.asset(
                          Get.isDarkMode
                              ? AppAssets.appNameLogoDarkImg
                              : AppAssets.appNameLogoImg,
                          height: 60.h,
                        ),

                        20.h.verticalSpace,

                        /// Title
                        Text(
                          StrConst.loginTitle.tr,
                          textAlign: TextAlign.center,
                          style: context.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        5.h.verticalSpace,

                        /// Subtitle
                        Text(
                          StrConst.loginSubtitle.tr,
                          textAlign: TextAlign.center,
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: AppColors.subtitleColor,
                          ),
                        ),

                        25.h.verticalSpace,

                        /// Email
                        FadeInRight(
                          child: TextFieldComponent(
                            c.emailCtrl,
                            labelText: StrConst.emailLabel.tr,
                            hintText: StrConst.emailHint.tr,
                            keyboardType: TextInputType.emailAddress,
                            currentFocus: c.emailFocus,
                            nextFocus: c.passwordFocus,
                            validator: (value) {
                              return Validator.email(value);
                            },
                            prefixWidget: SvgIconComponent(
                              icon: AppAssets.emailIcon,
                              height: 18,
                              width: 18,
                              color: AppColors.svgIconColor,
                            ).paddingOnly(left: 17.w, right: 8.w),
                          ),
                        ),

                        15.h.verticalSpace,

                        /// Password
                        FadeInLeft(
                          child: TextFieldComponent(
                            c.passwordCtrl,
                            labelText: StrConst.passwordLabel.tr,
                            hintText: StrConst.passwordHint.tr,
                            isPassword: true,
                            currentFocus: c.passwordFocus,
                            validator: (value) {
                              return Validator.password(value);
                            },
                            prefixWidget: SvgIconComponent(
                              icon: AppAssets.lockIcon,
                              height: 18,
                              width: 18,
                              color: AppColors.svgIconColor,
                            ).paddingOnly(left: 17.w, right: 8.w),
                          ),
                        ),

                        10.h.verticalSpace,

                        /// Forgot Password
                        Align(
                          alignment: Alignment.centerRight,
                          child: GestureDetector(
                            onTap: () {
                              Get.toNamed(AppRoutes.forgotPasswordScr);
                            },
                            child: Text(
                              StrConst.forgotPassword.tr,
                              style: context.textTheme.bodySmall?.copyWith(
                                color: Get.isDarkMode
                                    ? AppColors.whiteColor.withValues(alpha: 0.7)
                                    : AppColors.secondaryColor.withValues(
                                        alpha: 0.8,
                                      ),
                              ),
                            ),
                          ),
                        ),

                        25.h.verticalSpace,

                        /// Sign In Button
                        ButtonComponent(
                          StrConst.signIn.tr,
                          onBtnPressed: (){
                            if (c.formKey.currentState!.validate()) {
                              c.loginWithEmailPassword();
                            }
                          },
                        ),

                        25.h.verticalSpace,

                        /// Divider
                        Row(
                          children: [
                            Expanded(
                              child: Divider(
                                color: AppColors.dividerColor,
                                thickness: 0.5,
                              ),
                            ),
                            Text(
                              StrConst.orSignInWith.tr,
                              style: context.textTheme.bodyMedium,
                            ).paddingSymmetric(horizontal: 10.w),
                            Expanded(
                              child: Divider(
                                color: AppColors.dividerColor,
                                thickness: 0.5,
                              ),
                            ),
                          ],
                        ),

                        20.h.verticalSpace,

                        /// Social Login
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _socialIcon(
                              icon: AppAssets.googleLogoIcon,
                              onTap: c.loginWithGoogle,
                            ),
                            16.w.horizontalSpace,
                            _socialIcon(
                              icon: AppAssets.appleLogoIcon,
                              onTap: c.loginWithApple,
                              color: AppColors.borderColor,
                            ),
                          ],
                        ),
                        32.h.verticalSpace,
                      ],
                    ),
                  ),
                ),
              ),
            ),

            /// Sign Up
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "${StrConst.dontHaveAccount.tr} ",
                  style: context.textTheme.bodySmall,
                ),
                GestureDetector(
                  onTap: () {
                    // Unfocus all text fields
                    FocusManager.instance.primaryFocus?.unfocus();

                    Get.toNamed(AppRoutes.signUpScr);
                  },
                  child: Text(
                    StrConst.signUp.tr,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: AppColors.primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ).paddingSymmetric(vertical: 30.h),
          ],
        ).paddingSymmetric(horizontal: 20),
      ),
    );
  }

  /// Social icon widget
  Widget _socialIcon({
    required String icon,
    required VoidCallback onTap,
    Color? color,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(10.w),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.borderColor, width: 0.4.w),
        ),
        child: SvgIconComponent(
          icon: icon,
          height: 20.h,
          width: 20.w,
          color: color,
        ),
      ),
    );
  }
}
