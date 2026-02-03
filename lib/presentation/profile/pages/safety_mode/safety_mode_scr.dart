import 'package:flutter/material.dart';
import 'package:flutter_kinori/presentation/profile/pages/safety_mode/safety_mode_ctrl.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/string_constants.dart';
import '../../../utils/app_switch.dart';
import '../../../utils/common_appbar.dart';
import '../../../utils/loader_view.dart';
import '../../../utils/main_scaffold.dart';

class SafetyModeScr extends StatelessWidget {
  SafetyModeScr({super.key});

  final SafetyModeCtrl c = Get.find<SafetyModeCtrl>();

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      appBar: CommonScreenAppBar(title: StrConst.safetyModeTitle.tr),
      body: Obx(() {
        if (c.isLoading.value) {
          return Center(child: LottieLoader(isPrimary: true));
        }

        return Column(
          children: [
            Obx(() => TileView(
              title: StrConst.hideDistance.tr,
              value: c.hideDistance.value,
              onChanged: c.onHideDistanceChanged,
            )),
            Obx(() => TileView(
              title: StrConst.hideExactLocation.tr,
              value: c.hideExactLocation.value,
              onChanged: c.onHideExactLocationChanged,
            )),
            Obx(() => TileView(
              title: StrConst.onlyShowApproximateArea.tr,
              value: c.showApproximateArea.value,
              onChanged: c.onShowApproximateAreaChanged,
            )),
          ],
        ).paddingAll(20);
      }),
    );
  }
}

class TileView extends StatelessWidget {
  final String title;
  final bool value;
  final Function(bool) onChanged;

  const TileView({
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