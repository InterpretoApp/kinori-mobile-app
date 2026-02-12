import 'package:flutter_kinori/presentation/profile/pages/terms_and_privacy/terms_and_policy_ctrl.dart';
import 'package:get/get.dart';
import 'package:flutter_kinori/domain/repositories/user_repo.dart';
import '../../../../data/irepository/user_impl.dart';

class TermsAndPolicyBindings extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<UserRepo>(() => UserImpl(), fenix: true);
    Get.lazyPut(() => TermsAndPolicyCtrl(Get.find<UserRepo>()));
  }
}