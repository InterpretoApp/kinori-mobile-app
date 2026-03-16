import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/app_colors.dart';
import 'package:flutter_kinori/core/constants/url_const.dart';
import 'package:flutter_kinori/presentation/utils/loader_view.dart';
import 'package:flutter_kinori/presentation/utils/main_scaffold.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/constants/string_constants.dart';
import '../../../core/routes/app_routes.dart';
import '../../utils/button_component.dart';
import '../../utils/common_list_card.dart';
import 'community_detail_ctrl.dart';

class CommunityDetailScr extends StatelessWidget {
  CommunityDetailScr({super.key});

  final c = Get.find<CommunityDetailCtrl>();

  @override
  Widget build(BuildContext context) {
    final imageUrl = c.community.image.startsWith('http')
        ? c.community.image
        : c.community.image.isNotEmpty
        ? '${UrlConst.imageBaseUrl}${c.community.image}'
        : '';

    return MainScaffold(
      body: Column(
        children: [
          Expanded(
            child: Obx(() {
              if (c.isLoadingMembers.value) {
                return Center(child: LottieLoader(isPrimary: true));
              }

              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Stack(
                      children: [
                        if (imageUrl.isNotEmpty)
                          CachedNetworkImage(
                            imageUrl: imageUrl,
                            height: 290.h,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              height: 290.h,
                              color: AppColors.greyColor.withValues(alpha: 0.3),
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.primaryColor,
                                ),
                              ),
                            ),
                            errorWidget: (context, url, error) => Container(
                              height: 290.h,
                              color: AppColors.greyColor.withValues(alpha: 0.3),
                              child: Icon(
                                Icons.image_not_supported,
                                size: 50,
                                color: AppColors.svgIconColor,
                              ),
                            ),
                          )
                        else
                          Container(
                            height: 290.h,
                            color: AppColors.primaryColor.withValues(alpha: 0.1),
                            child: Center(
                              child: Icon(
                                Icons.groups,
                                size: 80,
                                color: AppColors.primaryColor,
                              ),
                            ),
                          ),
                        Positioned.fill(
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.bottomCenter,
                                end: Alignment.topCenter,
                                colors: [
                                  AppColors.blackColor.withValues(alpha: 0.9),
                                  AppColors.blackColor.withValues(alpha: 0.2),
                                  AppColors.transparentColor,
                                ],
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          top: 40.h,
                          left: 16.w,
                          child: CommonBackButton(),
                        ),
                        Positioned(
                          bottom: 10.h,
                          left: 20.w,
                          right: 20.w,
                          child: Text(
                            c.community.title,
                            style: context.textTheme.titleMedium?.copyWith(
                              color: AppColors.whiteColor,
                              fontWeight: FontWeight.w600,
                              fontSize: 20.sp,
                            ),
                          ),
                        ),
                      ],
                    ),
                    20.h.verticalSpace,
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (c.community.communityDescription.isNotEmpty) ...[
                            Text(
                              StrConst.communityAboutThisGroup.tr,
                              style: context.textTheme.headlineMedium?.copyWith(
                                fontSize: 18.sp,
                              ),
                            ),
                            10.h.verticalSpace,
                            Text(
                              c.community.communityDescription,
                              style: context.textTheme.bodyMedium?.copyWith(
                                color: AppColors.subtitleColor,
                              ),
                            ),
                            15.h.verticalSpace,
                          ],
                          if (c.owners.isNotEmpty) ...[
                            Text(
                              c.owners.length > 1
                                  ? StrConst.communityOwners.tr
                                  : StrConst.communityOwner.tr,
                              style: context.textTheme.headlineMedium?.copyWith(
                                fontSize: 18.sp,
                              ),
                            ),
                            10.h.verticalSpace,
                            Row(
                              children: c.owners.map((owner) {
                                final ownerImageUrl = owner.profileImage != null &&
                                    owner.profileImage!.startsWith('http')
                                    ? owner.profileImage!
                                    : owner.profileImage != null &&
                                    owner.profileImage!.isNotEmpty
                                    ? '${UrlConst.imageBaseUrl}${owner.profileImage}'
                                    : '';

                                return Padding(
                                  padding: EdgeInsets.only(right: 10.w),
                                  child: GestureDetector(
                                    onTap: (){
                                      Get.toNamed(AppRoutes.otherUserProfileScr, arguments: owner.id);
                                    },
                                    child: CircleAvatar(
                                      radius: 20.r,
                                      backgroundColor: AppColors.greyColor
                                          .withValues(alpha: 0.2),
                                      backgroundImage: ownerImageUrl.isNotEmpty
                                          ? CachedNetworkImageProvider(
                                          ownerImageUrl)
                                          : null,
                                      child: ownerImageUrl.isEmpty
                                          ? Icon(Icons.person,
                                          size: 20,
                                          color: AppColors.greyColor)
                                          : null,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            15.h.verticalSpace,
                          ],
                          if (c.admins.isNotEmpty) ...[
                            Text(
                              StrConst.communityAdmins.tr,
                              style: context.textTheme.headlineMedium?.copyWith(
                                fontSize: 18,
                              ),
                            ),
                            10.h.verticalSpace,
                            Row(
                              children: c.admins.map((admin) {
                                final adminImageUrl = admin.profileImage != null &&
                                    admin.profileImage!.startsWith('http')
                                    ? admin.profileImage!
                                    : admin.profileImage != null &&
                                    admin.profileImage!.isNotEmpty
                                    ? '${UrlConst.imageBaseUrl}${admin.profileImage}'
                                    : '';

                                return Padding(
                                  padding: EdgeInsets.only(right: 10.w),
                                  child: GestureDetector(
                                    onTap: (){
                                      Get.toNamed(AppRoutes.otherUserProfileScr, arguments: admin.id);
                                    },
                                    child: CircleAvatar(
                                      radius: 20.r,
                                      backgroundColor: AppColors.greyColor
                                          .withValues(alpha: 0.2),
                                      backgroundImage: adminImageUrl.isNotEmpty
                                          ? CachedNetworkImageProvider(
                                          adminImageUrl)
                                          : null,
                                      child: adminImageUrl.isEmpty
                                          ? Icon(Icons.person,
                                          size: 20,
                                          color: AppColors.greyColor)
                                          : null,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            15.h.verticalSpace,
                          ],
                          if (c.members.isNotEmpty) ...[
                            Text(
                              '${StrConst.communityTotalMembers.tr} (${c.members.length})',
                              style: context.textTheme.headlineMedium?.copyWith(
                                fontSize: 18.sp,
                              ),
                            ),
                            10.h.verticalSpace,
                            Column(
                              children: c.members.map((member) {
                                final memberImageUrl =
                                member.profileImage != null &&
                                    member.profileImage!.startsWith('http')
                                    ? member.profileImage!
                                    : member.profileImage != null &&
                                    member.profileImage!.isNotEmpty
                                    ? '${UrlConst.imageBaseUrl}${member.profileImage}'
                                    : '';

                                return CommonListCard(
                                  child: Row(
                                    children: [
                                      GestureDetector(
                                        onTap: (){
                                          Get.toNamed(AppRoutes.otherUserProfileScr, arguments: member.id);
                                        },
                                        child: CircleAvatar(
                                          radius: 22.r,
                                          backgroundColor: AppColors.greyColor
                                              .withValues(alpha: 0.2),
                                          backgroundImage:
                                          memberImageUrl.isNotEmpty
                                              ? CachedNetworkImageProvider(
                                              memberImageUrl)
                                              : null,
                                          child: memberImageUrl.isEmpty
                                              ? Icon(Icons.person,
                                              size: 22,
                                              color: AppColors.greyColor)
                                              : null,
                                        ),
                                      ),
                                      12.w.horizontalSpace,
                                      Expanded(
                                        child: Text(
                                          member.fullName,
                                          style: context
                                              .textTheme.headlineSmall
                                              ?.copyWith(fontSize: 16.sp),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ).paddingOnly(bottom: 15),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
          Obx(() {
            if (!c.isAlreadyMember.value) {
              return ButtonComponent(
                StrConst.communityJoinGroup.tr,
                onBtnPressed: c.isJoining.value ? null : c.joinCommunity,
              ).paddingAll(20);
            } else {
              return OutlineButtonComponent(
                btnText: StrConst.communityLeaveGroup.tr,
                  onBtnPressed: c.isLeaving.value
              ? null
                  : () {
                LeaveCommunityDialog.show(
                  onLeave: c.leaveCommunity,
                );
              },

              ).paddingAll(20);
            }
          }),
        ],
      ),
    );
  }
}


class LeaveCommunityDialog extends StatelessWidget {
  final VoidCallback onLeave;

  const LeaveCommunityDialog({
    super.key,
    required this.onLeave,
  });

  static Future<void> show({
    required VoidCallback onLeave,
  }) {
    return Get.dialog(
      LeaveCommunityDialog(onLeave: onLeave),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.dialogBgColor,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          /// Icon (same style as clear chat / logout)
          Icon(
            Icons.exit_to_app,
            color: AppColors.primaryColor,
            size: 45,
          ),

          10.h.verticalSpace,

          /// Title
          Text(
            StrConst.communityLeaveGroup.tr,
            textAlign: TextAlign.center,
            style: context.textTheme.headlineMedium,
          ),

          5.h.verticalSpace,

          /// Subtitle
          Text(
            StrConst.communityLeaveGroupConfirmation.tr,
            textAlign: TextAlign.center,
            style: context.textTheme.bodyMedium,
          ),

          20.h.verticalSpace,

          /// Buttons
          Row(
            children: [
              Expanded(
                child: OutlineButtonComponent(
                  btnText: StrConst.cancel.tr,
                  onBtnPressed: Get.back,
                ),
              ),

              6.w.horizontalSpace,

              Expanded(
                child: ButtonComponent(
                  StrConst.leave.tr,
                  onBtnPressed: () {
                    Get.back();
                    onLeave();
                  },
                ),
              ),
            ],
          ),
        ],
      ).paddingAll(20),
    );
  }
}
