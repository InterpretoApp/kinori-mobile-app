import 'package:flutter/material.dart';
import 'package:get/get.dart';

class SetLocationCtrl extends GetxController{
  final selectedRadius = 0.obs;
  final addressController = TextEditingController(
    text: 'Apartment 38B, Tower A Green Valley Residency,\nSector 21 Near Metro Station, Gurgaon',
  );

  FocusNode addressFocusNode = FocusNode();


  void selectRadius(int index) {
    selectedRadius.value = index; // 🔥 single selection
  }

}