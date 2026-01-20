import 'package:flutter_kinori/presentation/profile/pages/change_password/change_password_ctrl.dart';
import 'package:get/get.dart';

import '../../../../data/irepository/auth_impl.dart';
import '../../../../domain/repositories/auth_repo.dart';

class ChangePasswordBinding extends Bindings{
  @override
  void dependencies() {
    AuthRepo authRepository = Get.put(AuthImpl());
    Get.lazyPut(() => ChangePasswordCtrl(authRepo: authRepository));
  }
}