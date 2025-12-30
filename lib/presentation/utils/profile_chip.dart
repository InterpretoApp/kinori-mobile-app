import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/init_service.dart';
import 'button_component.dart';

class ProfileChip extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const ProfileChip({
    super.key,
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: EdgeInsets.only(
              top: 5.h,
              left: 15.w,
              right: 15.w,
              bottom: 5.h,
            ),
            decoration: BoxDecoration(
              gradient: app.isDarkMode()
                  ? LinearGradient(
                colors: [AppColors.primary2, AppColors.primary3],
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
              )
                  : LinearGradient(
                colors: [AppColors.primaryColor, AppColors.primaryOrange],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
              color: !app.isDarkMode()
                  ? AppColors.primaryColor.withValues(alpha: 0.2)
                  : null,
              borderRadius: BorderRadius.circular(30),
              border: isSelected
                  ? Border.all(color: AppColors.primaryColor)
                  : Border.all(color: Colors.transparent),
            ),
            child: Text(
              title,
              style: context.textTheme.titleSmall?.copyWith(
                fontSize: 12,
                color: AppColors.secondaryColor,
              ),
            ),
          ),

          /// Inner Shadow Overlay
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: InnerEdgeSpreadShadowPainter(
                  radius: 20,
                  spread: 3,
                  color: AppColors.primaryColor.withValues(alpha: 0.1),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}