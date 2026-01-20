import 'package:flutter_kinori/presentation/profile/pages/change_password/change_password_ctrl.dart';
import 'package:get/get.dart';

class ChangePasswordBinding extends Bindings{
  @override
  void dependencies() {
    Get.lazyPut(() => ChangePasswordCtrl());
  }
}