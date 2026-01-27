import 'package:flutter_kinori/data/irepository/chat_impl.dart';
import 'package:flutter_kinori/domain/repositories/chat_repo.dart';
import 'package:flutter_kinori/presentation/chat/chat_ctrl.dart';
import 'package:get/get.dart';

class ChatBinding extends Bindings {
  @override
  void dependencies() {
    ChatRepo chatRepository = Get.put(ChatImpl());
    Get.lazyPut(() => ChatCtrl(chatRepository));
  }
}