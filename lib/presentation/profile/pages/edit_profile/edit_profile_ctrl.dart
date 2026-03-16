import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/string_constants.dart';
import 'package:flutter_kinori/core/routes/app_routes.dart';
import 'package:flutter_kinori/data/models/user_model.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:intl/intl.dart';

import '../../../../core/services/image_picker_service.dart';
import '../../../../core/services/init_service.dart';
import '../../../../core/utils/logger.dart';
import '../../../../data/models/user_interests_model.dart';
import '../../../utils/custom_toast_and_loader_component.dart';
import '../../../utils/date_picker_dialog.dart';
import '../../../utils/toast_view.dart';

class EditProfileCtrl extends GetxController {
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
  UserModel userModel = UserModel();

  @override
  void onInit() {
    super.onInit();
    init();
  }

  Future<void> init() async {
    if(app.userModel().status ==2){
      CustomToastMessage.showToast('Your account is deactivated. You cannot edit profile.', ToastType.error);
      app.logout();
      return;
    }
    _prefillUserData();


  }

  void _prefillUserData() {
    final user = app.userModel();

    fullNameCtrl.text = user.fName;
    introCtrl.text = user.shortIntro;

    if (user.dob.isNotEmpty) {
      selectedDob.value = DateTime.parse(user.dob);
      dobCtrl.text = DateFormat('dd/MM/yyyy').format(selectedDob.value!);
    }

   profileImagePath.value = user.profileImageUrl;

    /// map interests ids to model
    selectedInterests.assignAll(
      app.userInterestsList.where(
            (e) => user.interestsId.split(',').contains(e.id.toString()),
      ),
    );
  }

  void toggleInterest(UserInterestsModel value) {
    selectedInterests.contains(value)
        ? selectedInterests.remove(value)
        : selectedInterests.add(value);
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
    final DateTime maxDate = DateTime(today.year - 13, today.month, today.day);

    final DateTime? pickedDate = await showDialog<DateTime>(
      context: Get.context!,
      builder: (context) {
        return CommonDatePickerDialog(
          initialDate: maxDate,
          firstDate: DateTime(1900),
          lastDate: maxDate,
        );
      },
    );

    if (pickedDate != null) {
      selectedDob.value = pickedDate;
      dobCtrl.text = DateFormat('dd/MM/yyyy').format(selectedDob.value!);
    }
  }

  Future<void> saveChanges() async {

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

      CustomLoaderMessage.showLoader(true);

      final Map<String, dynamic> payload = {
        'f_name': fullNameCtrl.text.trim(),
        'dob': DateFormat('yyyy-MM-dd').format(selectedDob.value!),
        'short_intro': introCtrl.text.trim(),
        'interests_id': selectedInterests.map((e) => e.id).join(','),
      };

      /// Upload image ONLY if it's a local file
      if (profileImagePath.value.isNotEmpty &&
          !profileImagePath.value.startsWith('http')) {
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
      CustomToastMessage.showToast(StrConst.successProfileUpdate.tr, ToastType.success);
      Get.back();

      CustomLoaderMessage.hideLoader();
      logger.i('User profile updated successfully');
    } catch (e, stackTrace) {
      CustomLoaderMessage.hideLoader();
      logger.e('Submit profile error: $e', stackTrace);
      rethrow;
    }
  }

  @override
  void onClose() {
    fullNameCtrl.dispose();
    introCtrl.dispose();
    dobCtrl.dispose();
    super.onClose();
  }
}
