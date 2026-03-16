import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/app_colors.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

class ChatDateDivider extends StatelessWidget {
  final String dateText;

  const ChatDateDivider({super.key, required this.dateText});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 12),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: Get.isDarkMode
              ? AppColors.secondaryColor.withValues(alpha: 0.6)
              : Color(0xFFFFF5E6),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          dateText,
          style: context.textTheme.labelSmall?.copyWith(
            color: Get.isDarkMode
                ? AppColors.warmColor.withValues(alpha: 0.8)
                : AppColors.secondaryColor.withValues(alpha: 0.7),
            fontWeight: FontWeight.w500,
            fontSize: 12.sp,
          ),
        ),
      ),
    );
  }
}