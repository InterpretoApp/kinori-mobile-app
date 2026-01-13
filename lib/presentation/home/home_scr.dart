import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/string_constants.dart';
import 'package:flutter_kinori/core/routes/app_routes.dart';
import 'package:flutter_kinori/core/services/init_service.dart';
import 'package:flutter_kinori/presentation/utils/common_chip.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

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
      body: SafeArea(
        child: Obx(() {
          final isMapView = c.viewType.value == 1;
          return Column(
            children: [
              // TOP BAR (hide in map view)
              if (!isMapView) ...[TopBar().paddingSymmetric(horizontal: 20), 15.h.verticalSpace],

              // FILTER CHIPS (hide in map view)
              if (!isMapView) ...[
                FilterChips(
                  options: [
                    StrConst.homeSameCity.tr,
                    StrConst.homeSameState.tr,
                    StrConst.homeSameCountry.tr,
                    StrConst.homeNew.tr,
                  ],
                  selectedIndex: c.selectedFilter.value,
                  onChanged: (index) => c.selectedFilter.value = index,
                ).paddingSymmetric(horizontal: 20),
                15.h.verticalSpace,
              ],

              // TABS (ALWAYS visible)
              ViewTabs().paddingSymmetric(horizontal: 20),
              10.h.verticalSpace,

              // CONTENT
              Expanded(
                child: PageView(
                  controller: c.pageController,
                  onPageChanged: c.onPageChanged,
                  physics: const NeverScrollableScrollPhysics(),
                  children:  [ListViewContent().paddingSymmetric(horizontal: 20), MapViewContent().paddingSymmetric(horizontal: 10)],
                ),
              ),
            ],
          ).paddingSymmetric(vertical: 10);
        }),
      ),
    );
  }
}

class TopBar extends StatelessWidget {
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
          onTap: () {
            Get.toNamed(AppRoutes.notificationScr);
          },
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
                        StrConst.homeListView.tr,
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
                        StrConst.homeMapView.tr,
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
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Image.asset(
            Get.isDarkMode
                ? AppAssets.cardShadowDarkImg
                : AppAssets.cardShadowLightImg,
            fit: BoxFit.cover,
          ),
          Container(
            margin: EdgeInsets.only(top: 15.h, left: 10.w, right: 10.w),
            padding: EdgeInsets.all(15.w),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Get.isDarkMode
                  ? AppColors.warmColor
                  : Colors.white.withValues(alpha: 0.95),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _UserImageSection(),
                15.h.verticalSpace,
                _ActionButtons(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _UserImageSection extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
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
              borderRadius: BorderRadius.circular(10),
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
        Positioned(top: 10, right: 10, child: _VerifiedBadge()),
        Positioned(left: 10, bottom: 10, right: 10, child: _UserInfo()),
      ],
    );
  }
}

class _VerifiedBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: AppColors.primaryColor,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Text(
        StrConst.homeVerifiedOrigin.tr,
        style: context.textTheme.titleSmall?.copyWith(
          color: AppColors.whiteColor,
          fontSize: 12.sp,
        ),
      ),
    );
  }
}

class _UserInfo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Name + Age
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

        // Distance
        Text(
          '3 ${StrConst.homeDistanceKmAway.tr}',
          style: context.textTheme.titleSmall?.copyWith(
            color: AppColors.whiteColor,
            fontSize: 12.sp,
          ),
        ),

        4.h.verticalSpace,

        // Location (Rich text)
        RichText(
          text: TextSpan(
            text: '${StrConst.homeFromLocation.tr} ',
            style: context.textTheme.titleSmall?.copyWith(
              color: AppColors.whiteColor,
              fontSize: 12.sp,
            ),
            children: [
              TextSpan(
                text: 'Lagos',
                style: context.textTheme.titleSmall?.copyWith(
                  color: AppColors.primaryColor,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              TextSpan(
                text: ', ${StrConst.homeNowInLocation.tr} ',
                style: context.textTheme.titleSmall?.copyWith(
                  color: AppColors.whiteColor,
                  fontSize: 12.sp,
                ),
              ),
              TextSpan(
                text: 'Toronto',
                style: context.textTheme.titleSmall?.copyWith(
                  color: AppColors.primaryColor,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActionButtons extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          height: 45,
          width: 45,
          padding: EdgeInsets.all(15.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.primaryColor),
          ),
          child: SvgIconComponent(
            icon: AppAssets.closeIcon,
            color: AppColors.primaryColor,
            height: 15.h,
            width: 15.w,
          ),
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
                StrConst.homeSayHi.tr,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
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
    final HomeCtrl c = Get.put(HomeCtrl());

    return Column(
      children: [
        /// 🔹 Top text overlay
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    StrConst.homeAroundMe.tr,
                    style: context.textTheme.headlineMedium,
                  ),
                  4.h.verticalSpace,
                  Text(
                    StrConst.homeAroundMeDesc.tr,
                    style: context.textTheme.titleSmall?.copyWith(
                      color: AppColors.subtitleColor,
                    ),
                  ),
                ],
              ),
            ),
            SvgIconComponent(
              icon: AppAssets.filterIcon,
              height: 25,
              width: 25,
              color: AppColors.svgIconColor,
            ),
          ],
        ).paddingSymmetric(horizontal: 10.w),
        15.h.verticalSpace,
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Stack(
              children: [
                ///Google Map
                Obx(() {
                  return GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: c.currentLatLng.value,
                      zoom: 13,
                    ),
                    style: Get.isDarkMode ? app.mapStyleDark : app.mapStyle,
                    myLocationEnabled: false,
                    myLocationButtonEnabled: false,
                    zoomControlsEnabled: false,
                    mapToolbarEnabled: false,
                    markers: c.markers,
                    onMapCreated: c.onMapCreated,
                    onTap: (_) {
                      c.hideUserCard();
                    },
                  );
                }),

                /// Loading overlay
                Obx(() {
                  if (!c.isMapLoading.value) return const SizedBox.shrink();
                  return Container(
                    color: Colors.black.withOpacity(0.2),
                    child: const Center(child: CircularProgressIndicator()),
                  );
                }),

                /// Recenter button
                Positioned(
                  bottom: 20.h,
                  right: 20.w,
                  child: GestureDetector(
                    onTap: c.recenter,
                    child: Container(
                      padding: EdgeInsets.all(8.r),
                      decoration: BoxDecoration(
                        color: AppColors.primaryColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: SvgIconComponent(
                        icon: AppAssets.currentLocationIcon,
                        color: AppColors.whiteColor,
                        height: 18,
                        width: 18,
                      ),
                    ),
                  ),
                ),

                /// Bottom user card
                Obx(() {
                  if (!c.showUserCard.value || c.selectedUser.value == null) {
                    return const SizedBox.shrink();
                  }

                  final user = c.selectedUser.value!;

                  return Positioned(
                    left: 10,
                    right: 10,
                    bottom: 10,
                    child: AnimatedSlide(
                      duration: const Duration(milliseconds: 250),
                      offset: Offset.zero,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(
                            sigmaX: 5, // 👈 blur strength X
                            sigmaY: 5, // 👈 blur strength Y
                          ),
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 15.h),
                            decoration: BoxDecoration(
                              color: Get.isDarkMode
                                  ? Colors.white.withValues(alpha: 0.1)
                                  : Colors.white.withValues(alpha: 0.9),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.12),
                                  blurRadius: 10,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 22,
                                      backgroundImage:
                                      CachedNetworkImageProvider(user.image),
                                    ),
                                    15.w.horizontalSpace,
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${user.name}, ${user.age}',
                                            style: context.textTheme.headlineSmall,
                                          ),
                                          4.h.verticalSpace,
                                          Text(
                                            '${StrConst.homeFromLocation.tr} Delhi, '
                                                '${StrConst.homeNowInLocation.tr} London',
                                            style: context.textTheme.titleSmall?.copyWith(
                                              fontSize: 10,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      '3 ${StrConst.homeDistanceKmAway.tr}',
                                      style: context.textTheme.titleSmall?.copyWith(
                                        fontSize: 10,
                                      ),
                                    ),
                                  ],
                                ),
                                15.h.verticalSpace,
                                _ActionButtons(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );

                })

              ],
            ),
          ),
        ),
      ],
    );
  }
}
