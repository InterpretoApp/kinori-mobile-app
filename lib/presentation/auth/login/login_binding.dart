import 'package:flutter_kinori/presentation/auth/login/login_ctrl.dart';
import 'package:get/get.dart';

import '../../../data/irepository/auth_impl.dart';
import '../../../domain/repositories/auth_repo.dart';

class LoginBinding extends Bindings{

  @override
  void dependencies() {
    AuthRepo authRepository = Get.put(AuthImpl());
    Get.lazyPut(() => LoginCtrl(authRepository));
  }
}