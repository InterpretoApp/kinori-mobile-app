import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ForgotPasswordCtrl extends GetxController {
  final emailCtrl = TextEditingController();

  final emailFocus = FocusNode();

  @override
  void onClose() {
    emailCtrl.dispose();
    emailFocus.dispose();
    super.onClose();
  }

  void onSendMail() {
    // TODO: API call
  }

}
