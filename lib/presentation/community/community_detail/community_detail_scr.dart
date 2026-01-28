import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/app_colors.dart';
import 'package:flutter_kinori/presentation/utils/main_scaffold.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/constants/string_constants.dart';
import '../../utils/button_component.dart';
import '../../utils/common_list_card.dart';
import 'community_detail_ctrl.dart';

class CommunityDetailScr extends StatelessWidget {
  CommunityDetailScr({super.key});

  final c = Get.put(CommunityDetailCtrl());

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Banner
                  Stack(
                    children: [
                      CachedNetworkImage(
                        imageUrl: c.community.image,
                        height: 290.h,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),

                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.9),
                                Colors.black.withValues(alpha: 0.2),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),

                      Positioned(
                        top: 40.h,
                        left: 16.w,
                        child: CommonBackButton()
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
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            10.h.verticalSpace,
                            Text(
                              c.community.description!,
                              style: context.textTheme.labelMedium?.copyWith(
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  20.h.verticalSpace,

                  /// About
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          StrConst.communityAboutThisGroup.tr,
                          style: context.textTheme.headlineMedium?.copyWith(fontSize: 18),
                        ),
                        10.h.verticalSpace,
                        Text(
                          'This is a community for passionate hikers who love to explore nature’s beauty on weekends. We organize weekly treks, share tips, and build lasting friendships. All skill levels are welcome!',
                          style: context.textTheme.bodyMedium?.copyWith(color: AppColors.subtitleColor),
                        ),

                        15.h.verticalSpace,

                        /// Admins
                        Text(
                          StrConst.communityAdmins.tr,
                          style: context.textTheme.headlineMedium?.copyWith(fontSize: 18),
                        ),
                        10.h.verticalSpace,
                        Row(
                          children: c.admins
                              .map(
                                (img) => Padding(
                              padding: EdgeInsets.only(right: 10.w),
                              child: CircleAvatar(
                                radius: 20.r,
                                backgroundImage:
                                CachedNetworkImageProvider(img),
                              ),
                            ),
                          )
                              .toList(),
                        ),

                        15.h.verticalSpace,

                        /// Total Members
                        Text(
                          '${StrConst.communityTotalMembers.tr} (${c.members.length})',
                          style: context.textTheme.headlineMedium?.copyWith(fontSize: 18),
                        ),
                        10.h.verticalSpace,

                        Column(
                          children: c.members.map((m) {
                            return CommonListCard(
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 22.r,
                                    backgroundImage:
                                    CachedNetworkImageProvider(m.image),
                                  ),
                                  12.w.horizontalSpace,
                                  Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        m.name,
                                        style: context.textTheme.headlineSmall
                                            ?.copyWith(
                                          fontSize: 16
                                        ),
                                      ),
                                      Text(
                                        m.location,
                                        style:
                                        context.textTheme.labelMedium?.copyWith(color: AppColors.subtitleColor),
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

          /// Join Button
          ButtonComponent(
            StrConst.communityJoinGroup.tr,
            onBtnPressed: () {},
          ).paddingAll(20),
        ],
      ),
    );
  }
}
