import 'package:flutter/material.dart';
import 'package:get/get.dart';

class HomeCtrl extends GetxController{}

/*class HomeCtrl extends GetxController {
  RxInt selectedFilter = 0.obs;
  RxInt viewType = 0.obs; // 0 = List, 1 = Map

  late PageController pageController;

  @override
  void onInit() {
    pageController = PageController(initialPage: viewType.value);
    super.onInit();
  }

  void changeView(int index) {
    viewType.value = index;
    pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void onPageChanged(int index) {
    viewType.value = index;
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}*/

