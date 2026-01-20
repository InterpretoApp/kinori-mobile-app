import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/api_response_constants.dart';
import 'package:flutter_kinori/domain/repositories/auth_repo.dart';
import 'package:flutter_kinori/presentation/utils/custom_toast_and_loader_component.dart';
import 'package:flutter_kinori/presentation/utils/toast_view.dart';
import 'package:get/get.dart';

import '../../../../core/utils/logger.dart';

class ChangePasswordCtrl extends GetxController {
  final AuthRepo authRepo;

  ChangePasswordCtrl({required this.authRepo});

  final formKey = GlobalKey<FormState>();

  final oldPasswordCtrl = TextEditingController();
  final newPasswordCtrl = TextEditingController();
  final confirmPasswordCtrl = TextEditingController();

  final oldPasswordFocus = FocusNode();
  final newPasswordFocus = FocusNode();
  final confirmPasswordFocus = FocusNode();

  Future<void> changePassword() async {
    CustomLoaderMessage.showLoader(false);
    try {
      Map<String, dynamic> data = {
        'current_password': oldPasswordCtrl.text,
        'new_password': newPasswordCtrl.text,
      };
      ApiResponse response = await authRepo.changePasswordApi(data: data);

      if (response.isSuccess) {
        CustomLoaderMessage.hideLoader();
        CustomToastMessage.showToast(response.message, ToastType.success);
        Get.back();
      } else {
        CustomLoaderMessage.hideLoader();
        CustomToastMessage.showToast(response.message, ToastType.error);
      }
    } catch (e) {
      logger.i('change password error $e');
      CustomToastMessage.showToast(e.toString(), ToastType.error);
      CustomLoaderMessage.hideLoader();
    }
  }
}
