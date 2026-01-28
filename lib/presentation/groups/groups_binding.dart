import 'package:get/get.dart';

import '../../data/irepository/chat_impl.dart';
import '../../domain/repositories/chat_repo.dart';
import 'groups_ctrl.dart';

class GroupsBinding extends Bindings{
  @override
  void dependencies() {
    ChatRepo chatRepository = Get.put(ChatImpl());
   Get.lazyPut(() => GroupsCtrl(chatRepository));
  }
}