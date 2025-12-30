import 'package:get/get.dart';

import 'chat_ctrl.dart';

class ChatBinding extends Bindings{
  @override
  void dependencies() {
   Get.lazyPut(() => ChatCtrl());
  }
}