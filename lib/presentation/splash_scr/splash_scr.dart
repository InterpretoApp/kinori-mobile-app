import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/app_colors.dart';
import 'package:flutter_kinori/core/theme/app_themes.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:flutter_kinori/core/constants/app_assets.dart';
import 'package:flutter_kinori/presentation/splash_scr/splash_ctrl.dart';
import 'package:flutter_kinori/presentation/utils/main_scaffold.dart';

import '../../core/services/init_service.dart';

class SplashScr extends StatelessWidget {
  SplashScr({super.key});

  final SplashCtrl c = Get.find<SplashCtrl>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(
              app.isDarkMode()
                  ? AppAssets.splashBgDarkImg
                  : AppAssets.splashBgLightImg,
            ),
            fit: BoxFit.cover,
          ),
        ),
        child: Center(
          child: AnimatedBuilder(
            animation: c.animationController,
            builder: (context, child) {
              return Transform.scale(
                scale: c.scaleAnimation.value,
                child: child,
              );
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                /// Logo
                Image.asset(
                  app.isDarkMode()
                      ? AppAssets.appNameLogoDarkImg
                      : AppAssets.appNameLogoImg,
                  height: 100.h,
                  width: 260.w,
                  fit: BoxFit.contain,
                ),

                /// Slogan
                Text(
                  'Connect with familiarity',
                  style: context.textTheme.titleMedium?.copyWith(
                    color: AppColors.subtitleColor
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

