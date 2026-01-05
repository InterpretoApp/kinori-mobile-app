import 'package:flutter_kinori/presentation/profile/pages/edit_profile/edit_profile_ctrl.dart';
import 'package:get/get.dart';

class EditProfileBinding extends Bindings{

  @override
  void dependencies() {
    Get.lazyPut(() => EditProfileCtrl());
  }
}