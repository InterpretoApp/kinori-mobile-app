import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_kinori/data/models/user_interests_model.dart';
import 'package:get/get.dart';
import 'package:image_cropper/image_cropper.dart';

import '../../../core/services/image_picker_service.dart';

class SetupProfileCtrl extends GetxController {
  final fullNameCtrl = TextEditingController();
  final introCtrl = TextEditingController();

  final FocusNode fullNameFocusNode = FocusNode();
  final FocusNode introFocusNode = FocusNode();

  Rx<String> profileImagePath = ''.obs;

  final interests = [
    'Culture',
    'Food',
    'Travel',
    'Sports',
    'Arts',
    'Music',
    'Fashion',
    'Tech',
    'Fitness',
    'Nature',
  ];

  RxList<UserInterestsModel> selectedInterests = <UserInterestsModel>[].obs;

  void toggleInterest(UserInterestsModel value) {
    selectedInterests.contains(value)
        ? selectedInterests.remove(value)
        : selectedInterests.add(value);
  }

  @override
  void onClose() {
    fullNameCtrl.dispose();
    introCtrl.dispose();
    super.onClose();
  }

  Future<void> selectProfileImage() async {
    final File? image = await ImagePickerService.instance.pickImageWithChoice(
      context: Get.context!,
      enableCrop: true,
      cropStyle: CropStyle.circle,
    );

    if (image != null) {
      profileImagePath.value = image.path;
    }
  }
}
