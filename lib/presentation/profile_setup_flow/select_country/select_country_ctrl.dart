import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/utils/logger.dart';
import 'package:get/get.dart';
import '../../../data/models/location_model.dart';

import '../../../core/services/init_service.dart';
import '../../../data/models/country_model.dart';
import '../../../data/models/state_model.dart';
import '../../../data/models/city_model.dart';

class SelectCountryCtrl extends GetxController {
  final chips = [
    'Hometown',
    'Birthplace',
    'Current City',
    'Family origin country',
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
    'Hometown': 1,
    'Birthplace': 2,
    'Current City': 3,
    'Family origin country': 4,
  };


  @override
  void onInit() {
    super.onInit();
    for (final chip in chips) {
      chipLocations[chip] = LocationModel();
    }
    activeChip.value = chips.first;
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
    app.stateList.clear();
    app.cityList.clear();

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
        'city_id': location.cityModel?.id, // nullable (important)
      });
    });

    return payload;
  }



  bool get isNextEnabled {
    final model = chipLocations[activeChip.value];
    if (model == null) return false;

    // Country & State are always required
    if (model.countryModel == null || model.stateModel == null) {
      return false;
    }

    // If city list is empty → city is NOT required
    if (app.cityList.isEmpty) {
      return true;
    }

    // If cities exist → city must be selected
    return model.cityModel != null;
  }

}


/*class SelectCountryCtrl extends GetxController {
  final chips = [
    'Hometown',
    'Birthplace',
    'Current City',
    'Family origin country',
  ];

  /// Currently selected chip (acts like Tab)
  RxString activeChip = ''.obs;

  Rx<Key> pickerKey = Rx(ValueKey('picker-0'));

  /// Store location per chip
  final RxMap<String, LocationModel>  chipLocations =
      <String, LocationModel>{}.obs;

  @override
  void onInit() {
    super.onInit();

    // Initialize models first
    for (final chip in chips) {
      chipLocations[chip] = LocationModel();
    }

    // Default selected chip
    activeChip.value = chips.first; // Hometown
  }

  /// ================= CHIP SWITCH =================
  void switchChip(String chip) {
    activeChip.value = chip;
    pickerKey.value = ValueKey('picker-$chip'); // Still useful to reset picker UI if needed
  }


  /// ================= CLEAR CURRENT TAB =================
  void clearCurrentTab() {
    final model = chipLocations[activeChip.value]!;
    model.clear();
    pickerKey.value = ValueKey('picker-${DateTime.now().millisecondsSinceEpoch}');
    chipLocations.refresh();
  }

  /// ================= VALIDATION =================
  bool get isNextEnabled {
    final model = chipLocations[activeChip.value];
    if (model == null) return false;
    return model.country.isNotEmpty &&
        model.state.isNotEmpty &&
        model.city.isNotEmpty;
  }

  void printAllSelectedLocations() {
    debugPrint('=== Profile Locations ===');

    for (final chip in chips) {
      final location = chipLocations[chip]!;

      if (location.isValid == false) {
        logger.w('$chip: Not selected');
      } else {
        logger.w('$chip:');
        logger.w('  Country: ${location.country}');
        if (location.state.isNotEmpty) {
          logger.w('  State: ${location.state}');
        }
        if (location.city.isNotEmpty) {
          logger.w('  City: ${location.city}');
        }
      }
    }
  }
}*/

