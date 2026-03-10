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
import '../../utils/loader_view.dart';
import '../../utils/svg_icon_component.dart';
import 'notification_ctrl.dart';

class NotificationScr extends StatefulWidget {
  const NotificationScr({super.key});

  @override
  State<NotificationScr> createState() => _NotificationScrState();
}

class _NotificationScrState extends State<NotificationScr> {
  final NotificationCtrl c = Get.find<NotificationCtrl>();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      c.loadNotificationsOnScreenOpen();
      c.markAllAsReadOnEnter();
    });

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        if (c.hasMore.value && !c.isLoadingMore.value) {
          c.loadMore();
        }
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      appBar: CommonScreenAppBar(
        title: StrConst.notificationTitle.tr,
      ),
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
                        notification: n,
                        onDelete: () => c.deleteNotification(n.id),
                      ),
                    ),
                  ],
                );
              }),
              if (c.isLoadingMore.value)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  child: Center(
                    child: SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.primaryColor,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }
}

class NotificationTile extends StatelessWidget {
  final dynamic notification;
  final VoidCallback onDelete;

  const NotificationTile({
    super.key,
    required this.notification,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: Key(notification.id.toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: 20.w),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          Icons.delete_outline,
          color: Colors.white,
          size: 24,
        ),
      ),
      onDismissed: (direction) => onDelete(),
      child: CommonListCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (notification.status == 0)
                  Container(
                    width: 8,
                    height: 8,
                    margin: EdgeInsets.only(right: 8.w),
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                Expanded(
                  child: Text(
                    notification.title,
                    style: context.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  DateTimeHelper.formatTime(notification.createdAt),
                  style: context.textTheme.titleSmall?.copyWith(
                    color: Get.isDarkMode
                        ? AppColors.warmColor.withValues(alpha: 0.8)
                        : AppColors.secondaryColor.withValues(alpha: 0.8),
                    fontSize: 10.sp,
                  ),
                ),
              ],
            ),
            8.h.verticalSpace,
            Text(
              notification.message,
              style: context.textTheme.bodySmall?.copyWith(
                color: AppColors.subtitleColor,
              ),
            ),
          ],
        ),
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