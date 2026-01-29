import 'dart:convert';

import 'package:flutter/animation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/constants/string_constants.dart';
import '../../../../core/services/init_service.dart';
import '../../../../core/utils/logger.dart';
import '../../../../data/models/city_model.dart';
import '../../../../data/models/country_model.dart';
import '../../../../data/models/location_model.dart';
import '../../../../data/models/state_model.dart';
import '../../../utils/custom_toast_and_loader_component.dart';
import '../../../utils/toast_view.dart';

class EditLocationAndAddressCtrl extends GetxController{
  final PageController pageController = PageController();

  RxInt currentStep = 0.obs;
  final int totalSteps = 2;

  void next() {
    if (currentStep.value < totalSteps - 1) {
      currentStep.value++;
      pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void back() {
    if (currentStep.value > 0) {
      currentStep.value--;
      pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void onPageChanged(int index) {
    currentStep.value = index;
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}