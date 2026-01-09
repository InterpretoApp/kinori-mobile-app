import 'package:animate_do/animate_do.dart';
import 'package:core_validation/core_validation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/routes/app_routes.dart';
import 'package:flutter_kinori/presentation/auth/forgot_password/forgot_password_ctrl.dart';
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

class ForgotPasswordScr extends StatelessWidget {
  ForgotPasswordScr({super.key});

  final ForgotPasswordCtrl c = Get.find<ForgotPasswordCtrl>();

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
        },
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

                  /// Back Button
                  Align(alignment: Alignment.centerLeft, child: CommonBackButton()),

                  /// App Logo
                  Image.asset(
                    app.isDarkMode()
                        ? AppAssets.appNameLogoDarkImg
                        : AppAssets.appNameLogoImg,
                    height: 60.h,
                  ),

                  20.h.verticalSpace,

                  /// Title
                  Text(
                    StrConst.forgotPasswordTitle.tr,
                    textAlign: TextAlign.center,
                    style: context.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),

                  5.h.verticalSpace,

                  /// Subtitle
                  Text(
                    StrConst.forgotPasswordSubtitle.tr,
                    textAlign: TextAlign.center,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: AppColors.subtitleColor,
                    ),
                  ),

                  25.h.verticalSpace,

                  /// Email
                  FadeIn(
                    child: TextFieldComponent(
                      c.emailCtrl,
                      labelText: StrConst.emailLabel.tr,
                      hintText: StrConst.emailHint.tr,
                      keyboardType: TextInputType.emailAddress,
                      currentFocus: c.emailFocus,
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

                  25.h.verticalSpace,

                  /// Button
                  ButtonComponent(
                    StrConst.sendEmail.tr,
                    onBtnPressed: (){
                      if (c.formKey.currentState!.validate()) {
                        c.forgotPasswordSendMail();
                      }
                    },
                  ),

                  25.h.verticalSpace,
                ],
              ),
            ).paddingSymmetric(horizontal: 20),
          ),
        ),
      ),
    );
  }

  /// Social icon widget
  Widget _socialIcon({required String icon, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(10.w),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.secondaryColor, width: 0.4.w),
        ),
        child: SvgIconComponent(icon: icon, height: 20.h, width: 20.w),
      ),
    );
  }
}
