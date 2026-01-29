import 'package:get/get.dart';

import 'edit_language_ctrl.dart';

class EditLanguageBinding extends Bindings{
  @override
  void dependencies() {
      Get.lazyPut(() => EditLanguageCtrl());
  }
}