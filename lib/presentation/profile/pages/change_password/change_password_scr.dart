import 'package:animate_do/animate_do.dart';
import 'package:core_validation/core_validation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_kinori/presentation/auth/signup/signup_ctrl.dart';
import 'package:flutter_kinori/presentation/profile/pages/change_password/change_password_ctrl.dart';
import 'package:flutter_kinori/presentation/utils/common_appbar.dart';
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

class ChangePasswordScr extends StatelessWidget {
  ChangePasswordScr({super.key});

  final ChangePasswordCtrl c = Get.find<ChangePasswordCtrl>();

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      appBar: CommonScreenAppBar(title: StrConst.changePasswordTitle.tr),
      body: Form(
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
                25.h.verticalSpace,

                /// old password
                FadeInLeft(
                  child: TextFieldComponent(
                    c.oldPasswordCtrl,
                    labelText: StrConst.changePasswordOldPasswordLabel.tr,
                    hintText: StrConst.changePasswordOldPasswordHint.tr,
                    currentFocus: c.oldPasswordFocus,
                    nextFocus: c.newPasswordFocus,
                    isPassword: true,
                    validator: (value) {
                      return Validator.required(value);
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

                /// new Password
                FadeInRight(
                  child: TextFieldComponent(
                    c.newPasswordCtrl,
                    labelText: StrConst.changePasswordNewPasswordLabel.tr,
                    hintText: StrConst.changePasswordNewPasswordHint.tr,
                    isPassword: true,
                    currentFocus: c.newPasswordFocus,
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
                    labelText: StrConst.changePasswordConfirmPasswordLabel.tr,
                    hintText: StrConst.changePasswordConfirmPasswordHint.tr,
                    isPassword: true,
                    currentFocus: c.confirmPasswordFocus,
                    validator: (value) {
                      return Validator.confirmPassword(
                        value,
                        c.newPasswordCtrl.text,
                      );
                    },
                    prefixWidget: SvgIconComponent(
                      icon: AppAssets.lockIcon,
                      height: 18,
                      width: 18,
                      color: AppColors.svgIconColor,
                    ).paddingOnly(left: 17.w, right: 8.w),
                  ).paddingSymmetric(horizontal: 20.w),
                ),

                25.h.verticalSpace,

                /// Sign Up Button
                ButtonComponent(
                  StrConst.changePasswordUpdatePassword.tr,
                  onBtnPressed: () {
                    if (c.formKey.currentState!.validate()) {
                      // c.changePasswordApiCall();
                    }
                  },
                ).paddingSymmetric(horizontal: 20.w),

                20.h.verticalSpace,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
