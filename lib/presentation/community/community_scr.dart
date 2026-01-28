/*
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/app_colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_kinori/core/constants/string_constants.dart';
import 'package:flutter_kinori/presentation/utils/common_appbar.dart';
import 'package:get/get.dart';

import '../../data/models/community_model.dart';
import '../utils/main_scaffold.dart';
import '../utils/button_component.dart';
import 'community_ctrl.dart';
import 'community_detail/community_detail_scr.dart';

class CommunityScr extends StatelessWidget {
  CommunityScr({super.key});

  final CommunityCtrl c = Get.find<CommunityCtrl>();

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      appBar: CommonPageAppBar(title: StrConst.communityTitle.tr),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(StrConst.allCommunities.tr, style: context.textTheme.titleSmall),
          15.h.verticalSpace,
          Expanded(
            child: ListView.separated(
              itemCount: c.communities.length,
              separatorBuilder: (_, __) => 15.h.verticalSpace,
              itemBuilder: (context, index) {
                final item = c.communities[index];
                return CommunityCard(item: item);
              },
            ),
          ),
        ],
      ).paddingSymmetric(horizontal: 20.w, vertical: 15.h),
    );
  }
}

class CommunityCard extends StatelessWidget {
  final CommunityModel item;

  const CommunityCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.r),
        color: Get.isDarkMode? AppColors.whiteColor.withValues(alpha: 0.1):AppColors.whiteColor.withValues(alpha: 0.85),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Image
          ClipRRect(
            borderRadius: BorderRadius.vertical(top: Radius.circular(10.r)),
            child: CachedNetworkImage(
              imageUrl: item.image,
              height: 152.h,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),

          Padding(
            padding: EdgeInsets.all(10.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Title
                Text(
                  item.title,
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),

                10.h.verticalSpace,

                /// Members
                Row(
                  children: [
                    Icon(Icons.group, size: 16, color: AppColors.svgIconColor),
                    10.w.horizontalSpace,
                    Text(
                      '${item.members} members',
                      style: context.textTheme.bodySmall,
                    ),
                  ],
                ),

                10.h.verticalSpace,

                /// Description
                Text(
                  item.description,
                  style: context.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),

                10.h.verticalSpace,

                /// Buttons
                Row(
                  children: [
                    Expanded(
                      child: ButtonComponent(
                        StrConst.communityJoin.tr,
                        onBtnPressed: () {},
                      ),
                    ),
                    15.w.horizontalSpace,
                    Expanded(
                      child: OutlineButtonComponent(
                        btnText: StrConst.communityView.tr,
                        onBtnPressed: () {
                          Get.to(() => CommunityDetailScr(), arguments: item);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
*/


import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/app_colors.dart';
import 'package:flutter_kinori/core/constants/url_const.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_kinori/core/constants/string_constants.dart';
import 'package:flutter_kinori/presentation/utils/common_appbar.dart';
import 'package:get/get.dart';

import '../../data/models/community_model.dart';
import '../utils/main_scaffold.dart';
import '../utils/button_component.dart';
import 'community_ctrl.dart';
import 'community_detail/community_detail_scr.dart';

class CommunityScr extends StatelessWidget {
  CommunityScr({super.key});

  final CommunityCtrl c = Get.find<CommunityCtrl>();
  final ScrollController scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    scrollController.addListener(() {
      if (scrollController.position.pixels >=
          scrollController.position.maxScrollExtent - 200) {
        c.loadMore();
      }
    });

    return MainScaffold(
      appBar: CommonPageAppBar(title: StrConst.communityTitle.tr),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(StrConst.allCommunities.tr, style: context.textTheme.titleSmall),
          15.h.verticalSpace,
          Expanded(
            child: Obx(() {
              if (c.isLoading.value && c.communities.isEmpty) {
                return Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primaryColor,
                  ),
                );
              }

              if (c.communities.isEmpty) {
                return Center(
                  child: Text(
                    'No communities found',
                    style: context.textTheme.bodyMedium,
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: c.refreshCommunities,
                color: AppColors.primaryColor,
                child: ListView.separated(
                  controller: scrollController,
                  itemCount: c.communities.length + (c.isLoading.value ? 1 : 0),
                  separatorBuilder: (_, __) => 15.h.verticalSpace,
                  itemBuilder: (context, index) {
                    if (c.isLoading.value && index == c.communities.length) {
                      return Center(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: CircularProgressIndicator(
                            color: AppColors.primaryColor,
                          ),
                        ),
                      );
                    }

                    final item = c.communities[index];
                    return CommunityCard(item: item);
                  },
                ),
              );
            }),
          ),
        ],
      ).paddingSymmetric(horizontal: 20.w, vertical: 15.h),
    );
  }
}

class CommunityCard extends StatelessWidget {
  final CommunityModel item;

  const CommunityCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final imageUrl = item.image.startsWith('http')
        ? item.image
        : item.image.isNotEmpty
        ? '${UrlConst.imageBaseUrl}${item.image}'
        : '';

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.r),
        color: Get.isDarkMode
            ? AppColors.whiteColor.withValues(alpha: 0.1)
            : AppColors.whiteColor.withValues(alpha: 0.85),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (imageUrl.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.vertical(top: Radius.circular(10.r)),
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                height: 152.h,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(
                  height: 152.h,
                  color: Colors.grey[300],
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryColor,
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  height: 152.h,
                  color: Colors.grey[300],
                  child: Icon(Icons.image_not_supported, size: 50),
                ),
              ),
            )
          else
            Container(
              height: 152.h,
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.vertical(top: Radius.circular(10.r)),
              ),
              child: Center(
                child: Icon(
                  Icons.groups,
                  size: 60,
                  color: AppColors.primaryColor,
                ),
              ),
            ),
          Padding(
            padding: EdgeInsets.all(10.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: context.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                10.h.verticalSpace,
                Row(
                  children: [
                    Icon(Icons.group, size: 16, color: AppColors.svgIconColor),
                    10.w.horizontalSpace,
                    Text(
                      '${item.members} members',
                      style: context.textTheme.bodySmall,
                    ),
                  ],
                ),
                if (item.communityDescription.isNotEmpty) ...[
                  10.h.verticalSpace,
                  Text(
                    item.communityDescription,
                    style: context.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                10.h.verticalSpace,
                Row(
                  children: [
                    Expanded(
                      child: ButtonComponent(
                        StrConst.communityJoin.tr,
                        onBtnPressed: () {},
                      ),
                    ),
                    15.w.horizontalSpace,
                    Expanded(
                      child: OutlineButtonComponent(
                        btnText: StrConst.communityView.tr,
                        onBtnPressed: () {
                          Get.to(() => CommunityDetailScr(), arguments: item);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}