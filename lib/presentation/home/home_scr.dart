import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/services/init_service.dart';
import 'package:flutter_kinori/presentation/utils/common_chip.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_colors.dart';
import '../utils/main_scaffold.dart';
import '../utils/svg_icon_component.dart';
import 'home_ctrl.dart';

class HomeScr extends StatelessWidget {
  HomeScr({super.key});

  final HomeCtrl c = Get.find<HomeCtrl>();

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      body: Center(child:Text('Under development')),
      /*body: SafeArea(
        child: Column(
          children: [
            TopBar(),
            15.h.verticalSpace,
            Obx(() {
              return FilterChips(
                options: const [
                  'Same city',
                  'Same state',
                  'Same country',
                  'New',
                ],
                selectedIndex: c.selectedFilter.value,
                onChanged: (index) => c.selectedFilter.value = index,
              );
            }),
            15.h.verticalSpace,
            ViewTabs(),
            10.h.verticalSpace,
            Expanded(
              child: PageView(
                controller: c.pageController,
                onPageChanged: c.onPageChanged,
                physics: NeverScrollableScrollPhysics(),
                children: const [ListViewContent(), MapViewContent()],
              ),
            ),
          ],
        ).paddingSymmetric(horizontal: 20, vertical: 20),
      ),*/
    );
  }
}

/*class TopBar extends StatelessWidget {
  const TopBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Image.asset(
          Get.isDarkMode
              ? AppAssets.appNameLogoDarkImg
              : AppAssets.appNameLogoImg,
          height: 32.h,
        ),
        GestureDetector(
          onTap: () {},
          child: Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.light
                  ? AppColors.primaryColor
                  : AppColors.warmColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: SvgIconComponent(
              icon: AppAssets.notificationBellIcon,
              color: AppColors.svgIconForegroundColor,
              height: 18,
              width: 18,
            ),
          ),
        ),
      ],
    );
  }
}

class FilterChips extends StatelessWidget {
  final List<String> options;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const FilterChips({
    super.key,
    required this.options,
    required this.selectedIndex,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 26.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        separatorBuilder: (context, index) => 8.w.horizontalSpace,
        itemCount: options.length,
        itemBuilder: (context, index) {
          return MapChip(
            label: options[index],
            isSelected: selectedIndex == index,
            onTap: () => onChanged(index),
            verticalPadding: 4.h,
          );
        },
      ),
    );
  }
}

class ViewTabs extends StatelessWidget {
  ViewTabs({super.key});

  final HomeCtrl c = Get.find<HomeCtrl>();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Container(
        height: 44.h,
        // padding: EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Get.isDarkMode
              ? AppColors.whiteColor.withValues(alpha: 0.2)
              : AppColors.whiteColor.withValues(alpha: 0.7), // light background
          borderRadius: BorderRadius.circular(150),
        ),
        child: Stack(
          children: [
            AnimatedAlign(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              alignment: c.viewType.value == 0
                  ? Alignment.centerLeft
                  : Alignment.centerRight,
              child: Container(
                width: (Get.width - 40 - 8) / 2, // screen - padding - gap
                height: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.primaryColor,
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),

            // 🔹 Tabs text
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => c.changeView(0),
                    child: Center(
                      child: Text(
                        'List View',
                        style: context.textTheme.headlineMedium?.copyWith(
                          fontSize: 16,
                          fontWeight: c.viewType.value == 0
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: c.viewType.value == 0
                              ? AppColors.whiteColor
                              : Get.isDarkMode
                              ? AppColors.warmColor
                              : AppColors.blackColor.withValues(alpha: 0.6),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: () => c.changeView(1),
                    child: Center(
                      child: Text(
                        'Map View',
                        style: context.textTheme.headlineMedium?.copyWith(
                          fontSize: 16,
                          fontWeight: c.viewType.value == 1
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: c.viewType.value == 1
                              ? AppColors.whiteColor
                              : Get.isDarkMode
                              ? AppColors.warmColor
                              : AppColors.blackColor.withValues(alpha: 0.6),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}

class ListViewContent extends StatelessWidget {
  const ListViewContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Image.asset(
          Get.isDarkMode
              ? AppAssets.cardShadowDarkImg
              : AppAssets.cardShadowLightImg,
          // width: 300.w,
          fit: BoxFit.cover,
        ),
        Container(
          margin: EdgeInsets.only(top: 15.h, left: 10.w, right: 10.w),
          padding: EdgeInsets.only(
            top: 15.h,
            left: 15.w,
            right: 15.w,
            bottom: 15.h,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: Get.isDarkMode
                ? AppColors.warmColor
                : Colors.white.withValues(alpha: 0.95),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(10),
                    ),
                    child: CachedNetworkImage(
                      imageUrl:
                          "https://images.unsplash.com/photo-1529626455594-4ff0802cfb7e",
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Colors.black,
                            Colors.black.withValues(alpha: 0.2),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 10,
                    bottom: 10,
                    right: 10,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              '${app.userModel().fName}, ',
                              style: context.textTheme.headlineLarge?.copyWith(
                                color: AppColors.primaryColor,
                                fontSize: 24.sp,
                              ),
                            ),
                            Text(
                              app.userModel().age.toString(),
                              style: context.textTheme.headlineLarge?.copyWith(
                                color: AppColors.whiteColor,
                                fontSize: 24.sp,
                              ),
                            ),
                          ],
                        ),
                        4.h.verticalSpace,
                        Text(
                          "3 KM away",
                          style: context.textTheme.titleSmall?.copyWith(
                            color: AppColors.whiteColor,
                            fontSize: 12.sp,
                          ),
                        ),
                        4.h.verticalSpace,
                        RichText(
                          text: TextSpan(
                            text: 'From ',
                            style: context.textTheme.titleSmall?.copyWith(
                              color: AppColors.whiteColor,
                              fontSize: 12.sp,
                            ),
                            children: [
                              TextSpan(
                                text: 'Lagos ',
                                style: context.textTheme.titleSmall?.copyWith(
                                  color: AppColors.primaryColor,
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                                children: [
                                  TextSpan(
                                    text: ', Now in ',
                                    style: context.textTheme.titleSmall
                                        ?.copyWith(
                                      color: AppColors.whiteColor,
                                      fontSize: 12.sp,
                                    ),
                                  ),
                                  TextSpan(
                                    text: 'Toronto',
                                    style: context.textTheme.titleSmall
                                        ?.copyWith(
                                      color: AppColors.primaryColor,
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              15.h.verticalSpace,
              Row(
                children: [
                  Container(
                    height: 50,
                    width: 55,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.primaryColor),
                    ),
                    child: SvgIconComponent(icon: AppAssets.closeIcon, color: AppColors.primaryColor),
                  ),
                  15.w.horizontalSpace,
                  Expanded(
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: AppColors.primaryColor,
                      ),
                      child: Center(
                        child: Text(
                          "Say Hi",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class MapViewContent extends StatelessWidget {
  const MapViewContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text('Map View Content', style: context.textTheme.headlineMedium),
    );
  }
}*/
