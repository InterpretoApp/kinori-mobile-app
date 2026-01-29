import 'package:get/get.dart';

import 'edit_location_and_address_ctrl.dart';

class EditLocationAndAddressBinding extends Bindings{

  @override
  void dependencies() {
      Get.lazyPut(() => EditLocationAndAddressCtrl());
  }
}