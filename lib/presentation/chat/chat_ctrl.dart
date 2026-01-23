import 'package:get/get.dart';

import '../../data/models/chat_model.dart';

class ChatCtrl extends GetxController {
  RxList<ChatModel> chatList = <ChatModel>[].obs;
  RxList<ChatModel> filteredChatList = <ChatModel>[].obs;

  @override
  void onInit() {
    loadDummyData();
    super.onInit();
  }

  void loadDummyData() {
    chatList.value = [
      ChatModel(
        name: 'Alina Becker',
        lastMessage: 'Yeah, the project is going well...',
        time: '12:10 PM',
        image: 'https://i.pravatar.cc/150?img=1',
        isOnline: true,
      ),
      ChatModel(
        name: 'Mark Johnson',
        lastMessage: 'I’ll send you the file',
        time: 'Yesterday',
        image: 'https://i.pravatar.cc/150?img=2',
      ),
      ChatModel(
        name: 'Sophie Green',
        lastMessage: 'Let’s catch up tomorrow',
        time: '2d ago',
        image: 'https://i.pravatar.cc/150?img=3',
      ),
      ChatModel(
        name: 'David Chen',
        lastMessage: 'Thanks!',
        time: '2d ago',
        image: 'https://i.pravatar.cc/150?img=4',
      ),
    ];

    filteredChatList.assignAll(chatList);
  }

  void searchChat(String query) {
    if (query.isEmpty) {
      filteredChatList.assignAll(chatList);
    } else {
      filteredChatList.assignAll(
        chatList.where(
              (chat) => chat.name.toLowerCase().contains(query.toLowerCase()),
        ),
      );
    }
  }
}
