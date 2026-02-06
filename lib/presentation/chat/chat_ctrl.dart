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
import 'dart:async';

import '../../core/services/chat_event_service.dart';
import '../../core/utils/logger.dart';

class ChatCtrl extends GetxController {
  final ChatRepo chatRepo;

  ChatCtrl(this.chatRepo);

  RxList<ChatModel> chatList = <ChatModel>[].obs;
  RxList<ChatModel> filteredChatList = <ChatModel>[].obs;
  RxBool isLoading = false.obs;
  RxSet<int> connectedUserIds = <int>{}.obs;

  final TextEditingController searchController = TextEditingController();
  StreamSubscription? _socketSubscription;
  StreamSubscription? _fcmSubscription;

  @override
  void onInit() {
    print('🚀 ChatCtrl onInit called');
    fetchChatLists();
    _setupSocketListener();
    _setupFCMListener();
    super.onInit();
  }

  @override
  void onClose() {
    searchController.dispose();
    _socketSubscription?.cancel();
    _fcmSubscription?.cancel();
    super.onClose();
  }

  void _setupSocketListener() {
    print('🔌 Setting up socket listener in ChatCtrl');

    _socketSubscription = connectSocket.socketData.stream.listen((data) {
      print('🔌 [SOCKET] Data received in ChatCtrl: ${data.keys}');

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
        final messageData = data['new_message'];
        if (messageData is List && messageData.isNotEmpty) {
          final firstMessage = messageData[0];
          _handleNewMessage(firstMessage);
        }
      }

      if (data.containsKey('room_read_update')) {
        final updateData = data['room_read_update'];
        if (updateData is List && updateData.isNotEmpty) {
          final firstUpdate = updateData[0];
          if (firstUpdate is Map) {
            _handleRoomReadUpdate(Map<String, dynamic>.from(firstUpdate));
          }
        } else if (updateData is Map) {
          _handleRoomReadUpdate(Map<String, dynamic>.from(updateData));
        }
      }

      if (data.containsKey('message_deleted')) {
        print('🗑️ MESSAGE DELETED EVENT RECEIVED');
        final deleteData = data['message_deleted'];

        if (deleteData is List && deleteData.isNotEmpty) {
          final firstDelete = deleteData[0];
          if (firstDelete is Map) {
            _handleMessageDeleted(Map<String, dynamic>.from(firstDelete));
          }
        } else if (deleteData is Map) {
          _handleMessageDeleted(Map<String, dynamic>.from(deleteData));
        }
      }

      if (data.containsKey('message_edited')) {
        print('✏️ MESSAGE EDITED EVENT RECEIVED');
        final editData = data['message_edited'];

        if (editData is List && editData.isNotEmpty) {
          final firstEdit = editData[0];
          if (firstEdit is Map) {
            _handleMessageEdited(Map<String, dynamic>.from(firstEdit));
          }
        } else if (editData is Map) {
          _handleMessageEdited(Map<String, dynamic>.from(editData));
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
    _fcmSubscription = FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('📬 FCM received in ChatCtrl - type: ${message.data['type']}');

      final type = message.data['type'];
      if (type == 'new_message' || type == 'new_messages') {
        try {
          final payload = jsonDecode(message.data['payload']);
          print('📦 Processing FCM in ChatCtrl: $payload');

          final roomId = int.parse(payload['room_id'].toString());
          final messageId = int.parse(payload['message_id'].toString());

          final messageData = {
            'room_id': roomId,
            'id': messageId,
            'sender_id': int.parse(payload['sender_id'].toString()),
            'content': payload['body'] ?? '',
            'message_type': 1,
            'created_at': DateTime.now().toIso8601String(),
            'f_name': payload['sender_name'] ?? '',
            'l_name': null,
            'profile_img': payload['sender_profile_img'],
          };

          _handleNewMessage(messageData);
        } catch (e) {
          print('❌ Error parsing FCM payload in ChatCtrl: $e');
        }
      }
    });
  }

  void _handleNewMessage(Map<String, dynamic> messageData) {
    try {
      final roomId = messageData['room_id'];
      final senderId = messageData['sender_id'];
      final messageId = messageData['id'];
      final currentUserId = app.userModel.value.id;

      final eventKey = 'new-$roomId-$messageId-chat';

      if (!ChatEventService.instance.shouldProcessEvent(eventKey)) {
        print('⏭️ Skipping duplicate new message event: $eventKey');
        return;
      }

      final chatIndex = chatList.indexWhere((chat) => chat.roomId == roomId);

      if (chatIndex != -1) {
        final chat = chatList[chatIndex];

        final isMyMessage = senderId == currentUserId;
        final isInActiveRoom = app.currentActiveRoomId == roomId;

        print('🔍 [NEW_MESSAGE] Debug: senderId=$senderId, currentUserId=$currentUserId, activeRoomId=${app.currentActiveRoomId}, roomId=$roomId');
        print('🔍 [NEW_MESSAGE] Debug: isMyMessage=$isMyMessage, isInActiveRoom=$isInActiveRoom');

        int newUnreadCount;
        if (isMyMessage) {
          newUnreadCount = 0;
          print('📊 [NEW_MESSAGE] Sender message, unread: ${chat.unreadCount} → 0');
        } else if (isInActiveRoom) {
          newUnreadCount = 0;
          print('📊 [NEW_MESSAGE] Active room, unread: ${chat.unreadCount} → 0');
        } else {
          newUnreadCount = chat.unreadCount + 1;
          print('📊 [NEW_MESSAGE] Incrementing unread: ${chat.unreadCount} → $newUnreadCount');
        }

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

        print('✅ [NEW_MESSAGE] Chat list updated');
      } else {
        print('⚠️ [NEW_MESSAGE] Room not found, fetching all chats');
        fetchChatLists();
      }
    } catch (e) {
      print('❌ Error handling new message: $e');
    }
  }

  void _handleMessageDeleted(Map<String, dynamic> deleteData) {
    try {
      final int roomId;
      final int messageId;

      if (deleteData.containsKey('room_id') && deleteData.containsKey('id')) {
        roomId = deleteData['room_id'];
        messageId = deleteData['id'];
      } else if (deleteData.containsKey('room_id') && deleteData.containsKey('message_id')) {
        roomId = deleteData['room_id'];
        messageId = deleteData['message_id'];
      } else {
        print('⚠️ Missing room_id or message_id in delete event');
        return;
      }

      ChatEventService.instance.clearMessageEvents(roomId, messageId);

      final eventKey = 'delete-$roomId-$messageId-chat';

      if (!ChatEventService.instance.shouldProcessEvent(eventKey)) {
        print('⏭️ Skipping duplicate delete event: $eventKey');
        return;
      }

      final chatIndex = chatList.indexWhere((chat) => chat.roomId == roomId);

      if (chatIndex != -1) {
        final chat = chatList[chatIndex];

        if (chat.lastMessageId == messageId) {
          print('📝 Updating chat list for deleted message in room $roomId');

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
            lastMessage: StrConst.chatMessageDeleted.tr,
            lastMessageType: chat.lastMessageType,
            lastMessageTime: chat.lastMessageTime,
            lastSenderId: chat.lastSenderId,
            senderFName: chat.senderFName,
            senderLName: chat.senderLName,
            senderProfileImg: chat.senderProfileImg,
            unreadCount: chat.unreadCount,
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

          if (app.currentActiveRoomId != roomId) {
            ChatEventService.instance.scheduleRefresh(() {
              if (!isLoading.value) {
                print('🔄 Fetching chat lists after delete');
                fetchChatLists();
              }
            });
          }
        } else {
          print('ℹ️ Deleted message is not the last message in chat');
        }
      } else {
        print('⚠️ Room $roomId not found in chat list');
      }
    } catch (e) {
      print('❌ Error handling message deleted: $e');
    }
  }

  void _handleMessageEdited(Map<String, dynamic> editData) {
    try {
      final int roomId;
      final int messageId;
      final String newContent;

      if (editData.containsKey('room_id') && editData.containsKey('id')) {
        roomId = editData['room_id'];
        messageId = editData['id'];
        newContent = editData['content'] ?? '';
      } else if (editData.containsKey('room_id') && editData.containsKey('message_id')) {
        roomId = editData['room_id'];
        messageId = editData['message_id'];
        newContent = editData['new_content'] ?? editData['content'] ?? '';
      } else {
        return;
      }

      final eventKey = 'edit-$roomId-$messageId-chat';

      if (!ChatEventService.instance.shouldProcessEvent(eventKey)) {
        return;
      }

      final chatIndex = chatList.indexWhere((chat) => chat.roomId == roomId);

      if (chatIndex != -1) {
        final chat = chatList[chatIndex];

        if (chat.lastMessageId == messageId) {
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
            lastMessage: newContent,
            lastMessageType: chat.lastMessageType,
            lastMessageTime: chat.lastMessageTime,
            lastSenderId: chat.lastSenderId,
            senderFName: chat.senderFName,
            senderLName: chat.senderLName,
            senderProfileImg: chat.senderProfileImg,
            unreadCount: chat.unreadCount,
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

          ChatEventService.instance.clearEvent('delete-$roomId-$messageId-chat');
        }
      }
    } catch (e) {
      print('❌ Error handling message edited: $e');
    }
  }

  void _handleRoomReadUpdate(Map<String, dynamic> updateData) {
    try {
      final roomId = updateData['room_id'];
      final userId = updateData['user_id'];
      final currentUserId = app.userModel.value.id;

      print('👁️ [ROOM_READ_UPDATE] Data: room_id=$roomId, user_id=$userId, currentUserId=$currentUserId');

      if (userId == currentUserId) {
        if (app.currentActiveRoomId != roomId) {
          print('👁️ [ROOM_READ_UPDATE] Ignoring - user is not viewing room $roomId (activeRoomId=${app.currentActiveRoomId})');
          return;
        }
      }

      final chatIndex = chatList.indexWhere((chat) => chat.roomId == roomId);

      if (chatIndex != -1) {
        final chat = chatList[chatIndex];

        if (userId == currentUserId) {
          print('👁️ [ROOM_READ_UPDATE] Clearing unread count for room $roomId');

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

          print('✅ [ROOM_READ_UPDATE] Unread count cleared');
        } else {
          print('👁️ [ROOM_READ_UPDATE] Other user read messages - no action for chat list');
        }
      }
    } catch (e) {
      print('❌ [ROOM_READ_UPDATE] Error: $e');
    }
  }

  Future<void> fetchChatLists() async {
    if (isLoading.value) {
      print('⏭️ Skipping fetchChatLists - already loading');
      return;
    }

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
      // CustomToastMessage.showToast(StrConst.somethingWentWrong.tr, ToastType.error);
    } finally {
      isLoading.value = false;
    }
  }

  void searchChat(String query) {
    if (query.trim().isEmpty) {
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

  Future<void> deleteDirectChat({
    int? roomId,
    int? requestId,
  }) async {
    try {
      final response = await chatRepo.deleteDirectChat(
        roomId: roomId,
        requestId: requestId,
      );

      if (response.isSuccess) {
        chatList.removeWhere(
              (chat) =>
          chat.roomId == roomId ||
              chat.requestId == requestId,
        );

        chatList.refresh();
        refreshChatLists();
        _applySearch();

        CustomToastMessage.showToast(
          response.message ?? StrConst.chatDeletedSuccessfully.tr,
          ToastType.success,
        );
      } else {
        CustomToastMessage.showToast(response.message, ToastType.error);
      }
    } catch (e) {
      logger.e('Delete chat failed: $e');
    }
  }

}