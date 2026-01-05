import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/app_assets.dart';
import 'package:flutter_kinori/presentation/profile_setup_flow/set_location/set_location_ctrl.dart';
import 'package:flutter_kinori/presentation/utils/main_scaffold.dart';
import 'package:flutter_kinori/presentation/utils/svg_icon_component.dart';
import 'package:flutter_kinori/presentation/utils/text_field_component.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/string_constants.dart';
import '../../../core/services/init_service.dart';
import '../../../presentation/utils/button_component.dart';
import '../profile_setup_flow_ctrl.dart';
import '../profile_setup_flow_scr.dart';

class SetLocationScr extends StatelessWidget {
  SetLocationScr({super.key});

  final setupCtrl = Get.find<ProfileSetupFlowCtrl>();
  final c = Get.put(SetLocationCtrl());

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      body: SafeArea(
        child: Column(
          children: [
            16.h.verticalSpace,

            /// Title
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Text(
                StrConst.setLocationTitle.tr,
                style: context.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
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
                      color: app.isDarkMode()
                          ? Colors.black
                          : Colors.grey.shade200,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Obx(() {
                        return GoogleMap(
                          style: app.mapStyle,
                          initialCameraPosition: CameraPosition(
                            target: c.currentLatLng.value,
                            zoom: 14,
                          ),
                          myLocationEnabled: true,
                          myLocationButtonEnabled: false,
                          zoomControlsEnabled: false,
                          mapToolbarEnabled: false,
                          markers: c.markers,
                          onMapCreated: (controller) {
                            c.mapController = controller;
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
                    ),
                  ),

                  /// Bottom Sheet Container
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 20.w,
                        vertical: 15.h,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(15),
                          topRight: Radius.circular(15),
                        ),
                        color: AppColors.whiteColor.withValues(
                          alpha: app.isDarkMode() ? 0.1 : 0.9,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 31,
                            child: Divider(
                              color: AppColors.dividerColor,
                              thickness: 2,
                            ),
                          ),

                          10.h.verticalSpace,

                          /// Location Card
                          LocationInfoCard(),

                          16.h.verticalSpace,

                          /// Radius Selection
                          Obx(() {
                            return RadiusSelector(
                              options: const [
                                '5 Miles',
                                '10 Miles',
                                '15 Miles',
                                'City Wide',
                              ],
                              selectedIndex: c.selectedRadius.value,
                              onChanged: (index) =>
                                  c.selectedRadius.value = index,
                            );
                          }),

                          15.h.verticalSpace,

                          /// Bottom Buttons
                          Row(
                            children: [
                              Expanded(
                                child: OutlineButtonComponent(
                                  btnText: StrConst.back.tr,
                                  onBtnPressed: setupCtrl.back,
                                ),
                              ),
                              12.w.horizontalSpace,
                              Expanded(
                                child: ButtonComponent(
                                  StrConst.next.tr,
                                  onBtnPressed: () async {
                                    await c.submitLocation();

                                    if(app.userModel().address.isNotEmpty){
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
                style: context.textTheme.headlineSmall?.copyWith(
                  fontSize: 12.sp,
                ),
              ),
            ),
            InkWell(
              onTap: () {
                c.addressFocusNode.requestFocus();
              },
              child: Text(
                StrConst.edit.tr,
                style: context.textTheme.headlineSmall?.copyWith(
                  fontSize: 10.sp,
                ),
              ),
            ),
          ],
        ),
        15.h.verticalSpace,
        Row(
          children: [
            Container(
              width: 32.w,
              height: 32.h,
              padding: EdgeInsets.all(7),
              margin: EdgeInsets.only(right: 8.w, top: 4.h),
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: SvgIconComponent(
                icon: AppAssets.locationMarkerIcon,
                color: AppColors.primaryColor,
              ),
            ),
            5.w.horizontalSpace,
            Expanded(
              child: TextFieldComponent(
                c.addressController,
                currentFocus: c.addressFocusNode,
                hintText: StrConst.yourLocationLabel.tr,
              ),
            ),
          ],
        ),
      ],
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
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(
        options.length,
        (index) => GestureDetector(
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
                        : app.isDarkMode()
                        ? AppColors.warmColor
                        : AppColors.secondaryColor.withValues(alpha: 0.5),
                  ),
                  color: selectedIndex == index
                      ? AppColors.primaryColor.withValues(alpha: 0.15)
                      : Colors.transparent,
                ),
                child: Text(
                  options[index],
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: selectedIndex == index
                        ? app.isDarkMode()
                              ? AppColors.warmColor
                              : AppColors.secondaryColor
                        : app.isDarkMode()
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
        ),
      ),
    );
  }
}
