import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/string_constants.dart';
import 'package:flutter_kinori/core/utils/logger.dart';
import 'package:flutter_kinori/presentation/utils/custom_toast_and_loader_component.dart';
import 'package:flutter_kinori/presentation/utils/toast_view.dart';
import 'package:get/get.dart';
import '../../../data/models/location_model.dart';

import '../../../core/services/init_service.dart';
import '../../../data/models/country_model.dart';
import '../../../data/models/state_model.dart';
import '../../../data/models/city_model.dart';

class SelectCountryCtrl extends GetxController {
  final chips = [
    StrConst.selectCountryTabHometown.tr,
    StrConst.selectCountryTabBirthplace.tr,
    StrConst.selectCountryTabCurrentCity.tr,
    StrConst.selectCountryTabFamilyCity.tr,
  ];

  RxString activeChip = ''.obs;

  /// Store location per chip
  final RxMap<String, LocationModel> chipLocations =
      <String, LocationModel>{}.obs;

  /// Selected models (GLOBAL per active tab)
  Rx<CountryModel?> selectedCountry = Rx(null);
  Rx<StateModel?> selectedState = Rx(null);
  Rx<CityModel?> selectedCity = Rx(null);

  Map<String, int> addressTypeMap = {
    StrConst.selectCountryTabHometown.tr: 1,
    StrConst.selectCountryTabBirthplace.tr: 2,
    StrConst.selectCountryTabCurrentCity.tr: 3,
    StrConst.selectCountryTabFamilyCity.tr: 4,
  };

  late final Map<int, String> typeToChipMap;


  @override
  Future<void> onInit() async {
    super.onInit();
    typeToChipMap = {
      for (final e in addressTypeMap.entries) e.value: e.key,
    };

    for (final chip in chips) {
      chipLocations[chip] = LocationModel();
    }
    activeChip.value = chips.first;
    await app.loadCountries();

    _hydrateAddressesFromUser();
  }

  void _hydrateAddressesFromUser() {
    final userAddresses = app.userModel().addresses;
    if (userAddresses.isEmpty) return;

    for (final addr in userAddresses) {
      final chip = typeToChipMap[addr.addressType];
      if (chip == null) continue;

      chipLocations[chip] = LocationModel(
        countryModel: CountryModel(
          id: addr.countryId,
          name: addr.countryName,
        ),
        stateModel: StateModel(
          id: addr.stateId,
          name: addr.stateName,
        ),
        cityModel: addr.cityId != null
            ? CityModel(
          id: addr.cityId,
          name: addr.cityName,
        )
            : null,
      );
    }

    /// restore active chip values
    final model = chipLocations[activeChip.value]!;
    selectedCountry.value = model.countryModel;
    selectedState.value = model.stateModel;
    selectedCity.value = model.cityModel;

    chipLocations.refresh();

    if (model.countryModel != null) {
      app.loadStates(model.countryModel!.id).then((_) {
        if (model.stateModel != null) {
          app.loadCities(model.stateModel!.id);
        }
      });
    }
  }

  int get currentChipIndex =>
      chips.indexOf(activeChip.value);

  bool get isLastChip =>
      currentChipIndex == chips.length - 1;

  void goToNextChip() {
    final index = currentChipIndex;

    if (index < chips.length - 1) {
      switchChip(chips[index + 1]);
    }
  }

  void goToPreviousChip() {
    final index = currentChipIndex;

    if (index > 0) {
      switchChip(chips[index - 1]);
    }
  }

  void switchChip(String chip) {
    activeChip.value = chip;

    /// restore previously selected values
    final model = chipLocations[chip]!;
    selectedCountry.value = model.countryModel;
    selectedState.value = model.stateModel;
    selectedCity.value = model.cityModel;
  }

  /// ---------------- COUNTRY ----------------
  Future<void> selectCountry(CountryModel country) async {
    selectedCountry.value = country;
    selectedState.value = null;
    selectedCity.value = null;

    final model = chipLocations[activeChip.value]!;
    model.countryModel = country;
    model.stateModel = null;
    model.cityModel = null;

    await app.loadStates(country.id);
    chipLocations.refresh();
  }

  /// ---------------- STATE ----------------
  Future<void> selectState(StateModel state) async {
    selectedState.value = state;
    selectedCity.value = null;

    final model = chipLocations[activeChip.value]!;
    model.stateModel = state;
    model.cityModel = null;

    await app.loadCities(state.id);
    chipLocations.refresh();
  }

  /// ---------------- CITY ----------------
  void selectCity(CityModel city) {
    selectedCity.value = city;
    chipLocations[activeChip.value]!.cityModel = city;
    chipLocations.refresh();
  }

  bool get canClear {
    final model = chipLocations[activeChip.value];
    if (model == null) return false;

    return model.countryModel != null ||
        model.stateModel != null ||
        model.cityModel != null;
  }

  void clearCurrentTab() {
    final chip = activeChip.value;
    final model = chipLocations[chip];

    if (model == null) return;

    // Clear stored model
    model.clear();

    // Clear selected references
    selectedCountry.value = null;
    selectedState.value = null;
    selectedCity.value = null;

    // Clear dependent API lists
    // app.stateList.clear();
    // app.cityList.clear();

    // Refresh UI
    chipLocations.refresh();
  }

  List<Map<String, dynamic>> buildAddressPayload() {
    final List<Map<String, dynamic>> payload = [];

    chipLocations.forEach((chip, location) {
      if (location.countryModel == null ||
          location.stateModel == null) {
        return; // skip incomplete tabs
      }

      payload.add({
        'address_type': addressTypeMap[chip],
        'country_id': location.countryModel!.id,
        'state_id': location.stateModel!.id,
        'city_id': location.cityModel?.id, // nullable
      });
    });

    return payload;
  }

  Future<void> submitAddresses() async {
    CustomLoaderMessage.showLoader(false);
    try {
      final payload = buildAddressPayload();

      if (payload.isEmpty) {
        logger.w('No address data to submit');
        CustomLoaderMessage.hideLoader();
        return;
      }

      // Convert payload to JSON string
      final addressesJsonString = jsonEncode(payload);

      logger.i('Addresses JSON: $addressesJsonString');

      // Update user
      final res = await app.userRepo.updateUser(
        userId: app.userModel.value.id,
        data: {
          'addresses': addressesJsonString,
        },
      );

      if (!res.isSuccess) {
        logger.e('User update failed: ${res.message}');
        CustomLoaderMessage.hideLoader();
        return;
      }

      // Fetch updated user
     await app.getUserDetails();

      CustomLoaderMessage.hideLoader();

    } catch (e, stackTrace) {
      CustomLoaderMessage.hideLoader();
      CustomToastMessage.showToast(e.toString(), ToastType.error);
      logger.e('Submit address error: $e', stackTrace);
    }
  }




  bool get isNextEnabled {
    final model = chipLocations[activeChip.value];
    if (model == null) return false;

    // Country is always required
    if (model.countryModel == null) {
      return false;
    }

    // Wait while city/state loading
    if (app.isStateLoading.value || app.isCityLoading.value) {
      return false;
    }

    // State is required ONLY if states exist
    if (app.stateList.isNotEmpty && model.stateModel == null) {
      return false;
    }

    // City is required ONLY if cities exist
    if (app.cityList.isNotEmpty && model.cityModel == null) {
      return false;
    }

    return true;
  }



}