import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/app_colors.dart';
import 'package:flutter_kinori/core/constants/url_const.dart';
import 'package:flutter_kinori/presentation/utils/main_scaffold.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/constants/string_constants.dart';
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
            child: SingleChildScrollView(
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              c.community.title,
                              style: context.textTheme.titleMedium?.copyWith(
                                color: AppColors.whiteColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (c
                                .community
                                .communityDescription
                                .isNotEmpty) ...[
                              10.h.verticalSpace,
                              Text(
                                c.community.communityDescription,
                                style: context.textTheme.labelMedium?.copyWith(
                                  color: AppColors.whiteColor,
                                ),
                              ),
                            ],
                          ],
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
                        Text(
                          StrConst.communityAboutThisGroup.tr,
                          style: context.textTheme.headlineMedium?.copyWith(
                            fontSize: 18,
                          ),
                        ),
                        10.h.verticalSpace,
                        Text(
                          'This is a community for passionate hikers who love to explore nature\'s beauty on weekends. We organize weekly treks, share tips, and build lasting friendships. All skill levels are welcome!',
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: AppColors.subtitleColor,
                          ),
                        ),
                        15.h.verticalSpace,
                        Text(
                          StrConst.communityAdmins.tr,
                          style: context.textTheme.headlineMedium?.copyWith(
                            fontSize: 18,
                          ),
                        ),
                        10.h.verticalSpace,
                        Row(
                          children: c.admins
                              .map(
                                (img) => Padding(
                                  padding: EdgeInsets.only(right: 10.w),
                                  child: CircleAvatar(
                                    radius: 20.r,
                                    backgroundImage: CachedNetworkImageProvider(
                                      img,
                                    ),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                        15.h.verticalSpace,
                        Text(
                          '${StrConst.communityTotalMembers.tr} (${c.members.length})',
                          style: context.textTheme.headlineMedium?.copyWith(
                            fontSize: 18,
                          ),
                        ),
                        10.h.verticalSpace,
                        Column(
                          children: c.members.map((m) {
                            return CommonListCard(
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 22.r,
                                    backgroundImage: CachedNetworkImageProvider(
                                      m.image,
                                    ),
                                  ),
                                  12.w.horizontalSpace,
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        m.name,
                                        style: context.textTheme.headlineSmall
                                            ?.copyWith(fontSize: 16),
                                      ),
                                      Text(
                                        m.location,
                                        style: context.textTheme.labelMedium
                                            ?.copyWith(
                                              color: AppColors.subtitleColor,
                                            ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ).paddingOnly(bottom: 15),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Obx(
            () => ButtonComponent(
              StrConst.communityJoinGroup.tr,
              onBtnPressed: c.isJoining.value ? null : c.joinCommunity,
            ).paddingAll(20),
          ),
        ],
      ),
    );
  }
}
