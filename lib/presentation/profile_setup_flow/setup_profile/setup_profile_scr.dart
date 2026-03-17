import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:core_validation/core_validation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/app_assets.dart';
import 'package:flutter_kinori/core/services/init_service.dart';
import 'package:flutter_kinori/presentation/profile_setup_flow/setup_profile/setup_profile_ctrl.dart';
import 'package:flutter_kinori/presentation/utils/main_scaffold.dart';
import 'package:flutter_kinori/presentation/utils/svg_icon_component.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/string_constants.dart';
import '../../../presentation/utils/button_component.dart';
import '../../../presentation/utils/text_field_component.dart';
import '../../utils/common_chip.dart';
import '../profile_setup_flow_ctrl.dart';
import '../profile_setup_flow_scr.dart';
import '../select_country/select_country_scr.dart';

class SetupProfileScr extends StatelessWidget {
  SetupProfileScr({super.key});

  final setupCtrl = Get.find<ProfileSetupFlowCtrl>();
  final c = Get.put(SetupProfileCtrl());

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: SafeArea(
          child: Form(
            key: c.formKey,
            child: GestureDetector(
              onTap: () {
                FocusScope.of(context).unfocus();
              },
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    16.h.verticalSpace,

                    /// Title
                    Center(
                      child: Text(
                        StrConst.setUpProfileTitle.tr,
                        style: context.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),

                    10.h.verticalSpace,

                    /// Progress Bar
                    ProfileProgressBar(),

                    15.h.verticalSpace,

                    /// Profile Image
                    Center(
                      child: GestureDetector(
                        onTap: c.selectProfileImage,
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            Obx(() {
                              final imagePath = c.profileImagePath.value;

                              if (imagePath.isNotEmpty) {
                                return CircleAvatar(
                                  radius: 80.r,
                                  backgroundColor: AppColors.primaryLight
                                      .withValues(alpha: 0.4),
                                  backgroundImage: imagePath.startsWith('http')
                                      ? CachedNetworkImageProvider(imagePath)
                                      : FileImage(File(imagePath))
                                            as ImageProvider,
                                );
                              }

                              /// Placeholder
                              return CircleAvatar(
                                radius: 80.r,
                                backgroundColor: AppColors.primaryLight
                                    .withValues(alpha: 0.4),
                                child: Image.asset(
                                  AppAssets.profilePlaceholderImg,
                                ),
                              );
                            }),
                            // Camera icon overlay
                            Positioned(
                              bottom: 10.h,
                              right: 15,
                              child: Container(
                                padding: const EdgeInsets.all(7),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryColor.withValues(
                                    alpha: 0.7,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.camera_alt,
                                  size: 14.sp,
                                  color: AppColors.whiteColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    24.h.verticalSpace,

                    /// Full Name
                    TextFieldComponent(
                      c.fullNameCtrl,
                      labelText: StrConst.fullNameLabel.tr,
                      hintText: StrConst.fullNameHint.tr,
                      keyboardType: TextInputType.name,
                      currentFocus: c.fullNameFocusNode,
                      validator: (value) {
                        return Validator.name(value);
                      },
                      prefixWidget: SvgIconComponent(
                        icon: AppAssets.personIcon,
                        height: 18,
                        width: 18,
                        color: AppColors.svgIconColor,
                      ).paddingOnly(left: 18.w, right: 10.w),
                    ),

                    15.h.verticalSpace,

                    TextFieldComponent(
                      c.dobCtrl,
                      labelText: StrConst.dobLabel.tr,
                      hintText: StrConst.dobHint.tr,
                      readOnly: true,
                      currentFocus: c.dobFocusNode,
                      onTap: c.selectDob,
                      validator: (value) {
                        return Validator.required(
                          value,
                          fieldName: 'Date of birth',
                        );
                      },
                      prefixWidget: Icon(
                        Icons.calendar_today,
                        size: 18,
                        color: AppColors.svgIconColor,
                      ).paddingOnly(left: 18.w, right: 10.w),
                    ),

                    15.h.verticalSpace,

                    /// Short Intro
                    MultilineTextFieldComponent(
                      controller: c.introCtrl,
                      currentFocus: c.introFocusNode,
                      labelText: StrConst.shortIntroLabel.tr,
                      hintText: StrConst.shortIntroHint.tr,
                      maxLines: 7,
                      maxLength: 300,
                      validator: (value) {
                        return Validator.required(
                          value,
                          fieldName: 'Short introduction',
                        );
                      },
                      prefixWidget: SvgIconComponent(
                        icon: AppAssets.textDescriptionIcon,
                        height: 18,
                        width: 18,
                        color: AppColors.svgIconColor,
                      ),
                    ),

                    /*TextFieldComponent(
                      c.introCtrl,
                      labelText: StrConst.shortIntroLabel.tr,
                      hintText: StrConst.shortIntroHint.tr,
                      maxLines: 7,
                      maxLength: 300,
                      currentFocus: c.introFocusNode,
                      keyboardType: TextInputType.multiline,
                      validator: (value) {
                        return Validator.required(
                          value,
                          fieldName: 'Short introduction',
                        );
                      },
                      prefixWidget:
                          SvgIconComponent(
                            icon: AppAssets.textDescriptionIcon,
                            height: 18,
                            width: 18,
                            color: AppColors.svgIconColor,
                          ).paddingOnly(
                            left: 18.w,
                            right: 10.w,
                            top:
                                ScreenUtil().deviceType(context) ==
                                    DeviceType.tablet
                                ? 15.h
                                : 0,
                            bottom:
                                ScreenUtil().deviceType(context) ==
                                    DeviceType.tablet
                                ? 150
                                : 100,
                          ),
                    ),*/
                    20.h.verticalSpace,

                    /// Interests
                    Text(
                      StrConst.selectYourInterest.tr,
                      style: context.textTheme.titleSmall,
                    ),

                    10.h.verticalSpace,

                    /// Interest Chips
                    Obx(() {
                      return Wrap(
                        spacing: 8,
                        runSpacing: 8.h,
                        children: app.userInterestsList.map((interest) {
                          return ProfileChip(
                            title: interest.interest,
                            isSelected: c.selectedInterests.contains(interest),
                            onTap: () => c.toggleInterest(interest),
                          );
                        }).toList(),
                      );
                    }),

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
                            StrConst.next.tr,
                            onBtnPressed: () async {
                              FocusManager.instance.primaryFocus?.unfocus();
                              if (c.formKey.currentState!.validate()) {
                                await c.submitProfile();

                                if (c.profileImagePath.isNotEmpty &&
                                    app.userModel().fName.isNotEmpty &&
                                    app.userModel().dob.isNotEmpty &&
                                    app.userModel().shortIntro.isNotEmpty &&
                                    c.selectedInterests.isNotEmpty) {
                                  setupCtrl.next();
                                }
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
          ),
        ),
      ),
    );
  }
}
