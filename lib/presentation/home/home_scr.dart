import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:flutter_kinori/core/constants/string_constants.dart';
import 'package:flutter_kinori/core/constants/url_const.dart';
import 'package:flutter_kinori/core/routes/app_routes.dart';
import 'package:flutter_kinori/core/services/init_service.dart';
import 'package:flutter_kinori/data/models/home_feed_model.dart';
import 'package:flutter_kinori/presentation/utils/button_component.dart';
import 'package:flutter_kinori/presentation/utils/common_chip.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/map_user_model.dart';
import '../utils/loader_view.dart';
import '../utils/main_scaffold.dart';
import '../utils/svg_icon_component.dart';
import 'home_ctrl.dart';
import 'notification/notification_ctrl.dart';

import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:flutter_kinori/core/constants/string_constants.dart';
import 'package:flutter_kinori/core/constants/url_const.dart';
import 'package:flutter_kinori/core/routes/app_routes.dart';
import 'package:flutter_kinori/core/services/init_service.dart';
import 'package:flutter_kinori/data/models/home_feed_model.dart';
import 'package:flutter_kinori/presentation/utils/button_component.dart';
import 'package:flutter_kinori/presentation/utils/common_chip.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../core/constants/app_assets.dart';
import '../../core/constants/app_colors.dart';
import '../../data/models/map_user_model.dart';
import '../utils/loader_view.dart';
import '../utils/main_scaffold.dart';
import '../utils/svg_icon_component.dart';
import 'home_ctrl.dart';
import 'notification/notification_ctrl.dart';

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
              TopBar().paddingSymmetric(horizontal: 20),
              15.h.verticalSpace,
              FilterChips(
                options: c.filterOptions,
                selectedIndex: c.selectedFilter.value,
                onChanged: (index) {
                  c.onFilterChanged(index);
                },
              ).paddingSymmetric(horizontal: 20),
              15.h.verticalSpace,

              ViewTabs().paddingSymmetric(horizontal: 20),
              10.h.verticalSpace,

              Expanded(
                child: PageView(
                  controller: c.pageController,
                  onPageChanged: c.onPageChanged,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    ListViewContent().paddingSymmetric(horizontal: 20),
                    MapViewContent().paddingSymmetric(horizontal: 10),
                  ],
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
        Row(
          children: [
            GetX<NotificationCtrl>(
              builder: (notificationCtrl) {
                return GestureDetector(
                  onTap: () {
                    Get.toNamed(AppRoutes.notificationScr);
                  },
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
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
                      if (notificationCtrl.unreadCount.value > 0)
                        Positioned(
                          right: -4,
                          top: -4,
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: notificationCtrl.unreadCount.value > 9 ? 5 : 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            constraints: BoxConstraints(
                              minWidth: 18,
                              minHeight: 18,
                            ),
                            child: Center(
                              child: Text(
                                notificationCtrl.unreadCount.value > 99
                                    ? '99+'
                                    : notificationCtrl.unreadCount.value.toString(),
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  height: 1,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
            15.w.horizontalSpace,
            GestureDetector(
              onTap: () {
                Get.bottomSheet(
                  const FilterBottomSheet(),
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                );
              },
              child: SvgIconComponent(
                icon: AppAssets.filterIcon,
                height: 25,
                width: 25,
                color: AppColors.svgIconColor,
              ),
            ),
          ],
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
            verticalPadding: 3.5.h,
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
    final isRTL = Directionality.of(context) == TextDirection.rtl;

    return Obx(() {
      final isListView = c.viewType.value == 0;

      Alignment getAlignment() {
        if (isRTL) {
          return isListView ? Alignment.centerRight : Alignment.centerLeft;
        } else {
          return isListView ? Alignment.centerLeft : Alignment.centerRight;
        }
      }

      return Container(
        height: 44.h,
        decoration: BoxDecoration(
          color: Get.isDarkMode
              ? AppColors.whiteColor.withValues(alpha: 0.2)
              : AppColors.whiteColor.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(150),
        ),
        child: Stack(
          children: [
            AnimatedAlign(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              alignment: getAlignment(),
              child: Container(
                width: (Get.width - 40 - 8) / 2,
                height: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.primaryColor,
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(150),
                    onTap: () => c.changeView(0),
                    child: SizedBox.expand(
                      child: Center(
                        child: Text(
                          StrConst.homeListView.tr,
                          style: context.textTheme.headlineMedium?.copyWith(
                            fontSize: 16,
                            fontWeight: isListView
                                ? FontWeight.w600
                                : FontWeight.w400,
                            color: isListView
                                ? AppColors.whiteColor
                                : Get.isDarkMode
                                ? AppColors.warmColor
                                : AppColors.blackColor.withValues(alpha: 0.6),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(150),
                    onTap: () => c.changeView(1),
                    child: SizedBox.expand(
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
    final HomeCtrl c = Get.find<HomeCtrl>();

    return Obx(() {
      if (c.isFeedLoading.value) {
        return Center(child: LottieLoader(isPrimary: true));
      }

      if (c.feedUsers.isEmpty) {
        return Center(child: Text(StrConst.homeNoUsersFound.tr));
      }

      return CardSwiper(
        key: ValueKey('swiper_${c.feedUsers.length}_${c.feedUsers.firstOrNull?.id ?? 0}'),
        controller: c.swiperController,
        cardsCount: c.feedUsers.length,
        backCardOffset: const Offset(0, 0),
        numberOfCardsDisplayed: c.feedUsers.length >= 3 ? 3 : 1,
        isLoop: false,
        padding: EdgeInsets.zero,
        duration: const Duration(milliseconds: 500),
        allowedSwipeDirection: c.feedUsers.length > 1
            ? const AllowedSwipeDirection.symmetric(
          horizontal: false,
          vertical: false,
        )
            : const AllowedSwipeDirection.none(),
        onSwipe: c.onCardSwiped,
        cardBuilder: (context, index, horizontalOffset, verticalOffset) {
          final user = c.feedUsers[index];

          return _UserFeedCard(
            user: user,
            onSayHi: c.onTapUserHi,
            onClose: c.onTapUserClose,
          );
        },
      );
    });
  }
}

class _UserFeedCard extends StatelessWidget {
  final HomeFeedModel user;
  final VoidCallback onSayHi;
  final VoidCallback onClose;

  const _UserFeedCard({
    required this.user,
    required this.onSayHi,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        // Image.asset(
        //   Get.isDarkMode
        //       ? AppAssets.cardShadowDarkImg
        //       : AppAssets.cardShadowLightImg,
        //   fit: BoxFit.cover,
        // ),
        /*Container(
          margin: EdgeInsets.only(top: 15.h, left: 10.w, right: 10.w),
          padding: EdgeInsets.all(15.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: Get.isDarkMode
                ? AppColors.warmColor
                : Colors.white,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Expanded(
                child: _UserImageSection(
                  user: user,
                  isVerified: user.isVerified == 1,
                ),
              ),
              15.h.verticalSpace,
              _SwipeActionButtons(onClose: onClose, onSayHi: onSayHi),
            ],
          ),
        ),*/
        Card(
          margin: EdgeInsets.only(top: 15.h, left: 0.w, right: 0.w, bottom: 10.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 4,
          color: Get.isDarkMode
              ? AppColors.warmColor
              : Colors.white,
          child: Padding(
            padding: EdgeInsets.all(15.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Expanded(
                  child: _UserImageSection(
                    user: user,
                    isVerified: user.isVerified == 1,
                  ),
                ),
                15.h.verticalSpace,
                _SwipeActionButtons(onClose: onClose, onSayHi: onSayHi),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _UserImageSection extends StatelessWidget {
  final HomeFeedModel user;
  final bool isVerified;

  const _UserImageSection({
    super.key,
    required this.user,
    required this.isVerified,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = user.profileImg.startsWith('http')
        ? user.profileImg
        : '${UrlConst.imageBaseUrl}${user.profileImg}';

    return GestureDetector(
      onTap: (){
        Get.toNamed(AppRoutes.otherUserProfileScr, arguments: user.id);
      },
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              height: context.height * 0.54,
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (context, url) =>
                    Container(
                      height: 400.h,
                      color: AppColors.borderColor.withValues(alpha: 0.3),
                      child: const Center(child: LottieLoader(isPrimary: true)),
                    ),
                errorWidget: (context, url, error) =>
                    Container(
                      height: 400.h,
                      color: AppColors.borderColor.withValues(alpha: 0.3),
                      child: Image.asset(
                        AppAssets.profilePlaceholderImg,
                        height: 25.h,
                        width: 25.h,
                      ),
                    ),
              ),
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

          if (isVerified) Positioned(top: 10, right: 10, child: _VerifiedBadge()),
          Positioned(
            left: 10,
            bottom: 10,
            right: 10,
            child: _UserInfo(user: user),
          ),
        ],
      ),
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
  final HomeFeedModel user;

  const _UserInfo({super.key, required this.user});

  Widget _buildStyledLocationText(BuildContext context) {
    final TextStyle normalStyle = context.textTheme.titleSmall!.copyWith(
      color: AppColors.whiteColor,
      fontSize: 12.sp,
      fontWeight: FontWeight.w500,
    );

    final TextStyle highlightStyle = normalStyle.copyWith(
      color: AppColors.primaryColor,
      fontWeight: FontWeight.w600,
    );

    List<TextSpan> spans = [];

    if (user.hometownCity != null && user.hometownCity!.isNotEmpty) {
      spans.add(
        TextSpan(text: '${StrConst.homeFromLocation.tr} ', style: normalStyle),
      );
      spans.add(TextSpan(text: user.hometownCity, style: highlightStyle));
    }

    if (user.currentCity != null && user.currentCity!.isNotEmpty) {
      if (spans.isNotEmpty) {
        spans.add(TextSpan(text: ', ', style: normalStyle));
      }
      spans.add(
        TextSpan(text: '${StrConst.homeNowInLocation.tr} ', style: normalStyle),
      );
      spans.add(TextSpan(text: user.currentCity, style: highlightStyle));
    }

    return RichText(text: TextSpan(children: spans));
  }

  bool _shouldShowLocationInfo() {
    return (user.hometownCity != null && user.hometownCity!.isNotEmpty) ||
        (user.currentCity != null && user.currentCity!.isNotEmpty);
  }

  @override
  Widget build(BuildContext context) {
    final String fullName = '${user.fName} ${user.lName ?? ''}'.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (user.age != null && user.age! > 0)
          Row(
            children: [
              Flexible(
                child: Text(
                  '$fullName, ',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.headlineLarge?.copyWith(
                    color: AppColors.primaryColor,
                    fontSize: 24.sp,
                  ),
                ),
              ),
              Text(
                user.age.toString(),
                style: context.textTheme.headlineLarge?.copyWith(
                  color: AppColors.whiteColor,
                  fontSize: 24.sp,
                ),
              ),
            ],
          ),
        if (user.distanceKm != null) ...[
          4.h.verticalSpace,
          Text(
            '${user.distanceKm!.toStringAsFixed(0)} ${StrConst.homeDistanceKmAway.tr}',
            style: context.textTheme.titleSmall?.copyWith(
              color: AppColors.whiteColor,
              fontSize: 12.sp,
            ),
          ),
        ],
        if (_shouldShowLocationInfo()) ...[
          4.h.verticalSpace,
          _buildStyledLocationText(context),
        ],
      ],
    );
  }
}

class _SwipeActionButtons extends StatelessWidget {
  final VoidCallback onClose;
  final VoidCallback onSayHi;

  const _SwipeActionButtons({required this.onClose, required this.onSayHi});

  @override
  Widget build(BuildContext context) {
    final HomeCtrl c = Get.find<HomeCtrl>();

    return Obx(() {
      return Row(
        children: [
          GestureDetector(
            onTap: c.isRejectingUser.value ? null : onClose,
            child: Opacity(
              opacity: c.isRejectingUser.value ? 0.5 : 1.0,
              child: Container(
                height: 45,
                width: 45,
                padding: EdgeInsets.all(15.w),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primaryColor),
                ),
                child: c.isRejectingUser.value
                    ? SizedBox(
                  height: 15,
                  width: 15,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.primaryColor,
                    ),
                  ),
                )
                    : SvgIconComponent(
                  icon: AppAssets.closeIcon,
                  color: AppColors.primaryColor,
                ),
              ),
            ),
          ),
          15.w.horizontalSpace,
          Expanded(
            child: GestureDetector(
              onTap: c.isRejectingUser.value ? null : onSayHi,
              child: Opacity(
                opacity: c.isRejectingUser.value ? 0.5 : 1.0,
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
            ),
          ),
        ],
      );
    });
  }
}

class _ActionButtonsMap extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final HomeCtrl c = Get.find<HomeCtrl>();

    return Obx(() {
      return Row(
        children: [
          GestureDetector(
            onTap: c.isRejectingUser.value ? null : c.onTapMapUserClose,
            child: Opacity(
              opacity: c.isRejectingUser.value ? 0.5 : 1.0,
              child: Container(
                height: 45,
                width: 45,
                padding: EdgeInsets.all(15.w),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primaryColor),
                ),
                child: c.isRejectingUser.value
                    ? SizedBox(
                  height: 15,
                  width: 15,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.primaryColor,
                    ),
                  ),
                )
                    : SvgIconComponent(
                  icon: AppAssets.closeIcon,
                  color: AppColors.primaryColor,
                  height: 15.h,
                  width: 15.w,
                ),
              ),
            ),
          ),
          15.w.horizontalSpace,
          Expanded(
            child: GestureDetector(
              onTap: c.isRejectingUser.value ? null : c.onTapMapUserHi,
              child: Opacity(
                opacity: c.isRejectingUser.value ? 0.5 : 1.0,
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
            ),
          ),
        ],
      );
    });
  }
}

class MapViewContent extends StatelessWidget {
  const MapViewContent({super.key});

  @override
  Widget build(BuildContext context) {
    final HomeCtrl c = Get.find<HomeCtrl>();

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Obx(() {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      c.selectedFilter.value == -1
                          ? StrConst.homeAroundMe.tr
                          : c.filterOptions[c.selectedFilter.value],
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
                );
              }),
            ),
          ],
        ).paddingSymmetric(horizontal: 10.w),
        15.h.verticalSpace,
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Stack(
              children: [
                Obx(() {
                  return GoogleMap(
                    initialCameraPosition: CameraPosition(
                      target: c.currentLatLng.value,
                      zoom: 14,
                    ),
                    style: Get.isDarkMode ? app.mapStyleDark : app.mapStyle,
                    myLocationEnabled: false,
                    myLocationButtonEnabled: false,
                    zoomControlsEnabled: false,
                    mapToolbarEnabled: false,
                    markers: Set<Marker>.from(c.markers),
                    onMapCreated: c.onMapCreated,
                    onCameraMove: c.onCameraMove,
                    onTap: (latLng) async {
                      c.hideUserCard();
                      await c.zoomInAtTap(latLng);
                    },
                  );
                }),

                Obx(() {
                  if (!c.isMapLoading.value) return const SizedBox.shrink();
                  return Container(
                    color: Colors.black.withOpacity(0.2),
                    child: const Center(child: LottieLoader(isPrimary: true)),
                  );
                }),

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
                          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 10.w,
                              vertical: 15.h,
                            ),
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
                                    GestureDetector(
                                      onTap: (){
                                        Get.toNamed(AppRoutes.otherUserProfileScr, arguments: int.parse(user.id));
                                      },
                                      child: CircleAvatar(
                                        radius: 22,
                                        backgroundImage:
                                        CachedNetworkImageProvider(
                                          user.image,
                                        ),
                                      ),
                                    ),
                                    15.w.horizontalSpace,
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${user.name}, ${user.age}',
                                            style:
                                            context.textTheme.headlineSmall,
                                          ),
                                          if (_shouldShowLocationInfo(
                                            user,
                                          )) ...[
                                            4.h.verticalSpace,
                                            Text(
                                              _buildLocationText(user),
                                              style: context
                                                  .textTheme
                                                  .titleSmall
                                                  ?.copyWith(fontSize: 10),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    Text(
                                      user.distanceKm != null
                                          ? '${user.distanceKm!.toStringAsFixed(0)} ${StrConst.homeDistanceKmAway.tr}'
                                          : '',
                                      style: context.textTheme.titleSmall?.copyWith(fontSize: 10),
                                    ),
                                  ],
                                ),
                                15.h.verticalSpace,
                                _ActionButtonsMap(),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ],
    );
  }

  bool _shouldShowLocationInfo(MapUser user) {
    return (user.hometownCity != null && user.hometownCity!.isNotEmpty) ||
        (user.currentCity != null && user.currentCity!.isNotEmpty);
  }

  String _buildLocationText(MapUser user) {
    final List<String> parts = [];

    if (user.hometownCity != null && user.hometownCity!.isNotEmpty) {
      parts.add('${StrConst.homeFromLocation.tr} ${user.hometownCity}');
    }

    if (user.currentCity != null && user.currentCity!.isNotEmpty) {
      parts.add('${StrConst.homeNowInLocation.tr} ${user.currentCity}');
    }

    return parts.join(', ');
  }
}

class FilterBottomSheet extends StatefulWidget {
  const FilterBottomSheet({super.key});

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  late int localSelectedFilter;
  late String localSelectedCategory;
  late double localDistanceKm;
  late double minRadius;
  late double maxRadius;

  @override
  void initState() {
    super.initState();
    final HomeCtrl c = Get.find<HomeCtrl>();
    localSelectedFilter = c.selectedFilter.value;
    localSelectedCategory = c.selectedCategory.value;
    localDistanceKm = c.distanceKm.value;

    if (localSelectedFilter != -1) {
      minRadius = c.getMinRadius(localSelectedFilter);
      maxRadius = c.getMaxRadius(localSelectedFilter);
    } else {
      minRadius = 1.0;
      maxRadius = 50.0;
      localDistanceKm = 10.0;
    }
  }

  void _updateRadiusRange(int filterIndex) {
    final HomeCtrl c = Get.find<HomeCtrl>();
    setState(() {
      minRadius = c.getMinRadius(filterIndex);
      maxRadius = c.getMaxRadius(filterIndex);
      localDistanceKm = c.getDefaultRadius(filterIndex);
    });
  }

  @override
  Widget build(BuildContext context) {
    final HomeCtrl c = Get.find<HomeCtrl>();

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      maxChildSize: 0.75,
      minChildSize: 0.5,
      builder: (_, controller) {
        return Container(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
          decoration: BoxDecoration(
            color: AppColors.dialogBgColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
          ),
          child: SingleChildScrollView(
            controller: controller,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      StrConst.homeFilters.tr,
                      style: context.textTheme.titleMedium?.copyWith(
                        color: AppColors.primaryColor,
                        fontSize: 18.sp,
                      ),
                    ),
                    InkWell(
                      onTap: () => Get.back(),
                      child: Icon(Icons.close, color: AppColors.greyColor),
                    ),
                  ],
                ),
                SvgIconComponent(
                  icon: AppAssets.dividerFullIcon,
                  color: AppColors.dividerColor,
                ),
                20.h.verticalSpace,
                Text(
                  StrConst.homeKinoriCategories.tr,
                  style: context.textTheme.titleSmall,
                ),
                10.h.verticalSpace,
                Column(
                  children: c.filterOptions
                      .asMap()
                      .entries
                      .map((entry) {
                    final int index = entry.key;
                    final String option = entry.value;
                    final bool isSelected = localSelectedFilter == index;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          if (localSelectedFilter == index) {
                            localSelectedFilter = -1;
                            localSelectedCategory = '';
                            localDistanceKm = 0.0;
                          } else {
                            localSelectedCategory = option;
                            localSelectedFilter = index;
                            _updateRadiusRange(index);
                          }
                        });
                      },
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        child: Row(
                          children: [
                            Container(
                              height: 16,
                              width: 16,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(2),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primaryColor
                                      : AppColors.greyColor,
                                  width: 0.5,
                                ),
                                color: isSelected
                                    ? AppColors.primaryColor
                                    : Colors.transparent,
                              ),
                              child: isSelected
                                  ? const Icon(
                                Icons.check,
                                size: 14,
                                color: Colors.white,
                              )
                                  : null,
                            ),
                            12.w.horizontalSpace,
                            Text(
                              option,
                              style: context.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
                if (localSelectedFilter != -1) ...[
                  20.h.verticalSpace,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        StrConst.homeChooseDistance.tr,
                        style: context.textTheme.titleSmall?.copyWith(),
                      ),
                      Text(
                        '${minRadius.toInt()}–${maxRadius.toInt()} km',
                        style: context.textTheme.titleSmall?.copyWith(
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                  10.h.verticalSpace,
                  Column(
                    children: [
                      SliderTheme(
                        data: SliderTheme.of(context).copyWith(
                          trackHeight: 4,
                          thumbShape: const RoundSliderThumbShape(
                            enabledThumbRadius: 8,
                          ),
                          overlayShape: const RoundSliderOverlayShape(
                            overlayRadius: 16,
                          ),
                          padding: EdgeInsets.zero,
                          inactiveTrackColor: AppColors.greyColor.withValues(
                            alpha: 0.5,
                          ),
                          activeTrackColor: AppColors.primaryColor,
                          thumbColor: AppColors.primaryColor,
                        ),
                        child: Slider(
                          value: localDistanceKm.clamp(minRadius, maxRadius),
                          min: minRadius,
                          max: maxRadius,
                          onChanged: (val) {
                            setState(() {
                              localDistanceKm = val;
                            });
                          },
                        ),
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          '${localDistanceKm.toInt()} km',
                          style: context.textTheme.bodySmall?.copyWith(
                            color: AppColors.hintColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                20.h.verticalSpace,
                ButtonComponent(
                  StrConst.homeApplyFilters.tr,
                  onBtnPressed: () {
                    c.selectedFilter.value = localSelectedFilter;
                    c.selectedCategory.value = localSelectedCategory;
                    c.distanceKm.value = localDistanceKm;
                    c.applyFilters();
                  },
                ),
                20.h.verticalSpace,
              ],
            ),
          ),
        );
      },
    );
  }
}