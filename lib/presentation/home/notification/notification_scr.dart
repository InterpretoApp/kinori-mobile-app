import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/string_constants.dart';
import 'package:flutter_kinori/data/irepository/home_impl.dart';
import 'package:flutter_kinori/domain/repositories/home_repo.dart';
import 'package:flutter_kinori/presentation/utils/common_appbar.dart';
import 'package:flutter_kinori/presentation/utils/common_list_card.dart';
import 'package:flutter_kinori/presentation/utils/main_scaffold.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../utils/date_time_helper.dart';
import '../../utils/loader_view.dart';
import '../../utils/svg_icon_component.dart';
import 'notification_ctrl.dart';

class NotificationScr extends StatelessWidget {
  NotificationScr({super.key});


  final NotificationCtrl c = Get.put(NotificationCtrl(HomeImpl()));
  final ScrollController _scrollController = ScrollController();

  @override
  Widget build(BuildContext context) {
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        if (c.hasMore.value && !c.isLoadingMore.value) {
          c.loadMore();
        }
      }
    });

    return MainScaffold(
      appBar: CommonScreenAppBar(title: StrConst.notificationTitle.tr),
      body: Obx(() {
        if (c.isLoading.value) {
          return Center(child: LottieLoader(isPrimary: true));
        }

        if (c.notifications.isEmpty) {
          return Center(
            child: Text(
              StrConst.notificationNoNotifications.tr,
              style: context.textTheme.bodyMedium,
            ),
          );
        }

        final grouped = c.groupedNotifications();

        return RefreshIndicator(
          onRefresh: c.refresh,
          child: ListView(
            controller: _scrollController,
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 15.h),
            children: [
              ...grouped.entries.map((entry) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DateDivider(title: entry.key),
                    20.h.verticalSpace,
                    ...entry.value.map(
                          (n) => NotificationTile(
                        title: n.title,
                        body: n.message,
                        time: DateTimeHelper.formatTime(
                          n.createdAt.toIso8601String(),
                        ),
                      ),
                    ),
                  ],
                );
              }),
              /*if (c.isLoadingMore.value)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 20.h),
                  child: Center(child: LottieLoader(isPrimary: true)),
                ),
              if (!c.hasMore.value && c.notifications.isNotEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 20.h),
                  child: Center(
                    child: Text(
                      StrConst.notificationNoMoreNotifications.tr,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: AppColors.subtitleColor,
                      ),
                    ),
                  ),
                ),*/
            ],
          ),
        );
      }),
    );
  }
}

class NotificationTile extends StatelessWidget {
  final String title;
  final String body;
  final String time;

  const NotificationTile({
    super.key,
    required this.title,
    required this.body,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return CommonListCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: context.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                time,
                style: context.textTheme.titleSmall?.copyWith(
                  color: Get.isDarkMode
                      ? AppColors.warmColor.withValues(alpha: 0.8)
                      : AppColors.secondaryColor.withValues(alpha: 0.8),
                  fontSize: 10,
                ),
              ),
            ],
          ),
          8.h.verticalSpace,
          Text(
            body,
            style: context.textTheme.bodySmall?.copyWith(
              color: AppColors.subtitleColor,
            ),
          ),
        ],
      ),
    );
  }
}

class DateDivider extends StatelessWidget {
  final String title;

  const DateDivider({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final color = Get.isDarkMode ? AppColors.warmColor : AppColors.primaryColor;

    return Row(
      children: [
        Expanded(
          child: SvgIconComponent(
            icon: AppAssets.dividerLeftIcon,
            color: color,
          ),
        ),
        8.w.horizontalSpace,
        Text(
          title,
          style: context.textTheme.bodySmall?.copyWith(
            color: color,
            fontWeight: FontWeight.w500,
          ),
        ),
        8.w.horizontalSpace,
        Expanded(
          child: SvgIconComponent(
            icon: AppAssets.dividerRightIcon,
            color: color,
          ),
        ),
      ],
    );
  }
}