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
  RxSet<int> connectedUserIds = <int>{}.obs;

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

      if (data.containsKey('user_online')) {
        final userId = data['user_online']['user_id'];
        connectedUserIds.add(userId);
        _updateChatListSocketStatus();
      }

      if (data.containsKey('user_offline')) {
        final userId = data['user_offline']['user_id'];
        connectedUserIds.remove(userId);
        _updateChatListSocketStatus();
      }

      if (data.containsKey('new_message')) {
        print('✉️ New message event detected');
        final messageData = data['new_message'];

        if (messageData is List && messageData.isNotEmpty) {
          final firstMessage = messageData[0];
          print(
            '📨 Processing new message for room: ${firstMessage['room_id']}',
          );
          _handleNewMessage(firstMessage);
        }
      }

      if (data.containsKey('room_read_update')) {
        print('👁️ Room read update event detected');
        final updateData = data['room_read_update'];

        if (updateData is Map) {
          final castedUpdate = Map<String, dynamic>.from(updateData);
          print(
            '📖 Processing read update for room: ${castedUpdate['room_id']}',
          );
          _handleRoomReadUpdate(castedUpdate);
        }
      }
    });
  }

  void _updateChatListSocketStatus() {
    chatList.value = chatList.map((chat) {
      final isConnected = connectedUserIds.contains(chat.lastSenderId);
      return chat.copyWith(isSocketConnected: isConnected);
    }).toList();
    _applySearch();
  }

  void _setupFCMListener() {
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

      final chatIndex = chatList.indexWhere((chat) => chat.roomId == roomId);

      if (chatIndex != -1) {
        final chat = chatList[chatIndex];

        final newUnreadCount = senderId != currentUserId
            ? chat.unreadCount + 1
            : chat.unreadCount;

        print(
          '📊 Old unread: ${chat.unreadCount}, New unread: $newUnreadCount',
        );

        final messageBody = payload['body'] ?? '';
        final isConnected = connectedUserIds.contains(senderId);

        final updatedChat = ChatModel(
          roomId: chat.roomId,
          roomType: chat.roomType,
          name: chat.name,
          description: chat.description,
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
          isSocketConnected: isConnected,
          isOnlineStatus: chat.isOnlineStatus,
          lastSeen: chat.lastSeen,
          hometownCity: chat.hometownCity,
          birthplaceCity: chat.birthplaceCity,
          currentCity: chat.currentCity,
          familyCity: chat.familyCity,
        );

        chatList.removeAt(chatIndex);
        chatList.insert(0, updatedChat);

        chatList.refresh();

        print('✅ Chat list updated successfully');

        _applySearch();

        filteredChatList.refresh();
      } else {
        print('⚠️ Chat not found in list, fetching all chats');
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

      final chatIndex = chatList.indexWhere((chat) => chat.roomId == roomId);

      if (chatIndex != -1) {
        final chat = chatList[chatIndex];

        final newUnreadCount = senderId != currentUserId
            ? chat.unreadCount + 1
            : chat.unreadCount;

        final isConnected = connectedUserIds.contains(senderId);

        final updatedChat = ChatModel(
          roomId: chat.roomId,
          roomType: chat.roomType,
          name: chat.name,
          description: chat.description,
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
          isSocketConnected: isConnected,
          isOnlineStatus: chat.isOnlineStatus,
          lastSeen: chat.lastSeen,
          hometownCity: chat.hometownCity,
          birthplaceCity: chat.birthplaceCity,
          currentCity: chat.currentCity,
          familyCity: chat.familyCity,
        );

        chatList.removeAt(chatIndex);
        chatList.insert(0, updatedChat);

        chatList.refresh();

        _applySearch();

        filteredChatList.refresh();
      } else {
        fetchChatLists();
      }
    } catch (e) {}
  }

  void _handleRoomReadUpdate(Map<String, dynamic> updateData) {
    try {
      final roomId = updateData['room_id'];
      final userId = updateData['user_id'];
      final currentUserId = app.userModel.value.id;

      if (userId == currentUserId) return;

      final chatIndex = chatList.indexWhere((chat) => chat.roomId == roomId);

      if (chatIndex != -1) {
        final chat = chatList[chatIndex];
        final isConnected = connectedUserIds.contains(chat.lastSenderId);

        final updatedChat = ChatModel(
          roomId: chat.roomId,
          roomType: chat.roomType,
          name: chat.name,
          description: chat.description,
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
          unreadCount: 0,
          isSocketConnected: isConnected,
          isOnlineStatus: chat.isOnlineStatus,
          lastSeen: chat.lastSeen,
          hometownCity: chat.hometownCity,
          birthplaceCity: chat.birthplaceCity,
          currentCity: chat.currentCity,
          familyCity: chat.familyCity,
        );

        chatList[chatIndex] = updatedChat;

        chatList.refresh();

        _applySearch();

        filteredChatList.refresh();
      }
    } catch (e) {}
  }

  Future<void> fetchChatLists() async {
    try {
      isLoading.value = true;

      final queryParams = {'room_type': 1, 'skip': 0, 'limit': 100};

      final response = await chatRepo.getChatLists(queryParams: queryParams);

      if (response.isSuccess && response.data != null) {
        if (response.data is List) {
          chatList.value = (response.data as List).map((json) {
            final chat = ChatModel.fromJson(json);
            final isConnected = connectedUserIds.contains(chat.lastSenderId);
            return chat.copyWith(isSocketConnected: isConnected);
          }).toList();

          filteredChatList.value = chatList;
        }
      } else {
        CustomToastMessage.showToast(response.message, ToastType.error);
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
    if (query.trim().isEmpty) {
      filteredChatList.value = chatList;
    } else {
      filteredChatList.value = chatList
          .where(
            (chat) =>
                chat.displayName.toLowerCase().contains(query.toLowerCase()) ||
                chat.lastMessage.toLowerCase().contains(query.toLowerCase()),
          )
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
