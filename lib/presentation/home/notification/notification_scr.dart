import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/string_constants.dart';
import 'package:flutter_kinori/presentation/utils/common_appbar.dart';
import 'package:flutter_kinori/presentation/utils/common_list_card.dart';
import 'package:flutter_kinori/presentation/utils/main_scaffold.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../utils/date_time_helper.dart';
import '../../utils/svg_icon_component.dart';
import 'notification_ctrl.dart';

class NotificationScr extends StatelessWidget {
  NotificationScr({super.key});

  final NotificationCtrl c = Get.put(NotificationCtrl());

  @override
  Widget build(BuildContext context) {
    final grouped = c.groupedNotifications();

    return MainScaffold(
      appBar: CommonScreenAppBar(title: StrConst.notificationTitle.tr),
      body: ListView(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 15.h),
        children: grouped.entries.map((entry) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DateDivider(title: entry.key),
              20.h.verticalSpace,
              ...entry.value.map(
                (n) => NotificationTile(
                  title: n['title'],
                  body: n['body'],
                  time: DateTimeHelper.formatTime(n['created_at']),
                ),
              ),
            ],
          );
        }).toList(),
      ),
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
    final color = Get.isDarkMode
        ? AppColors.warmColor
        : AppColors.primaryColor;

    return Row(
      children: [
        /// LEFT DIVIDER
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

        /// RIGHT DIVIDER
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

