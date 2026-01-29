import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_kinori/presentation/utils/main_scaffold.dart';
import 'package:flutter_kinori/presentation/utils/text_field_component.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/services/init_service.dart';
import '../../../core/utils/csc_picker/csc_picker.dart';
import '../../../data/models/city_model.dart';
import '../../../data/models/country_model.dart';
import '../../../data/models/state_model.dart';
import '../../utils/common_chip.dart';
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
              Image.asset(AppAssets.earthImg, height: 175.h),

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
                       // onTap: () => c.switchChip(chip),
                        onTap: (){},
                      );
                    });
                  },
                ),
              ),

              15.h.verticalSpace,

              /// CSC Picker with Custom Styling
              /*Obx(() {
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
              }),*/
              Obx(() {
                final currentModel = c.chipLocations[c.activeChip.value]!;
                return Column(
                  children: [
                    /// Country Dropdown
                    DropdownFieldComponent(
                      label: StrConst.selectCountryLabel.tr,
                      hint: StrConst.selectCountryHint.tr,
                      value: c.selectedCountry.value?.name,
                      onTap: () {
                        Get.dialog(
                          LocationSearchDialog<CountryModel>(
                            title: StrConst.selectCountryLabel.tr,
                            hint: StrConst.selectCountryHint.tr,
                            items: app.countryList,
                            displayText: (e) => e.name,
                          ),
                        ).then((value) {
                          if (value != null) {
                            c.selectCountry(value);
                          }
                        });
                      },
                    ),

                    15.h.verticalSpace,

                    /// State Dropdown
                    DropdownFieldComponent(
                      label: StrConst.selectStateLabel.tr,
                      hint: StrConst.selectStateHint.tr,
                      value: c.selectedState.value?.name,
                      onTap: c.selectedCountry.value == null|| app.stateList.isEmpty
                          ? null
                          : () {
                              Get.dialog(
                                LocationSearchDialog<StateModel>(
                                  title: StrConst.selectStateLabel.tr,
                                  hint: StrConst.selectStateHint.tr,
                                  items: app.stateList,
                                  displayText: (e) => e.name,
                                  isLoading: app.isStateLoading,
                                ),
                              ).then((value) {
                                if (value != null) {
                                  c.selectState(value);
                                }
                              });
                            },
                    ),

                    15.h.verticalSpace,

                    /// City Dropdown
                    DropdownFieldComponent(
                      label: StrConst.selectCityLabel.tr,
                      hint: StrConst.selectCityHint.tr,
                      value: c.selectedCity.value?.name,
                      onTap: c.selectedState.value == null|| app.cityList.isEmpty
                          ? null
                          : () {
                              Get.dialog(
                                LocationSearchDialog<CityModel>(
                                  title: StrConst.selectCityLabel.tr,
                                  hint: StrConst.selectCityHint.tr,
                                  items: app.cityList,
                                  displayText: (e) => e.name,
                                  isLoading: app.isCityLoading,
                                ),
                              ).then((value) {
                                if (value != null) {
                                  c.selectCity(value);
                                }
                              });
                            },
                    ),
                  ],
                );
              }),
              15.h.verticalSpace,

              /// Next Button (disabled until valid)
 /*             Obx(() {
                return ButtonComponent(
                  c.isLastChip ? StrConst.next.tr : StrConst.continueTxt.tr,
                  onBtnPressed: c.isNextEnabled
                      ? () async {
                          // If NOT last chip → just move to next tab
                          if (!c.isLastChip) {
                            c.goToNextChip();
                            return;
                          }

                          // If last chip → submit & move forward
                          await c.submitAddresses();

                          if (app.userModel().addresses.isNotEmpty) {
                            setupCtrl.next();
                          }
                        }
                      : null,
                );
              }),*/

              Obx(() {
                final isFirst = c.currentChipIndex == 0;
                final isLast = c.isLastChip;

                // FIRST CHIP → only Continue
                if (isFirst) {
                  return ButtonComponent(
                    StrConst.continueTxt.tr,
                    onBtnPressed: c.isNextEnabled
                        ? c.goToNextChip
                        : null,
                  );
                }

                // OTHER CHIPS → Previous + Continue / Save
                return Row(
                  children: [
                    /// PREVIOUS
                    Expanded(
                      child: ButtonComponent(
                        StrConst.previous.tr,
                        onBtnPressed: c.goToPreviousChip,
                      ),
                    ),

                    12.w.horizontalSpace,

                    /// CONTINUE / SAVE
                    Expanded(
                      child: ButtonComponent(
                        isLast
                            ? StrConst.next.tr
                            : StrConst.continueTxt.tr,
                        onBtnPressed: c.isNextEnabled
                            ? () async {
                          if (!isLast) {
                            c.goToNextChip();
                          } else {
                            await c.submitAddresses();
                            if (app.userModel().addresses.isNotEmpty) {
                              setupCtrl.next();
                            }
                          }
                        }
                            : null,
                      ),
                    ),
                  ],
                );
              }),

              20.h.verticalSpace,

              Obx(() {
                return TextButton(
                  onPressed: c.canClear ? c.clearCurrentTab : null,
                  child: Text('Clear', style: context.textTheme.titleMedium),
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

class DropdownFieldComponent extends StatelessWidget {
  final String label;
  final String hint;
  final VoidCallback? onTap;
  final String? value;

  const DropdownFieldComponent({
    super.key,
    required this.label,
    required this.hint,
    required this.onTap,
    this.value,
  });

  @override
  Widget build(BuildContext context) {
    final isDisabled = onTap == null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: context.textTheme.labelLarge),
        const SizedBox(height: 6),
        GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Container(
            height: 48.h,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: isDisabled
                  ? app.isDarkMode()
                        ? AppColors.whiteColor.withValues(alpha: 0.1)
                        : AppColors.secondaryColor.withValues(alpha: 0.05)
                  : null,
              border: Border.all(color: AppColors.borderColor, width: 0.5),
            ),
            child: Row(
              children: [
                SvgIconComponent(
                  icon: AppAssets.earthLocationIcon,
                  color: AppColors.svgIconColor,
                  height: 20.h,
                ),
                10.w.horizontalSpace,
                Expanded(
                  child: Text(
                    value?.isNotEmpty == true ? value! : hint,
                    style: context.textTheme.bodySmall,
                  ),
                ),
                Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppColors.svgIconColor,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class LocationSearchDialog<T> extends StatefulWidget {
  final String title;
  final String hint;
  final List<T> items;
  final String Function(T) displayText;
  final RxBool? isLoading;

  const LocationSearchDialog({
    super.key,
    required this.title,
    required this.hint,
    required this.items,
    required this.displayText,
    this.isLoading,
  });

  @override
  State<LocationSearchDialog<T>> createState() =>
      _LocationSearchDialogState<T>();
}

class _LocationSearchDialogState<T> extends State<LocationSearchDialog<T>> {
  final TextEditingController _searchCtrl = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  late List<T> filteredList;

  @override
  void initState() {
    super.initState();
    filteredList = widget.items;

    _searchCtrl.addListener(() {
      final query = _searchCtrl.text.toLowerCase();
      setState(() {
        filteredList = widget.items
            .where((e) => widget.displayText(e).toLowerCase().contains(query))
            .toList();
      });
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.dialogBgColor,
      insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: SizedBox(
        height: 420.h,
        child: Column(
          children: [
            /// Title
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(widget.title, style: context.textTheme.titleMedium),
                InkWell(
                  onTap: () => Get.back(),
                  child: Icon(Icons.close, color: AppColors.svgIconColor),
                ),
              ],
            ),

            /// Search
            TextFieldComponent(
              _searchCtrl,
              currentFocus: _searchFocusNode,
              hintText: widget.hint,
              hintTextStyle: context.textTheme.bodyMedium,
              prefixWidget: Icon(
                CupertinoIcons.search,
                color: AppColors.svgIconColor,
              ),
            ),

            10.h.verticalSpace,

            /// List
            Expanded(
              child: Obx(() {
                if (widget.isLoading?.value == true) {
                  return const Center(
                    child: SizedBox(
                      height: 25,
                      width: 25,
                      child: CircularProgressIndicator(
                        color: AppColors.primaryColor,
                        strokeWidth: 2,
                      ),
                    ),
                  );
                }

                if (filteredList.isEmpty) {
                  return Center(
                    child: Text(
                      StrConst.noDataFound.tr,
                      style: context.textTheme.bodyMedium,
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: filteredList.length,
                  itemBuilder: (_, index) {
                    final item = filteredList[index];
                    return InkWell(
                      onTap: () => Navigator.pop(context, item),
                      child: Text(
                        widget.displayText(item),
                        style: context.textTheme.bodyMedium,
                      ).paddingSymmetric(vertical: 10.h),
                    );
                  },
                );
              }),
            ),
          ],
        ).paddingAll(20),
      ),
    );
  }
}
