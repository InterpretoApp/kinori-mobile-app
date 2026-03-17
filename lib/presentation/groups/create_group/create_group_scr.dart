import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:core_validation/core_validation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_kinori/presentation/groups/create_group/create_group_ctrl.dart';
import 'package:flutter_kinori/presentation/utils/common_appbar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/string_constants.dart';
import '../../../data/models/available_friends_model.dart';
import '../../utils/app_switch.dart';
import '../../utils/button_component.dart';
import '../../utils/main_scaffold.dart';
import '../../utils/svg_icon_component.dart';
import '../../utils/text_field_component.dart';

class CreateGroupScr extends StatelessWidget {
  CreateGroupScr({super.key});

  final CreateGroupCtrl c = Get.find<CreateGroupCtrl>();

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      appBar: CommonScreenAppBar(title: StrConst.groupsCreateNewGroup.tr),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: SafeArea(
          child: Form(
            key: c.formKey,
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  20.h.verticalSpace,
                  _buildGroupImage(),
                  24.h.verticalSpace,
                  _buildGroupNameField(),
                  15.h.verticalSpace,
                  _buildDescriptionField(context),
                  20.h.verticalSpace,
                  _buildApprovalToggle(),
                  15.h.verticalSpace,
                  _buildMembersSection(),
                  30.h.verticalSpace,
                  _buildCreateButton(),
                  20.h.verticalSpace,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGroupImage() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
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
                          : FileImage(File(imagePath)) as ImageProvider,
                    );
                  }

                  return CircleAvatar(
                    radius: 80.r,
                    backgroundColor: AppColors.primaryLight.withValues(alpha: 0.4),
                    child: SvgIconComponent(
                      icon: AppAssets.groupIcon,
                      height: 50,
                    ),
                  );
                }),
                Positioned(
                  bottom: 10.h,
                  right: 15,
                  child: Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withOpacity(0.8),
                      shape: BoxShape.circle,
                    ),
                    child:  Icon(
                      Icons.camera_alt,
                      size: 14.sp,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          8.h.verticalSpace,
          Text(
            '(Upload a Group Cover Image)',
            style: Get.context!.textTheme.labelSmall?.copyWith(
              color: AppColors.subtitleColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupNameField() {
    return TextFieldComponent(
      c.groupNameCtrl,
      labelText: StrConst.groupNameLabel.tr,
      hintText: StrConst.groupNameHint.tr,
      keyboardType: TextInputType.name,
      currentFocus: c.groupNameFocusNode,
      validator: (value) => Validator.name(value),
      prefixWidget: SvgIconComponent(
        icon: AppAssets.groupIcon,
        height: 18,
        width: 18,
        color: AppColors.svgIconColor,
      ).paddingOnly(left: 18.w, right: 10.w),
    );
  }

  Widget _buildDescriptionField(BuildContext context) {
    return MultilineTextFieldComponent(
      controller: c.descriptionCtrl,
      currentFocus: c.descriptionFocusNode,
      labelText: StrConst.groupDescriptionLabel.tr,
      hintText: StrConst.groupDescriptionHint.tr,
      maxLines: 7,
      maxLength: 300,
      validator: (value) => Validator.required(value, fieldName: 'Description'),
      prefixWidget: SvgIconComponent(
        icon: AppAssets.textDescriptionIcon,
        height: 18,
        width: 18,
        color: AppColors.svgIconColor,
      ),
    );
      /*TextFieldComponent(
      c.descriptionCtrl,
      labelText: StrConst.groupDescriptionLabel.tr,
      hintText: StrConst.groupDescriptionHint.tr,
      maxLines: 7,
      maxLength: 300,
      currentFocus: c.descriptionFocusNode,
      keyboardType: TextInputType.multiline,
      validator: (value) => Validator.required(value, fieldName: 'Description'),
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
    );*/
  }

  Widget _buildApprovalToggle() {
    return Obx(() {
      return Container(
        margin: EdgeInsets.only(bottom: 10.h),
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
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
                    style: Get.context!.textTheme.labelLarge,
                  ),
                  Text(
                    StrConst.groupApprovalDesc.tr,
                    style: Get.context!.textTheme.labelSmall?.copyWith(
                      fontSize: 10.sp,
                      color: AppColors.subtitleColor,
                    ),
                  ),
                ],
              ),
            ),
            AppSwitch(
              value: c.requireApproval.value,
              onChanged: c.toggleRequireApproval,
            ),
          ],
        ),
      );
    });
  }

  Widget _buildMembersSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          StrConst.communitySelectMembers.tr,
          style: Get.context!.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        8.h.verticalSpace,
        _buildMemberSelector(),
        _buildSelectedMembersDisplay(),
      ],
    );
  }

  Widget _buildMemberSelector() {
    return Obx(() {
      return InkWell(
        onTap: c.showAddMembersBottomSheet,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
          decoration: BoxDecoration(
            color: AppColors.listCardColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.people_outline,
                  color: AppColors.primaryColor,
                  size: 20,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.selectedMembers.isEmpty
                          ? StrConst.communitySelectMembers.tr
                          : '${c.selectedMembers.length} ${StrConst.communityMembersSelected.tr}',
                      style: Get.context!.textTheme.labelLarge?.copyWith(
                        color: c.selectedMembers.isEmpty
                            ? AppColors.subtitleColor
                            : (Get.isDarkMode ? AppColors.warmColor : AppColors.secondaryColor),
                      ),
                    ),
                    if (c.selectedMembers.isNotEmpty)
                      Text(
                        StrConst.communityTapToEdit.tr,
                        style: Get.context!.textTheme.labelSmall?.copyWith(
                          fontSize: 8,
                          color: AppColors.subtitleColor,
                        ),
                      ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                color: AppColors.subtitleColor,
                size: 16,
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildSelectedMembersDisplay() {
    return Obx(() {
      if (c.selectedMembers.isEmpty) return SizedBox.shrink();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          12.h.verticalSpace,
          Container(
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: AppColors.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      size: 16,
                      color: AppColors.primaryColor,
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      StrConst.communitySelectedMembers.tr,
                      style: Get.context!.textTheme.labelMedium?.copyWith(
                        color: AppColors.primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                8.h.verticalSpace,
                Wrap(
                  spacing: 8.w,
                  runSpacing: 8.h,
                  children: c.selectedMembers.map((member) {
                    return _buildMemberChip(member);
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      );
    });
  }

  Widget _buildMemberChip(AvailableFriend member) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: AppColors.primaryColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.person,
            size: 14,
            color: AppColors.whiteColor,
          ),
          SizedBox(width: 4.w),
          Text(
            '${member.fName} ${member.lName ?? ''}'.trim(),
            style: Get.context!.textTheme.labelSmall?.copyWith(
              color: AppColors.whiteColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(width: 6.w),
          GestureDetector(
            onTap: () => c.removeMember(member.id),
            child: Icon(
              Icons.close,
              size: 14,
              color: AppColors.whiteColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCreateButton() {
    return Obx(() {
      if (c.isCreating.value) {
        return ButtonComponent(
          StrConst.creating.tr,
          onBtnPressed: null,
        );
      }
      return ButtonComponent(
        StrConst.createGroup.tr,
        onBtnPressed: c.createGroup,
      );
    });
  }
}