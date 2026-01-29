import 'package:flutter_kinori/domain/repositories/chat_repo.dart';
import 'package:flutter_kinori/presentation/chat/chat_room/chat_room_ctrl.dart';
import 'package:get/get.dart';

import 'group_chat_room_ctrl.dart';

class GroupChatRoomBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => GroupChatRoomCtrl(Get.find<ChatRepo>()));
  }
}