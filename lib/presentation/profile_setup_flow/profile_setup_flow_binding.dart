import 'package:flutter_kinori/presentation/profile_setup_flow/profile_setup_flow_ctrl.dart';
import 'package:get/get.dart';

class ProfileSetupFlowBinding extends Bindings{
  @override
  void dependencies() {
    Get.lazyPut(() => ProfileSetupFlowCtrl());
  }

}