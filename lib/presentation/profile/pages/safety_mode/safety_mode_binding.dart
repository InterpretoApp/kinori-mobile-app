import 'package:flutter_kinori/presentation/profile/pages/safety_mode/safety_mode_ctrl.dart';
import 'package:get/get.dart';

class SafetyModeBinding extends Bindings{
  @override
  void dependencies() {
    Get.lazyPut(() => SafetyModeCtrl());
  }
}