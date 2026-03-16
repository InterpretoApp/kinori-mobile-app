import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:core_validation/core_validation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_kinori/presentation/profile/pages/edit_profile/edit_profile_ctrl.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/string_constants.dart';
import '../../../../core/services/init_service.dart';
import '../../../utils/button_component.dart';
import '../../../utils/common_appbar.dart';
import '../../../utils/main_scaffold.dart';
import '../../../utils/common_chip.dart';
import '../../../utils/svg_icon_component.dart';
import '../../../utils/text_field_component.dart';

class EditProfileScr extends StatelessWidget {
  EditProfileScr({super.key});

  final EditProfileCtrl c = Get.put(EditProfileCtrl());

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      appBar: CommonScreenAppBar(title: StrConst.profileEditProfile.tr),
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
                    20.h.verticalSpace,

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

                            /// Camera Icon
                            Positioned(
                              bottom: 10,
                              right: 15,
                              child: Container(
                                padding: const EdgeInsets.all(7),
                                decoration: BoxDecoration(
                                  color: AppColors.primaryColor.withOpacity(
                                    0.8,
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.camera_alt,
                                  size: 14.sp,
                                  color: Colors.white,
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

                    /// user email
                    TextFieldComponent(
                      TextEditingController(text: app.userModel().email),
                      labelText: StrConst.emailLabel.tr,
                      hintText: StrConst.emailHint.tr,
                      keyboardType: TextInputType.emailAddress,
                      textStyle: context.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w400,
                        color: AppColors.subtitleColor,
                      ),
                      readOnly: true,
                      prefixWidget: SvgIconComponent(
                        icon: AppAssets.emailIcon,
                        height: 18,
                        width: 18,
                        color: AppColors.svgIconColor,
                      ).paddingOnly(left: 18.w, right: 10.w),
                      currentFocus: FocusNode(),
                    ),

                    15.h.verticalSpace,

                    /// Date of Birth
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
 /*                   MultilineTextFieldComponent(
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
                      prefixWidget: Padding(
                        padding: EdgeInsets.only(left: 18.w, right: 10.w),
                        child: SvgIconComponent(
                          icon: AppAssets.textDescriptionIcon,
                          height: 18,
                          width: 18,
                          color: AppColors.svgIconColor,
                        ),
                      ),
                    ),*/
                    TextFieldComponent(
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
                    ),

                    20.h.verticalSpace,

                    /// Interests
                    Text(StrConst.selectYourInterest.tr),
                    10.h.verticalSpace,

                    /// Interest Chips
                    Obx(() {
                      return Wrap(
                        spacing: 8.w,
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

                    30.h.verticalSpace,

                    /// Save Changes Button
                    ButtonComponent(
                      StrConst.saveChanges.tr,
                      onBtnPressed: () {
                        if (c.formKey.currentState!.validate()) {
                          c.saveChanges();
                        }
                      },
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
