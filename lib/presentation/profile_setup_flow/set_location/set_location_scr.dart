import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/app_assets.dart';
import 'package:flutter_kinori/core/utils/app_env.dart';
import 'package:flutter_kinori/presentation/profile_setup_flow/set_location/set_location_ctrl.dart';
import 'package:flutter_kinori/presentation/utils/main_scaffold.dart';
import 'package:flutter_kinori/presentation/utils/svg_icon_component.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/string_constants.dart';
import '../../../core/services/init_service.dart';
import '../../../presentation/utils/button_component.dart';
import '../../utils/common_chip.dart';
import '../profile_setup_flow_ctrl.dart';
import '../profile_setup_flow_scr.dart';

class SetLocationScr extends StatelessWidget {
  SetLocationScr({super.key});

  final setupCtrl = Get.find<ProfileSetupFlowCtrl>();
  final c = Get.put(SetLocationCtrl());

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      safeAreaPadding: EdgeInsets.only(bottom: 0),
      body: SafeArea(
        child: Column(
          children: [
            16.h.verticalSpace,

            /// Title
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Text(
                StrConst.setLocationTitle.tr,
                style: context.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),

            10.h.verticalSpace,

            /// Progress Bar
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: ProfileProgressBar(),
            ),

            20.h.verticalSpace,

            /// Map Container
            Expanded(
              child: Stack(
                children: [
                  /// Map View
                  Container(
                    height: context.height * 0.6,
                    margin: EdgeInsetsGeometry.symmetric(horizontal: 10.w),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: Get.isDarkMode ? Colors.black : Colors.grey.shade200,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Stack(
                        children: [
                          Obx(() {
                            return GoogleMap(
                              style: Get.isDarkMode? app.mapStyleDark:app.mapStyle,
                              initialCameraPosition: CameraPosition(target: c.currentLatLng.value, zoom: 14),
                              myLocationEnabled: false,
                              myLocationButtonEnabled: false,
                              zoomControlsEnabled: false,
                              mapToolbarEnabled: false,
                              markers: c.markers,
                              onMapCreated: (controller) {
                                c.mapController = controller;
                                c.isMapLoading.value = false;
                              },
                              onCameraIdle: () {
                                c.getAddressFromLatLng();
                              },
                              onCameraMove: (position) {
                                c.currentLatLng.value = position.target;
                                c.updateMarker();
                              },
                            );
                          }),
                          // Loading overlay
                          Obx(() {
                            if (!c.isMapLoading.value) return const SizedBox.shrink();
                            return Container(
                              color: Get.isDarkMode? Colors.black.withOpacity(0.7) : Colors.grey.shade200,
                              child: const Center(child: CircularProgressIndicator()),
                            );
                          }),
                        ],
                      ),
                    ),
                  ),

                  /// Bottom Sheet Container
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 15.h),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.only(topLeft: Radius.circular(15), topRight: Radius.circular(15)),
                        color: AppColors.whiteColor.withValues(alpha: Get.isDarkMode ? 0.1 : 0.9),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(width: 31, child: Divider(color: AppColors.dividerColor, thickness: 2)),

                          10.h.verticalSpace,

                          /// Location Card
                          LocationInfoCard(),

                          16.h.verticalSpace,

                          /// Radius Selection
                          Obx(() {
                            return RadiusSelector(
                              options: const ['5 Miles', '10 Miles', '15 Miles', 'City Wide'],
                              selectedIndex: c.selectedRadius.value,
                              onChanged: (index) => c.selectedRadius.value = index,
                            );
                          }),

                          15.h.verticalSpace,

                          /// Bottom Buttons
                          Row(
                            children: [
                              Expanded(
                                child: OutlineButtonComponent(btnText: StrConst.back.tr, onBtnPressed: setupCtrl.back),
                              ),
                              12.w.horizontalSpace,
                              Expanded(
                                child: ButtonComponent(
                                  StrConst.next.tr,
                                  onBtnPressed: () async {
                                    await c.submitLocation();

                                    if (app.userModel().address.isNotEmpty) {
                                      setupCtrl.next();
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LocationInfoCard extends StatelessWidget {
  final VoidCallback? onEdit;

  LocationInfoCard({super.key, this.onEdit});

  final SetLocationCtrl c = Get.find<SetLocationCtrl>();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                StrConst.yourLocationLabel.tr,
                style: context.textTheme.headlineSmall?.copyWith(fontSize: 12.sp),
              ),
            ),
            InkWell(
              onTap: () => _openLocationSearch(context),
              child: Text(StrConst.edit.tr, style: context.textTheme.headlineSmall?.copyWith(fontSize: 10.sp)),
            ),
          ],
        ),
        15.h.verticalSpace,
        GestureDetector(
          onTap: () => _openLocationSearch(context),
          child: Row(
            children: [
              Container(
                // width: 32.w,
                // height: 32.h,
                padding: EdgeInsets.all(10),
                margin: EdgeInsets.only(right: 8.w),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SvgIconComponent(icon: AppAssets.locationMarkerIcon, color: AppColors.primaryColor),
              ),
              5.w.horizontalSpace,
              Expanded(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 14.h),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.dividerColor),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Obx(() {
                    final address = c.addressText.value;
                    return Text(
                      address.isEmpty ? StrConst.yourLocationLabel.tr : address,
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: address.isEmpty ? AppColors.hintColor : null,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _openLocationSearch(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      enableDrag: false,
      backgroundColor: Colors.transparent,
      builder: (context) => const LocationSearchSheet(),
    );
  }
}

/// Full-screen location search sheet
class LocationSearchSheet extends StatefulWidget {
  const LocationSearchSheet({super.key});

  @override
  State<LocationSearchSheet> createState() => _LocationSearchSheetState();
}

class _LocationSearchSheetState extends State<LocationSearchSheet> {
  final SetLocationCtrl c = Get.find<SetLocationCtrl>();
  final TextEditingController searchController = TextEditingController();
  final FocusNode searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // Log API key info once on init
    final apiKey = AppEnv.googleMapsKeyAndroid;
    debugPrint('=== Google Places Init ===');
    debugPrint('API Key length: ${apiKey.length}');
    debugPrint('API Key (first 15 chars): ${apiKey.length > 15 ? apiKey.substring(0, 15) : apiKey}...');
    debugPrint('==========================');

    // Auto focus search field
    WidgetsBinding.instance.addPostFrameCallback((_) {
      searchFocusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: context.height * 0.9,
      decoration: BoxDecoration(
        color: AppColors.dialogBgColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          10.h.verticalSpace,
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(color: AppColors.dividerColor, borderRadius: BorderRadius.circular(2)),
          ),
          16.h.verticalSpace,
          // Header
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.arrow_back, color: context.theme.iconTheme.color),
                ),
                Text(StrConst.selectLocation.tr, style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          16.h.verticalSpace,
          // Google Places Search Field
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: GooglePlaceAutoCompleteTextField(
              textEditingController: searchController,
              googleAPIKey: AppEnv.googlePlaceApiKey,
              focusNode: searchFocusNode,
              inputDecoration: InputDecoration(
                hintText: StrConst.searchLocation.tr,
                hintStyle: context.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w400,
                ),
                filled: true,
                fillColor: Get.isDarkMode
                    ? AppColors.secondaryColor.withValues(alpha: 0.1)
                    : AppColors.warmColor.withValues(alpha: 0.1),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: AppColors.borderColor, width: 0.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: AppColors.primaryColor, width: 0.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 15.h),
                prefixIcon: Icon(Icons.search, color: AppColors.svgIconColor),
                suffixIcon: ValueListenableBuilder<TextEditingValue>(
                  valueListenable: searchController,
                  builder: (context, value, child) {
                    return value.text.isNotEmpty
                        ? GestureDetector(
                            onTap: () {
                              searchController.clear();
                            },
                            child: Icon(Icons.close, color: AppColors.svgIconColor, size: 20),
                          )
                        : const SizedBox.shrink();
                  },
                ),
              ),
              debounceTime: 500,
              countries: const ["in"],
              isLatLngRequired: true,
              getPlaceDetailWithLatLng: (Prediction prediction) {
                debugPrint("Place selected detail: ${prediction.description}");
                if (prediction.lat != null && prediction.lng != null) {
                  Navigator.pop(context);
                  c.updateLocationFromSearch(
                    double.parse(prediction.lat!),
                    double.parse(prediction.lng!),
                    prediction.description ?? "",
                  );
                }
              },
              itemClick: (Prediction prediction) {
                searchController.text = prediction.description ?? "";
                searchController.selection = TextSelection.fromPosition(
                  TextPosition(offset: prediction.description?.length ?? 0),
                );
              },
              isCrossBtnShown: false,
              boxDecoration: BoxDecoration(
                color: AppColors.dialogBgColor,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 10, offset: const Offset(0, 5)),
                ],
              ),
              itemBuilder: (context, index, Prediction prediction) {
                debugPrint("Suggestion $index: ${prediction.description}");
                return Container(
                  padding: EdgeInsets.symmetric(vertical: 14.h),
                  decoration: BoxDecoration(
                    color: AppColors.dialogBgColor,
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(8.r),
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor.withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.location_on_rounded, color: AppColors.primaryColor, size: 18),
                      ),
                      12.w.horizontalSpace,
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              prediction.description ?? "",
                              style: context.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w500),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
              seperatedBuilder: Divider(
                color: AppColors.dividerColor.withValues(alpha: 0.5),
                height: 1,
                thickness: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RadiusSelector extends StatelessWidget {
  final List<String> options;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const RadiusSelector({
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
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(
        options.length,
            (index) {
          return MapChip(
            label: options[index],
            isSelected: selectedIndex == index,
            onTap: () => onChanged(index),
          );
        },
      ),
    );
  }
}


/*class RadiusSelector extends StatelessWidget {
  final List<String> options;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  const RadiusSelector({super.key, required this.options, required this.selectedIndex, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(
        options.length,
        (index) {
          return GestureDetector(
          onTap: () => onChanged(index),
          child: Stack(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 8.h),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: selectedIndex == index
                        ? AppColors.primaryColor
                        : Get.isDarkMode
                        ? AppColors.warmColor
                        : AppColors.secondaryColor.withValues(alpha: 0.5),
                  ),
                  color: selectedIndex == index ? AppColors.primaryColor.withValues(alpha: 0.15) : Colors.transparent,
                ),
                child: Text(
                  options[index],
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: selectedIndex == index
                        ? Get.isDarkMode
                              ? AppColors.warmColor
                              : AppColors.secondaryColor
                        : Get.isDarkMode
                        ? AppColors.warmColor
                        : AppColors.secondaryColor.withValues(alpha: 0.7),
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
        },
      ),
    );
  }
}*/
