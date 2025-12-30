import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../domain/repositories/auth_repo.dart';

class SignUpCtrl extends GetxController {
  final AuthRepo authRepo;
  SignUpCtrl(this.authRepo);
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final confirmPasswordCtrl = TextEditingController();

  final emailFocus = FocusNode();
  final passwordFocus = FocusNode();
  final confirmPasswordFocus = FocusNode();

  RxBool isTermsAccepted = false.obs;

  void onSignUp() {
    // TODO: Sign up API call
  }

  void onGoogleSignUp() {
    // TODO
  }

  void onAppleSignUp() {
    // TODO
  }

  @override
  void onClose() {
    emailCtrl.dispose();
    passwordCtrl.dispose();
    confirmPasswordCtrl.dispose();
    emailFocus.dispose();
    passwordFocus.dispose();
    confirmPasswordFocus.dispose();
    super.onClose();
  }
}
