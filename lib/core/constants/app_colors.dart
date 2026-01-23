import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// This is static color define for the application as theme-wise.

class AppColors {
  static const Color primaryColor = Color(0xFFE07A5F);
  static const Color primaryLight = Color(0xFFFEAD97);
  static const Color primaryDark = Color(0xFF511B0C);
  static const Color secondaryColor = Color(0xFF2F3E46);
  static const Color warmColor = Color(0xFFF5F1E6);
  static const Color infoColor = Color(0xFFFFC145);

  static const Color primary1 = Color(0xFFFAE4B7);
  static const Color primary2 = Color(0xFFFFF3DB);
  static const Color primary3 = Color(0xFFF6CABF);
  static const Color primaryOrange = Color(0xFFF49E52);
  static const Color greenColor = Color(0xFF4ADE80);

  static const Color blackColor = Color(0xFF000000);
  static const Color whiteColor = Color(0xFFFFFFFF);
  static const Color greyColor = Colors.grey;
  static const Color transparentColor = Colors.transparent;
  static const Color dangerColor = Color(0xfffb575c);
  static const Color successColor = Colors.green;

  static Color get subtitleColor =>
      Get.isDarkMode
          ? warmColor.withValues(alpha: 0.6)
          : secondaryColor.withValues(alpha: 0.6);

  static Color get svgIconColor =>
      Get.isDarkMode
          ? whiteColor.withValues(alpha: 0.7)
          : blackColor.withValues(alpha: 0.7);

  static Color get hintColor =>
      Get.isDarkMode
          ? whiteColor.withValues(alpha: 0.7)
          : blackColor.withValues(alpha: 0.7);

  static Color get dialogBgColor =>
      Get.isDarkMode ? secondaryColor : whiteColor;

  static Color get borderColor =>
      Get.isDarkMode ? warmColor : secondaryColor;

  static Color get dividerColor =>
      Get.isDarkMode
          ? warmColor
          : secondaryColor.withValues(alpha: 0.8);

  static Color get svgIconForegroundColor =>
      Get.isDarkMode
          ? primaryColor
          : warmColor;

  static Color get listCardColor =>
      Get.isDarkMode
          ? AppColors.whiteColor.withValues(alpha: 0.1)
          : AppColors.whiteColor.withValues(alpha: 0.5);
}
