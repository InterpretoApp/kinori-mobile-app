import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/app_colors.dart';
import 'package:flutter_kinori/core/constants/url_const.dart';
import 'package:flutter_kinori/presentation/utils/loader_view.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_kinori/core/constants/string_constants.dart';
import 'package:flutter_kinori/presentation/utils/common_appbar.dart';
import 'package:get/get.dart';

import '../../core/routes/app_routes.dart';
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
                return Center(child: LottieLoader(isPrimary: true));
              }

              if (c.communities.isEmpty && !c.isLoading.value) {
                return Center(
                  child: Text(
                    StrConst.communityNoCommunitiesFound.tr,
                    style: context.textTheme.bodyMedium,
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: c.refreshCommunities,
                color: AppColors.primaryColor,
                child: ListView.separated(
                  controller: scrollController,
                  itemCount:
                      c.communities.length +
                      (c.isLoading.value && c.communities.isNotEmpty ? 1 : 0),
                  separatorBuilder: (_, __) => 15.h.verticalSpace,
                  itemBuilder: (context, index) {
                    if (c.isLoading.value && index == c.communities.length) {
                      return Center(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: LottieLoader(isPrimary: true),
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
    final CommunityCtrl ctrl = Get.find<CommunityCtrl>();
    final imageUrl = item.image.startsWith('http')
        ? item.image
        : item.image.isNotEmpty
        ? '${UrlConst.imageBaseUrl}${item.image}'
        : '';

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.r),
        color: AppColors.listCardColor,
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
                  color: AppColors.greyColor.withValues(alpha: 0.3),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryColor,
                    ),
                  ),
                ),
                errorWidget: (context, url, error) => Container(
                  height: 152.h,
                  color: AppColors.greyColor.withValues(alpha: 0.3),
                  child: Icon(
                    Icons.image_not_supported,
                    size: 50,
                    color: AppColors.svgIconColor,
                  ),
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
                    Icon(Icons.group, size: 16.r, color: AppColors.svgIconColor),
                    10.horizontalSpace,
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
                    if (!item.isAlreadyMember) ...[
                      Expanded(
                        child: Obx(
                          () => ButtonComponent(
                            StrConst.communityJoin.tr,
                            onBtnPressed:
                                ctrl.joiningCommunityId.value ==
                                    item.communityId
                                ? null
                                : () => ctrl.joinCommunity(item.communityId),
                          ),
                        ),
                      ),
                      15.w.horizontalSpace,
                    ],
                    Expanded(
                      child: OutlineButtonComponent(
                        btnText: StrConst.communityView.tr,
                        onBtnPressed: () {
                          Get.toNamed(
                            AppRoutes.communityDetailScr,
                            arguments: item,
                          )?.then((value) {
                            ctrl.refreshCommunities();
                          });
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
