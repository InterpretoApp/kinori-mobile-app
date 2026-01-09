import 'package:animate_do/animate_do.dart';
import 'package:core_validation/core_validation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_kinori/presentation/auth/signup/signup_ctrl.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:flutter_kinori/core/constants/app_assets.dart';
import 'package:flutter_kinori/core/constants/app_colors.dart';
import 'package:flutter_kinori/core/constants/string_constants.dart';
import 'package:flutter_kinori/core/routes/app_routes.dart';

import 'package:flutter_kinori/presentation/utils/main_scaffold.dart';
import 'package:flutter_kinori/presentation/utils/text_field_component.dart';
import 'package:flutter_kinori/presentation/utils/button_component.dart';
import 'package:flutter_kinori/presentation/utils/svg_icon_component.dart';

import '../../../core/services/init_service.dart';

class SignUpScr extends StatelessWidget {
  SignUpScr({super.key});

  final SignUpCtrl c = Get.find<SignUpCtrl>();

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
            /// Scrollable content
            Expanded(
              child: Form(
                key: c.formKey,
                child: GestureDetector(
                  onTap: () {
                    FocusScope.of(context).unfocus();
                  },
                  child: SingleChildScrollView(
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        60.h.verticalSpace,

                        /// App Logo
                        Image.asset(Get.isDarkMode?AppAssets.appNameLogoDarkImg:AppAssets.appNameLogoImg, height: 60.h),

                        20.h.verticalSpace,

                        /// Title
                        Text(
                          StrConst.signUpTitle.tr,
                          textAlign: TextAlign.center,
                          style: context.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ).paddingSymmetric(horizontal: 20.w),

                        5.h.verticalSpace,

                        /// Subtitle
                        Text(
                          StrConst.signUpSubtitle.tr,
                          textAlign: TextAlign.center,
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: AppColors.subtitleColor,
                          ),
                        ).paddingSymmetric(horizontal: 20.w),

                        25.h.verticalSpace,

                        /// Email
                        FadeInLeft(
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
                          ).paddingSymmetric(horizontal: 20.w),
                        ),

                        15.h.verticalSpace,

                        /// Password
                        FadeInRight(
                          child: TextFieldComponent(
                            c.passwordCtrl,
                            labelText: StrConst.passwordLabel.tr,
                            hintText: StrConst.passwordHint.tr,
                            isPassword: true,
                            currentFocus: c.passwordFocus,
                            nextFocus: c.confirmPasswordFocus,
                            validator: (value) {
                              return Validator.password(value);
                            },
                            prefixWidget: SvgIconComponent(
                              icon: AppAssets.lockIcon,
                              height: 18,
                              width: 18,
                              color: AppColors.svgIconColor,
                            ).paddingOnly(left: 17.w, right: 8.w),
                          ).paddingSymmetric(horizontal: 20.w),
                        ),

                        15.h.verticalSpace,

                        /// Confirm Password
                        FadeInLeft(
                          child: TextFieldComponent(
                            c.confirmPasswordCtrl,
                            labelText: StrConst.confirmPasswordLabel.tr,
                            hintText: StrConst.confirmPasswordHint.tr,
                            isPassword: true,
                            currentFocus: c.confirmPasswordFocus,
                            validator: (value) {
                              return Validator.confirmPassword(value, c.passwordCtrl.text);
                            },
                            prefixWidget: SvgIconComponent(
                              icon: AppAssets.lockIcon,
                              height: 18,
                              width: 18,
                              color: AppColors.svgIconColor,
                            ).paddingOnly(left: 17.w, right: 8.w),
                          ).paddingSymmetric(horizontal: 20.w),
                        ),

                        10.h.verticalSpace,

                        /// Terms & Conditions
                        Row(
                          children: [
                            Obx(
                              () => Checkbox(
                                value: c.isTermsAccepted.value,
                                activeColor: AppColors.primaryColor,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4.r),
                                ),
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                                side: BorderSide(
                                  color: AppColors.borderColor,
                                  width: 0.5.w,
                                ),
                                onChanged: (value) {
                                  c.isTermsAccepted.value = value ?? false;
                                },
                              ),
                            ),
                            Expanded(
                              child: RichText(
                                text: TextSpan(
                                  text: "${StrConst.iAgreeTo.tr} ",
                                  style: context.textTheme.bodySmall,
                                  children: [
                                    TextSpan(
                                      text: StrConst.termsAndConditions.tr,
                                      recognizer:
                                      TapGestureRecognizer()
                                        ..onTap = () {
                                          FocusScope.of(context).focusedChild?.unfocus();
                                          FocusScope.of(context).unfocus();
                                          Get.toNamed(AppRoutes.termsOfServiceScr);
                                        },
                                      style: context.textTheme.bodySmall?.copyWith(
                                        fontWeight: FontWeight.w500,
                                        decoration: TextDecoration.underline,
                                        decorationColor: AppColors.secondaryColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ).paddingSymmetric(horizontal: 12.w),

                        20.h.verticalSpace,

                        /// Sign Up Button
                        ButtonComponent(
                          StrConst.signUp.tr,
                          onBtnPressed: (){
                            if(c.formKey.currentState!.validate()){
                              c.signupApiCall();
                            }
                          },
                        ).paddingSymmetric(horizontal: 20.w),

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
                              StrConst.orSignInWith.tr.replaceAll(
                                "Sign In",
                                "Sign Up",
                              ),
                              style: context.textTheme.bodyMedium,
                            ).paddingSymmetric(horizontal: 10.w),
                            Expanded(
                              child: Divider(
                                color: AppColors.dividerColor,
                                thickness: 0.5,
                              ),
                            ),
                          ],
                        ).paddingSymmetric(horizontal: 20.w),

                        20.h.verticalSpace,

                        /// Social Signup
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _socialIcon(
                              icon: AppAssets.googleLogoIcon,
                              onTap: c.googleSignUp,
                            ),
                            16.w.horizontalSpace,
                            _socialIcon(
                              icon: AppAssets.appleLogoIcon,
                              onTap: c.appleSignUp,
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

            /// Fixed bottom: Already have account
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "${StrConst.alreadyHaveAccount.tr} ",
                  style: context.textTheme.bodySmall,
                ),
                GestureDetector(
                  onTap: () => Get.back(),
                  child: Text(
                    StrConst.signIn.tr,
                    style: context.textTheme.bodySmall?.copyWith(
                      color: AppColors.primaryColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ).paddingSymmetric(vertical: 30.h),
          ],
        ),
      ),
    );
  }

  /// Social icon widget
  Widget _socialIcon({required String icon, required VoidCallback onTap, Color? color}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(10.w),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.borderColor, width: 0.4.w),
        ),
        child: SvgIconComponent(icon: icon, height: 20.h, width: 20.w, color: color,),
      ),
    );
  }
}
