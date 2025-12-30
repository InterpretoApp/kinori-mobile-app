import 'package:flutter/material.dart';
import 'package:flutter_kinori/presentation/utils/main_scaffold.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/services/init_service.dart';
import '../../../core/utils/csc_picker/csc_picker.dart';
import '../../utils/svg_icon_component.dart';
import '../profile_setup_flow_ctrl.dart';
import '../profile_setup_flow_scr.dart';
import '../select_country/select_country_ctrl.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/string_constants.dart';
import '../../../core/constants/app_colors.dart';
import '../../../presentation/utils/button_component.dart';

class SelectCountryScr extends StatelessWidget {
  SelectCountryScr({super.key});

  final setupCtrl = Get.find<ProfileSetupFlowCtrl>();
  final c = Get.put(SelectCountryCtrl());

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              16.h.verticalSpace,

              /// Title
              Text(
                StrConst.selectCountryTitle.tr,
                style: context.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),

              10.h.verticalSpace,

              /// Progress Bar
              ProfileProgressBar(),

              25.h.verticalSpace,

              /// Earth Image
              Image.asset(
                AppAssets.earthImg,
                height: 175.h,
              ),

              20.h.verticalSpace,

              /// Chips (multi-select)
              SizedBox(
                height: 26.h,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: c.chips.length,
                  separatorBuilder: (_, __) => 8.w.horizontalSpace,
                  itemBuilder: (_, index) {
                    final chip = c.chips[index];
                    return Obx(() {
                      final selected = c.activeChip.value == chip;
                      return OriginChip(
                        title: chip,
                        isSelected: selected,
                        onTap: () => c.switchChip(chip),
                      );
                    });
                  },
                ),
              ),


              15.h.verticalSpace,

              /// CSC Picker with Custom Styling
              Obx(() {
                final currentModel = c.chipLocations[c.activeChip.value]!;
                return CSCPickerPlus(
                  key: c.pickerKey.value,
                  layout: Layout.vertical,
                  flagState: CountryFlag.ENABLE,

                  // Country Dropdown
                  dropdownDecoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: AppColors.borderColor,
                        width: 0.5
                    ),
                  ),

                  // Disabled Dropdown (for state/city before selection)
                  disabledDropdownDecoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: AppColors.borderColor,
                        width: 0.5
                    ),
                    color:app.isDarkMode()? AppColors.whiteColor.withValues(alpha: 0.1):AppColors.secondaryColor.withValues(alpha: 0.05),
                  ),

                  // Dropdown Dialog
                  dropdownDialogRadius: 12,
                  searchBarRadius: 12,

                  // Labels
                  countryDropdownLabel: StrConst.selectCountryLabel.tr,
                  stateDropdownLabel: StrConst.selectStateLabel.tr,
                  cityDropdownLabel: StrConst.selectCityLabel.tr,

                  // Hints
                  countrySearchPlaceholder: StrConst.selectCountryHint.tr,
                  stateSearchPlaceholder: StrConst.selectStateHint.tr,
                  citySearchPlaceholder: StrConst.selectCityHint.tr,

                  // IMPORTANT: Bind directly to current chip's model
                  currentCountry: currentModel.country.isEmpty ? null : currentModel.country,
                  currentState: currentModel.state.isEmpty ? null : currentModel.state,
                  currentCity: currentModel.city.isEmpty ? null : currentModel.city,

                  // Selected item style
                  selectedItemStyle: TextStyle(
                    fontSize: 14.sp,
                    color: AppColors.hintColor,
                  ),

                  // Dropdown item style
                  dropdownItemStyle: TextStyle(
                    fontSize: 14.sp,
                    color: AppColors.hintColor,
                  ),

                  // Dropdown heading style (label)
                  dropdownHeadingStyle: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.hintColor,
                  ),

                  // Callbacks
                  // Callbacks update the active chip's model directly
                  onCountryChanged: (value) {
                    currentModel.country = value ?? '';
                    currentModel.state = '';
                    currentModel.city = '';
                    c.chipLocations.refresh(); // Trigger UI update
                  },
                  onStateChanged: (value) {
                    currentModel.state = value ?? '';
                    currentModel.city = '';
                    c.chipLocations.refresh();
                  },
                  onCityChanged: (value) {
                    currentModel.city = value ?? '';
                    c.chipLocations.refresh();
                  },
                );
              }),
              15.h.verticalSpace,

              /// Next Button (disabled until valid)
              Obx(() {
                return ButtonComponent(
                  StrConst.next.tr,
                  onBtnPressed: c.isNextEnabled
                      ? () {
                    c.printAllSelectedLocations();  // Add this
                    setupCtrl.next();               // Then proceed
                  }
                      : null,
                );
              }),

              20.h.verticalSpace,

              Obx(() {
                return TextButton(
                  onPressed: c.isNextEnabled ? c.clearCurrentTab : null,
                  child: Text(
                    'Clear',
                    style: context.textTheme.titleMedium
                  ),
                );
              }),


              20.h.verticalSpace,
            ],
          ).paddingSymmetric(horizontal: 20.h),
        ),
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
      child: Container(
        padding: EdgeInsets.only(top: 4.h, left: 12.w, right: 12.w),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryColor.withValues(alpha: 0.2)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(30),
          border: isSelected
              ? Border.all(color: app.isDarkMode()? AppColors.primaryColor:Colors.transparent)
              : Border.all(
            color: app.isDarkMode()? AppColors.warmColor:AppColors.secondaryColor.withValues(alpha: 0.5),
            width: 0.5,
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontSize: 12.sp,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected
                ? app.isDarkMode()? AppColors.warmColor:AppColors.secondaryColor
                :app.isDarkMode()? AppColors.warmColor: AppColors.secondaryColor.withValues(alpha: 0.7),
          ),
        ),
      ),
    );
  }
}


class DropdownFieldComponent extends StatelessWidget {
  final String label;
  final String hint;
  final VoidCallback onTap;
  final String? prefixIcon;
  final String? value;

  const DropdownFieldComponent({
    super.key,
    required this.label,
    required this.hint,
    required this.onTap,
    this.prefixIcon,
    this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        /// Label
        Text(
          label,
          style: TextStyle(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: AppColors.secondaryColor,
          ),
        ),

        6.h.verticalSpace,

        /// Field container
        GestureDetector(
          onTap: onTap,
          child: Container(
            height: 52.h,
            padding: EdgeInsets.symmetric(horizontal: 14.w),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.secondaryColor.withOpacity(0.4),
              ),
            ),
            child: Row(
              children: [

                /// Prefix icon
                if (prefixIcon != null) ...[
                  SvgIconComponent(
                    icon: prefixIcon!,
                    height: 18,
                    width: 18,
                    color: AppColors.secondaryColor,
                  ),
                  10.w.horizontalSpace,
                ],

                /// Value / Hint
                Expanded(
                  child: Text(
                    value?.isNotEmpty == true ? value! : hint,
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: value?.isNotEmpty == true
                          ? AppColors.secondaryColor
                          : AppColors.secondaryColor.withOpacity(0.6),
                    ),
                  ),
                ),

                /// Arrow
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 22,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

