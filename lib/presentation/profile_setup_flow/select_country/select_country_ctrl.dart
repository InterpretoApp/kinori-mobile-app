import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/utils/logger.dart';
import 'package:get/get.dart';
import '../../../data/models/location_model.dart';

class SelectCountryCtrl extends GetxController {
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
}

