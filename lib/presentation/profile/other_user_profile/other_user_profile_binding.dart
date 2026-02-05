import 'package:flutter_kinori/data/irepository/user_impl.dart';
import 'package:flutter_kinori/domain/repositories/user_repo.dart';
import 'package:get/get.dart';

import 'other_user_profile_ctrl.dart';

class OtherUserProfileBinding extends Bindings {
  @override
  void dependencies() {
    UserRepo userRepo = Get.put(UserImpl());
    Get.lazyPut<OtherUserProfileCtrl>(
      () => OtherUserProfileCtrl(userRepo: userRepo),
    );
  }
}
