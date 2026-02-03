import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/string_constants.dart';
import 'package:flutter_kinori/presentation/profile/pages/notification_settings/notification_setting_ctrl.dart';
import 'package:flutter_kinori/presentation/utils/app_switch.dart';
import 'package:flutter_kinori/presentation/utils/common_appbar.dart';
import 'package:flutter_kinori/presentation/utils/main_scaffold.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../utils/loader_view.dart';

class NotificationSettingsScr extends StatelessWidget {
  NotificationSettingsScr({super.key});

  final NotificationSettingCtrl c = Get.find<NotificationSettingCtrl>();

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      appBar: CommonScreenAppBar(title: StrConst.notificationSettingsTitle.tr),
      body: Obx(() {
        if (c.isLoading.value) {
          return Center(child: LottieLoader(isPrimary: true));
        }

        return Column(
          children: [
            Obx(() => SettingTileView(
              title: StrConst.groupUpdates.tr,
              value: c.groupUpdates.value,
              onChanged: c.onGroupUpdatesChanged,
            )),
            Obx(() => SettingTileView(
              title: StrConst.messagesChatAlerts.tr,
              value: c.messagesChatAlerts.value,
              onChanged: c.onMessagesChatAlertsChanged,
            )),
            Obx(() => SettingTileView(
              title: StrConst.appAnnouncements.tr,
              value: c.appAnnouncements.value,
              onChanged: c.onAppAnnouncementsChanged,
            )),
          ],
        ).paddingAll(20);
      }),
    );
  }
}

class SettingTileView extends StatelessWidget {
  final String title;
  final bool value;
  final Function(bool) onChanged;

  const SettingTileView({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 10.h),
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        color: AppColors.listCardColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: context.textTheme.labelLarge,
            ),
          ),
          AppSwitch(
            value: value,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}