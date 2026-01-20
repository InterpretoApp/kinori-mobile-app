import 'package:flutter/material.dart';
import 'package:flutter_kinori/domain/repositories/auth_repo.dart';
import 'package:get/get.dart';

import '../../../core/constants/api_response_constants.dart';
import '../../../core/utils/logger.dart';
import '../../utils/custom_toast_and_loader_component.dart';
import '../../utils/toast_view.dart';

class ForgotPasswordCtrl extends GetxController {
  final AuthRepo authRepo;
  ForgotPasswordCtrl(this.authRepo);

  final formKey = GlobalKey<FormState>();

  final emailCtrl = TextEditingController();

  final emailFocus = FocusNode();

  @override
  void onClose() {
    emailCtrl.dispose();
    emailFocus.dispose();
    super.onClose();
  }

  void forgotPasswordSendMail() async {
    CustomLoaderMessage.showLoader(false);

    try {
      ApiResponse response = await authRepo.forgotPasswordApi(
          email: emailCtrl.text);
      if (response.isSuccess) {
        CustomLoaderMessage.hideLoader();
        CustomToastMessage.showToast(response.message, ToastType.success);
        Get.back();
      } else {
        CustomLoaderMessage.hideLoader();
        CustomToastMessage.showToast(response.message, ToastType.error);
      }
    } catch (e) {
      logger.i('forgot password error $e');
      CustomToastMessage.showToast(e.toString(), ToastType.error);
      CustomLoaderMessage.hideLoader();
    }
  }
}
