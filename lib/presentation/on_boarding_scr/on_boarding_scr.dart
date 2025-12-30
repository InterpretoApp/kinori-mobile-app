import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/app_assets.dart';
import 'package:flutter_kinori/presentation/utils/svg_icon_component.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_kinori/presentation/on_boarding_scr/on_boarding_ctrl.dart';
import 'package:flutter_kinori/core/constants/app_colors.dart';

class OnBoardingScr extends StatelessWidget {
  OnBoardingScr({super.key});

  final OnBoardingCtrl c = Get.find<OnBoardingCtrl>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          /// Page View
          PageView.builder(
            controller: c.pageController,
            itemCount: c.pages.length,
            onPageChanged: c.onPageChanged,
            itemBuilder: (context, index) {
              final item = c.pages[index];

              return Container(
                decoration: BoxDecoration(
                  image: DecorationImage(
                    image: AssetImage(item.image),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 40.h,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.black,
                        Colors.black.withValues(alpha: 0.2),
                        Colors.transparent,
                        Colors.transparent,
                      ],
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      /// Title (Rich Text)
                      RichText(
                        text: TextSpan(
                          style: context.textTheme.displayLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                          children: item.titleSpans,
                        ),
                      ),

                      SizedBox(height: 12.h),

                      /// Description
                      Text(
                        item.description,
                        style: context.textTheme.titleLarge?.copyWith(
                          color: AppColors.whiteColor,
                        ),
                      ),

                      SizedBox(height: 50.h),
                    ],
                  ),
                ),
              );
            },
          ),

          /// Skip Button
          Positioned(
            bottom: 15.h,
            left: 3.w,
            child: Obx(() {
              if (c.currentIndex.value == c.pages.length - 1) {
                return const SizedBox.shrink();
              }
              return TextButton(
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                onPressed: c.onSkip,
                child: Text(
                  "Skip",
                  style: context.textTheme.labelMedium?.copyWith(
                    color: Colors.white,
                  ),
                ),
              );
            }),
          ),

          /// Forward Arrow Button
          Positioned(
            bottom: 15.h,
            right: 20.w,
            child: GestureDetector(
              onTap: c.onNext,
              child: Container(
                padding: EdgeInsets.all(0.3.w),
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [AppColors.primaryColor, AppColors.primaryLight],
                    begin: Alignment.bottomLeft,
                    end: Alignment.topRight,
                  ),
                ),
                child: Container(
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(
                    color: AppColors.blackColor,
                    shape: BoxShape.circle,
                  ),
                  child: Container(
                    padding: EdgeInsets.all(12.w),
                    width: 42.w,
                    height: 42.w,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primaryColor,
                          AppColors.primaryLight,
                        ],
                        begin: Alignment.bottomLeft,
                        end: Alignment.topRight,
                      ),
                    ),
                    child: SvgIconComponent(
                      icon: AppAssets.arrowForwardIcon,
                      height: 15,
                      width: 15,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
