/*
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
*/
import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/string_constants.dart';
import 'package:flutter_kinori/core/services/init_service.dart';
import 'package:flutter_kinori/core/services/socket_service.dart';
import 'package:flutter_kinori/data/models/chat_model.dart';
import 'package:flutter_kinori/domain/repositories/chat_repo.dart';
import 'package:flutter_kinori/presentation/utils/custom_toast_and_loader_component.dart';
import 'package:flutter_kinori/presentation/utils/toast_view.dart';
import 'package:get/get.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'dart:convert';

class ChatCtrl extends GetxController {
  final ChatRepo chatRepo;

  ChatCtrl(this.chatRepo);

  RxList<ChatModel> chatList = <ChatModel>[].obs;
  RxList<ChatModel> filteredChatList = <ChatModel>[].obs;
  RxBool isLoading = false.obs;

  final TextEditingController searchController = TextEditingController();

  @override
  void onInit() {
    fetchChatLists();
    _setupSocketListener();
    _setupFCMListener();
    super.onInit();
  }

  @override
  void onClose() {
    searchController.dispose();
    super.onClose();
  }

  void _setupSocketListener() {
    ever(connectSocket.socketData, (data) {
      print('📩 Socket data received in ChatCtrl: ${data.keys}');

      // Handle new message event
      if (data.containsKey('new_message')) {
        print('✉️ New message event detected');
        final messageData = data['new_message'];

        if (messageData is List && messageData.isNotEmpty) {
          final firstMessage = messageData[0];
          print('📨 Processing new message for room: ${firstMessage['room_id']}');
          _handleNewMessage(firstMessage);
        }
      }

      // Handle room read update event
      if (data.containsKey('room_read_update')) {
        print('👁️ Room read update event detected');
        final updateData = data['room_read_update'];

        if (updateData is Map) {
          final castedUpdate = Map<String, dynamic>.from(updateData);
          print('📖 Processing read update for room: ${castedUpdate['room_id']}');
          _handleRoomReadUpdate(castedUpdate);
        }
      }
    });
  }

  void _setupFCMListener() {
    // Listen to foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('🔔 FCM message received in ChatCtrl: ${message.data}');

      if (message.data['type'] == 'new_message') {
        try {
          final payload = jsonDecode(message.data['payload']);
          print('📬 FCM new message payload: $payload');

          _handleFCMNewMessage(payload);
        } catch (e) {
          print('❌ Error parsing FCM payload: $e');
        }
      }
    });
  }

  void _handleFCMNewMessage(Map<String, dynamic> payload) {
    try {
      final roomId = int.parse(payload['room_id'].toString());
      final senderId = int.parse(payload['sender_id'].toString());
      final messageId = int.parse(payload['message_id'].toString());
      final currentUserId = app.userModel.value.id;

      print('🔄 Updating chat list for room: $roomId');

      // Find the chat in the list
      final chatIndex = chatList.indexWhere((chat) => chat.roomId == roomId);

      if (chatIndex != -1) {
        final chat = chatList[chatIndex];

        // Only increment unread count if message is from other user
        final newUnreadCount = senderId != currentUserId
            ? chat.unreadCount + 1
            : chat.unreadCount;

        print('📊 Old unread: ${chat.unreadCount}, New unread: $newUnreadCount');

        // Get message body from notification
        final messageBody = payload['body'] ?? '';

        // Update chat details
        final updatedChat = ChatModel(
          roomId: chat.roomId,
          roomType: chat.roomType,
          name: chat.name,
          groupCoverImage: chat.groupCoverImage,
          createdAt: chat.createdAt,
          memberStatus: chat.memberStatus,
          lastMessageId: messageId,
          lastMessage: messageBody,
          lastMessageType: 1,
          lastMessageTime: DateTime.now().toIso8601String(),
          lastSenderId: senderId,
          senderFName: payload['sender_name'] ?? '',
          senderLName: null,
          senderProfileImg: payload['sender_profile_img'],
          unreadCount: newUnreadCount,
        );

        // Remove old and add updated chat at top
        chatList.removeAt(chatIndex);
        chatList.insert(0, updatedChat);

        // Force refresh the observable
        chatList.refresh();

        print('✅ Chat list updated successfully');

        // Update filtered list if search is active
        _applySearch();

        // Force refresh filtered list
        filteredChatList.refresh();
      } else {
        print('⚠️ Chat not found in list, fetching all chats');
        // New chat room - refresh the entire list
        fetchChatLists();
      }
    } catch (e) {
      print('❌ Error handling FCM new message: $e');
    }
  }

  void _handleNewMessage(Map<String, dynamic> messageData) {
    try {
      final roomId = messageData['room_id'];
      final senderId = messageData['sender_id'];
      final currentUserId = app.userModel.value.id;

      // Find the chat in the list
      final chatIndex = chatList.indexWhere((chat) => chat.roomId == roomId);

      if (chatIndex != -1) {
        final chat = chatList[chatIndex];

        // Only increment unread count if message is from other user
        final newUnreadCount = senderId != currentUserId
            ? chat.unreadCount + 1
            : chat.unreadCount;

        // Update chat details
        final updatedChat = ChatModel(
          roomId: chat.roomId,
          roomType: chat.roomType,
          name: chat.name,
          groupCoverImage: chat.groupCoverImage,
          createdAt: chat.createdAt,
          memberStatus: chat.memberStatus,
          lastMessageId: messageData['id'],
          lastMessage: messageData['content'] ?? '',
          lastMessageType: messageData['message_type'],
          lastMessageTime: messageData['created_at'],
          lastSenderId: senderId,
          senderFName: messageData['f_name'] ?? '',
          senderLName: messageData['l_name'],
          senderProfileImg: messageData['profile_img'],
          unreadCount: newUnreadCount,
        );

        // Remove old and add updated chat at top
        chatList.removeAt(chatIndex);
        chatList.insert(0, updatedChat);

        // Force refresh the observable
        chatList.refresh();

        // Update filtered list if search is active
        _applySearch();

        // Force refresh filtered list
        filteredChatList.refresh();
      } else {
        // New chat room - refresh the entire list
        fetchChatLists();
      }
    } catch (e) {
      // Silent fail - don't disrupt user experience
    }
  }

  void _handleRoomReadUpdate(Map<String, dynamic> updateData) {
    try {
      final roomId = updateData['room_id'];
      final userId = updateData['user_id'];
      final currentUserId = app.userModel.value.id;

      // Only update if another user read the messages
      if (userId == currentUserId) return;

      // Find and update the chat
      final chatIndex = chatList.indexWhere((chat) => chat.roomId == roomId);

      if (chatIndex != -1) {
        final chat = chatList[chatIndex];

        // Reset unread count to 0
        final updatedChat = ChatModel(
          roomId: chat.roomId,
          roomType: chat.roomType,
          name: chat.name,
          groupCoverImage: chat.groupCoverImage,
          createdAt: chat.createdAt,
          memberStatus: chat.memberStatus,
          lastMessageId: chat.lastMessageId,
          lastMessage: chat.lastMessage,
          lastMessageType: chat.lastMessageType,
          lastMessageTime: chat.lastMessageTime,
          lastSenderId: chat.lastSenderId,
          senderFName: chat.senderFName,
          senderLName: chat.senderLName,
          senderProfileImg: chat.senderProfileImg,
          unreadCount: 0, // Reset unread count
        );

        chatList[chatIndex] = updatedChat;

        // Force refresh the observable
        chatList.refresh();

        // Update filtered list if search is active
        _applySearch();

        // Force refresh filtered list
        filteredChatList.refresh();
      }
    } catch (e) {
      // Silent fail - don't disrupt user experience
    }
  }

  Future<void> fetchChatLists() async {
    try {
      isLoading.value = true;

      final queryParams = {
        'skip': 0,
        'limit': 100,
      };

      final response = await chatRepo.getChatLists(queryParams: queryParams);

      if (response.isSuccess && response.data != null) {
        if (response.data is List) {
          chatList.value = (response.data as List)
              .map((json) => ChatModel.fromJson(json))
              .toList();

          filteredChatList.value = chatList;
        }
      } else {
        CustomToastMessage.showToast(
          response.message,
          ToastType.error,
        );
      }
    } catch (e) {
      CustomToastMessage.showToast(
        StrConst.somethingWentWrong.tr,
        ToastType.error,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void searchChat(String query) {
    if (query.isEmpty) {
      filteredChatList.value = chatList;
    } else {
      filteredChatList.value = chatList
          .where((chat) =>
      chat.displayName.toLowerCase().contains(query.toLowerCase()) ||
          chat.lastMessage.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }
  }

  void onSearchChanged(String query) {
    searchChat(query);
  }

  void _applySearch() {
    if (searchController.text.isEmpty) {
      filteredChatList.value = chatList;
    } else {
      searchChat(searchController.text);
    }
  }

  Future<void> refreshChatLists() async {
    await fetchChatLists();
  }

  Future<void> refreshChatList() async {
    await refreshChatLists();
  }
}