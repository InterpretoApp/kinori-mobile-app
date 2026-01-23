import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/chat_message_model.dart';
import '../../../data/models/chat_model.dart';

class ChatRoomCtrl extends GetxController {
  late ChatModel chat;

  RxList<ChatMessageModel> messages = <ChatMessageModel>[].obs;

  final TextEditingController messageController = TextEditingController();

  @override
  void onInit() {
    chat = Get.arguments;
    loadDummyMessages();
    super.onInit();
  }

  void loadDummyMessages() {
    messages.value = [
      ChatMessageModel(
        message: "Hey! So great to finally connect. How’s your week been?",
        time: "10:35 AM",
        isMe: false,
      ),
      ChatMessageModel(
        message:
        "It’s been great, thanks for asking! Super busy but productive. Yours?",
        time: "10:36 AM",
        isMe: true,
      ),
      ChatMessageModel(
        message:
        "Same here! Saw you’re into hiking. Any favorite trails around here?",
        time: "10:37 AM",
        isMe: false,
      ),
      ChatMessageModel(
        message:
        "Oh definitely! We should totally go to Sunset Peak trail sometime. The view is incredible.",
        time: "10:38 AM",
        isMe: true,
      ),
    ];
  }

  void sendMessage() {
    if (messageController.text.trim().isEmpty) return;

    messages.add(
      ChatMessageModel(
        message: messageController.text,
        time: "Now",
        isMe: true,
      ),
    );

    messageController.clear();
  }
}
