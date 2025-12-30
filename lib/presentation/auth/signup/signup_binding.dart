import 'package:flutter_kinori/presentation/auth/signup/signup_ctrl.dart';
import 'package:get/get.dart';

import '../../../data/irepository/auth_impl.dart';
import '../../../domain/repositories/auth_repo.dart';

class SignUpBinding extends Bindings{

  @override
  void dependencies() {
    AuthRepo authRepository = Get.put(AuthImpl());
    Get.lazyPut(() => SignUpCtrl(authRepository));
  }
}