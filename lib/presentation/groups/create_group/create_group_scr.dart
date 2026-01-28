import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:core_validation/core_validation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_kinori/presentation/groups/create_group/create_group_ctrl.dart';
import 'package:flutter_kinori/presentation/profile/pages/edit_profile/edit_profile_ctrl.dart';
import 'package:flutter_kinori/presentation/utils/common_appbar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_assets.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/string_constants.dart';
import '../../../../core/services/init_service.dart';
import '../../utils/app_switch.dart';
import '../../utils/button_component.dart';
import '../../utils/common_chip.dart';
import '../../utils/main_scaffold.dart';
import '../../utils/svg_icon_component.dart';
import '../../utils/text_field_component.dart';

class CreateGroupScr extends StatelessWidget {
  CreateGroupScr({super.key});

  final CreateGroupCtrl c = Get.put(CreateGroupCtrl());

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      appBar: CommonScreenAppBar(title: StrConst.groupsCreateNewGroup.tr),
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

                    /// Group Image
                    Center(
                      child: GestureDetector(
                        onTap: c.selectGroupImage,
                        child: Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            Obx(() {
                              final imagePath = c.groupImagePath.value;

                              if (imagePath.isNotEmpty) {
                                return CircleAvatar(
                                  radius: 80.r,
                                  backgroundColor: Colors.transparent,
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
                                child: SvgIconComponent(
                                   icon: AppAssets.groupIcon,
                                  height: 50,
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
                                child: const Icon(
                                  Icons.camera_alt,
                                  size: 14,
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
                      c.groupNameCtrl,
                      labelText: StrConst.groupNameLabel.tr,
                      hintText: StrConst.groupNameHint.tr,
                      keyboardType: TextInputType.name,
                      currentFocus: c.groupNameFocusNode,
                      validator: (value) {
                        return Validator.name(value);
                      },
                      prefixWidget: SvgIconComponent(
                        icon: AppAssets.groupIcon,
                        height: 18,
                        width: 18,
                        color: AppColors.svgIconColor,
                      ).paddingOnly(left: 18.w, right: 10.w),
                    ),

                    15.h.verticalSpace,

                    /// Description
                    TextFieldComponent(
                      c.descriptionCtrl,
                      labelText: StrConst.groupDescriptionLabel.tr,
                      hintText: StrConst.groupDescriptionHint.tr,
                      maxLines: 7,
                      maxLength: 300,
                      currentFocus: c.descriptionFocusNode,
                      keyboardType: TextInputType.multiline,
                      validator: (value) {
                        return Validator.required(
                          value,
                          fieldName: 'Description',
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
                            bottom:
                                ScreenUtil().deviceType(context) ==
                                    DeviceType.tablet
                                ? 140.h
                                : 90.h,
                          ),
                    ),

                    20.h.verticalSpace,

                    Container(
                      margin: EdgeInsets.only(bottom: 10.h),
                      padding: EdgeInsets.symmetric(horizontal: 12.w),
                      decoration: BoxDecoration(
                        color: AppColors.listCardColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  StrConst.groupApprovalLabel.tr,
                                  style: context.textTheme.labelLarge,
                                ),
                                Text(
                                  StrConst.groupApprovalDesc.tr,
                                  style: context.textTheme.labelSmall?.copyWith(
                                    fontSize: 8,
                                    color: AppColors.subtitleColor
                                  ),
                                ),
                              ],
                            ),
                          ),
                          AppSwitch(value: false, onChanged: (value) {}),
                        ],
                      ),
                    ),

                    30.h.verticalSpace,

                    /// Save Changes Button
                    ButtonComponent(
                      StrConst.createGroup.tr,
                      onBtnPressed: () {
                        if (c.formKey.currentState!.validate()) {
                          // API call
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
