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
import '../../utils/custom_toast_and_loader_component.dart';

class CreateGroupCtrl extends GetxController {
  final formKey = GlobalKey<FormState>();

  final groupNameCtrl = TextEditingController();
  final descriptionCtrl = TextEditingController();

  final FocusNode groupNameFocusNode = FocusNode();
  final FocusNode descriptionFocusNode = FocusNode();

  Rx<String> groupImagePath = ''.obs;

  @override
  void onInit() {
    super.onInit();
  }

  Future<void> selectGroupImage() async {
    final File? image = await ImagePickerService.instance.pickImageWithChoice(
      context: Get.context!,
      enableCrop: true,
      cropStyle: CropStyle.circle,
    );

    if (image != null) {
      groupImagePath.value = image.path;
    }
  }

  @override
  void onClose() {
    groupNameCtrl.dispose();
    descriptionCtrl.dispose();
    super.onClose();
  }
}
