import 'package:flutter_kinori/data/irepository/profile_impl.dart';
import 'package:flutter_kinori/domain/repositories/profile_repo.dart';
import 'package:flutter_kinori/presentation/profile/pages/safety_mode/safety_mode_ctrl.dart';
import 'package:get/get.dart';

class SafetyModeBinding extends Bindings {
  @override
  void dependencies() {
    ProfileRepository profileRepository = Get.put(ProfileImpl());
    Get.lazyPut(() => SafetyModeCtrl(profileRepository));
  }
}