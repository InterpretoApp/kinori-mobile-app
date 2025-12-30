import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/routes/app_routes.dart';
import 'package:flutter_kinori/domain/repositories/auth_repo.dart';
import 'package:get/get.dart';

class LoginCtrl extends GetxController {
  final AuthRepo authRepo;
  LoginCtrl(this.authRepo);

  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();

  final emailFocus = FocusNode();
  final passwordFocus = FocusNode();

  @override
  void onInit() {
    if (kDebugMode) {
      emailCtrl.text = 'namrata.kacha@equitysoft.in';
      passwordCtrl.text = 'Qwerty@123';
    }
    super.onInit();
  }


  @override
  void onClose() {
    emailCtrl.dispose();
    passwordCtrl.dispose();
    emailFocus.dispose();
    passwordFocus.dispose();
    super.onClose();
  }

  void onEmailLogin() {
    Get.offAllNamed(AppRoutes.profileSetupFlowScr);
  }

  void onGoogleLogin() {
    // TODO: Google login
  }

  void onAppleLogin() {
    // TODO: Apple login
  }
}
