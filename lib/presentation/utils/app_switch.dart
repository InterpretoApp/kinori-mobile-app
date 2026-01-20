import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/constants/app_colors.dart';

class AppSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const AppSwitch({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scale: 0.8,
      child: Switch(
        value: value,
        padding: EdgeInsets.zero,
        inactiveTrackColor: Get.isDarkMode
            ? AppColors.warmColor.withValues(alpha: 0.2)
            : AppColors.secondaryColor.withValues(alpha: 0.2),
        inactiveThumbColor: Get.isDarkMode
            ? AppColors.warmColor
            : AppColors.secondaryColor,
        activeTrackColor: AppColors.primaryColor,
        activeThumbColor: AppColors.warmColor,
        trackOutlineColor: WidgetStatePropertyAll(
          value
              ? AppColors.primaryColor.withValues(alpha: 0.5)
              : AppColors.whiteColor.withValues(alpha: 0.5),
        ),
        trackOutlineWidth: const WidgetStatePropertyAll(0.5),
        onChanged: onChanged,
      ),
    );
  }
}
