import 'package:flutter/material.dart';
import 'package:flutter_kinori/presentation/chat/chat_ctrl.dart';
import 'package:get/get.dart';

import '../utils/main_scaffold.dart';

class ChatScr extends StatelessWidget {
  ChatScr({super.key});

   final ChatCtrl c = Get.find<ChatCtrl>();

  @override
  Widget build(BuildContext context) {
    return MainScaffold(body: Center(child: Text('Under Development')));
  }
}
