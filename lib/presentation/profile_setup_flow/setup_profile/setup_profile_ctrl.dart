import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/services/init_service.dart';
import 'package:flutter_kinori/data/models/user_interests_model.dart';
import 'package:flutter_kinori/presentation/utils/toast_view.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
// import 'package:get/get.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:intl/intl.dart';

import '../../../core/services/image_picker_service.dart';
import '../../../core/utils/logger.dart';
import '../../utils/custom_toast_and_loader_component.dart';

class SetupProfileCtrl extends GetxController {
  final formKey = GlobalKey<FormState>();

  final fullNameCtrl = TextEditingController();
  final introCtrl = TextEditingController();
  final dobCtrl = TextEditingController();

  final FocusNode fullNameFocusNode = FocusNode();
  final FocusNode introFocusNode = FocusNode();
  final FocusNode dobFocusNode = FocusNode();

  Rx<String> profileImagePath = ''.obs;

  Rx<DateTime?> selectedDob = Rx<DateTime?>(null);
  RxList<UserInterestsModel> selectedInterests = <UserInterestsModel>[].obs;

  void toggleInterest(UserInterestsModel value) {
    selectedInterests.contains(value)
        ? selectedInterests.remove(value)
        : selectedInterests.add(value);
  }

  @override
  Future<void> onInit() async {
    await app.loadUserInterests();
    super.onInit();
  }

  @override
  void onClose() {
    fullNameCtrl.dispose();
    introCtrl.dispose();
    dobCtrl.dispose();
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

  Future<void> selectDob() async {
    final DateTime today = DateTime.now();

    /// Max allowed DOB → user must be at least 13 years old
    final DateTime maxDate =
    DateTime(today.year - 13, today.month, today.day);

    final DateTime? pickedDate = await showDatePicker(
      context: Get.context!,
      initialDate: maxDate,
      firstDate: DateTime(1900),
      lastDate: maxDate,
      helpText: 'Select Date of Birth',
    );

    if (pickedDate != null) {
      selectedDob.value = pickedDate;

      /// Format: DD/MM/YYYY (change if needed)
      dobCtrl.text =
          DateFormat('dd/MM/yyyy').format(selectedDob.value!);
    }
  }

  Future<void> submitProfile() async {

    try {
      if(profileImagePath.value.isEmpty){
        CustomLoaderMessage.hideLoader();
        CustomToastMessage.showToast('Please select profile image', ToastType.error);
        return;
      }

      if (selectedInterests.isEmpty) {
        CustomLoaderMessage.hideLoader();
        CustomToastMessage.showToast('Please select interests', ToastType.error);
        return;
      }

      CustomLoaderMessage.showLoader(false);

      final Map<String, dynamic> payload = {
        'f_name': fullNameCtrl.text.trim(),
        'dob': DateFormat('yyyy-MM-dd').format(selectedDob.value!),
        'short_intro': introCtrl.text.trim(),
        'interests_id': selectedInterests.map((e) => e.id).join(','),
      };

      /// Add image only if selected
      if (profileImagePath.value.isNotEmpty) {
        payload['profile_img'] = await MultipartFile.fromFile(
          profileImagePath.value,
          filename: profileImagePath.value.split('/').last,
        );
      }

      logger.i('Update profile payload: $payload');

      final res = await app.userRepo.updateUser(
        userId: app.userModel().id,
        data: payload,
      );

      if (!res.isSuccess) {
        CustomLoaderMessage.hideLoader();
        throw res.message;
      }

      /// Refresh user data
      await app.getUserDetails();

      CustomLoaderMessage.hideLoader();
      logger.i('User profile updated successfully');
    } catch (e, stackTrace) {
      CustomLoaderMessage.hideLoader();
      logger.e('Submit profile error: $e', stackTrace);
      rethrow;
    }
  }





}
