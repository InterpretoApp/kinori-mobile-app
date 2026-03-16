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
              top: 4.h,
              bottom: 4.h,
              left: 15.w,
              right: 15.w,
            ),
            decoration: BoxDecoration(
              gradient: Get.isDarkMode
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
              color: !Get.isDarkMode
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
                fontSize: 12.sp,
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

class MapChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final double verticalPadding;
  final double horizontalPadding;

  const MapChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.verticalPadding = 4,
    this.horizontalPadding = 14,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        children: [
          AnimatedContainer(
           // height: 26.h,
            duration: const Duration(milliseconds: 200),
         // alignment: Alignment.center,
            padding: EdgeInsets.only(
              top: 4.h,
              bottom: 4.h,
              left: 15.w,
              right: 15.w,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected
                    ? AppColors.primaryColor
                    : Get.isDarkMode
                    ? AppColors.warmColor
                    : AppColors.secondaryColor.withValues(alpha: 0.5),
              ),
              color: isSelected
                  ? AppColors.primaryColor.withValues(alpha: 0.15)
                  : Colors.transparent,
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: isSelected
                    ? Get.isDarkMode
                    ? AppColors.warmColor
                    : AppColors.secondaryColor
                    : Get.isDarkMode
                    ? AppColors.warmColor
                    : AppColors.secondaryColor.withValues(alpha: 0.7),
              ),
            ),
          ),

          /// Inner shadow (same as your profile chip)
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

class OriginChip extends StatelessWidget {
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const OriginChip({
    super.key,
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
       // height: 26.h,
        duration: const Duration(milliseconds: 200),
        alignment: Alignment.center,
        padding: EdgeInsets.only(
          top: 4.h,
          bottom: 4.h,
          left: 15.w,
          right: 15.w,
        ),
       // alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryColor.withValues(alpha: 0.2)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
          border: isSelected
              ? Border.all(
            color: Get.isDarkMode
                ? AppColors.primaryColor
                : Colors.transparent,
          )
              : Border.all(
            color: Get.isDarkMode
                ? AppColors.warmColor
                : AppColors.secondaryColor.withValues(alpha: 0.5),
            width: 0.5,
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
           // height: 1,
            color: isSelected
                ? Get.isDarkMode
                ? AppColors.warmColor
                : AppColors.secondaryColor
                : Get.isDarkMode
                ? AppColors.warmColor
                : AppColors.secondaryColor.withValues(alpha: 0.7),
          ),
        ),
      ),
    );
  }
}

