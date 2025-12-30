import 'package:flutter_kinori/presentation/auth/forgot_password/forgot_password_ctrl.dart';
import 'package:flutter_kinori/presentation/auth/login/login_ctrl.dart';
import 'package:get/get.dart';

class ForgotPasswordBinding extends Bindings{

  @override
  void dependencies() {
    Get.lazyPut(() => ForgotPasswordCtrl());
  }
}