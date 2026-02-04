import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/string_constants.dart';
import 'package:flutter_kinori/core/services/init_service.dart';
import 'package:flutter_kinori/core/services/socket_service.dart';
import 'package:flutter_kinori/data/models/group_chat_model.dart';
import 'package:flutter_kinori/domain/repositories/chat_repo.dart';
import 'package:flutter_kinori/presentation/utils/custom_toast_and_loader_component.dart';
import 'package:flutter_kinori/presentation/utils/toast_view.dart';
import 'package:get/get.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'dart:convert';

import '../../core/services/chat_event_service.dart';

class GroupsCtrl extends GetxController {
  final ChatRepo chatRepo;

  GroupsCtrl(this.chatRepo);

  RxList<GroupChatModel> chatList = <GroupChatModel>[].obs;
  RxList<GroupChatModel> filteredChatList = <GroupChatModel>[].obs;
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
      print('📩 Socket data received in GroupsCtrl: ${data.keys}');

      if (data.containsKey('new_message')) {
        print('✉️ New message event detected');
        final messageData = data['new_message'];

        if (messageData is List && messageData.isNotEmpty) {
          final firstMessage = messageData[0];
          final roomId = firstMessage['room_id'];
          final roomType = firstMessage['room_type'] ?? 2;

          print('📨 Processing new message for room: $roomId, type: $roomType');

          if (roomType == 2) {
            _handleNewMessage(firstMessage);
          }
        }
      }

      if (data.containsKey('room_read_update')) {
        print('👁️ Room read update event detected');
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
        print('🗑️ MESSAGE DELETED EVENT RECEIVED IN GROUPSCTRL');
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
        print('✏️ MESSAGE EDITED EVENT RECEIVED IN GROUPSCTRL');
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

  void _setupFCMListener() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('🔔 FCM message received in GroupsCtrl: ${message.data}');

      final type = message.data['type'];

      if (type == 'group_updates' || type == 'new_message') {
        try {
          final payload = jsonDecode(message.data['payload']);
          print('📬 FCM new message payload: $payload');

          final roomId = int.parse(payload['room_id'].toString());
          final roomType = int.tryParse(payload['room_type']?.toString() ?? '2') ?? 2;

          if (roomType == 2 && app.currentActiveRoomId != roomId) {
            _handleFCMNewMessage(payload, message.notification?.body);
          }
        } catch (e) {
          print('❌ Error parsing FCM payload: $e');
        }
      }
    });
  }


  void _handleFCMNewMessage(Map<String, dynamic> payload, String? notificationBody) {
    try {
      final roomId = int.parse(payload['room_id'].toString());
      final senderId = int.parse(payload['sender_id'].toString());
      final messageId = int.parse(payload['message_id'].toString());
      final currentUserId = app.userModel.value.id;

      print('🔄 Updating chat list for room: $roomId');

      final chatIndex = chatList.indexWhere((chat) => chat.roomId == roomId);

      if (chatIndex != -1) {
        final chat = chatList[chatIndex];

        final isMyMessage = senderId == currentUserId;
        final isInActiveRoom = app.currentActiveRoomId == roomId;

        int newUnreadCount;
        if (isMyMessage) {
          newUnreadCount = 0;
        } else if (isInActiveRoom) {
          newUnreadCount = 0;
        } else {
          newUnreadCount = chat.unreadCount + 1;
        }

        print('📊 Old unread: ${chat.unreadCount}, New unread: $newUnreadCount');

        final messageBody = notificationBody ?? payload['body'] ?? '';

        final updatedChat = GroupChatModel(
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
          isOnline: chat.isOnline,
          lastSeen: chat.lastSeen,
          userProfileImg: chat.userProfileImg,
        );

        chatList.removeAt(chatIndex);
        chatList.insert(0, updatedChat);

        chatList.refresh();

        print('✅ Chat list updated successfully');

        _applySearch();

        filteredChatList.refresh();
      } else {
        print('⚠️ Room not found in list, fetching all chats');
        fetchChatLists();
      }
    } catch (e) {
      print('❌ Error handling FCM new message: $e');
    }
  }

  /*void _handleMessageDeleted(Map<String, dynamic> deleteData) {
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
        return;
      }

      final eventKey = 'delete-$roomId-$messageId-groups';

      if (!ChatEventService.instance.shouldProcessEvent(eventKey)) {
        return;
      }

      final chatIndex = chatList.indexWhere((chat) => chat.roomId == roomId);

      if (chatIndex != -1) {
        final chat = chatList[chatIndex];

        if (chat.lastMessageId == messageId) {
          if (app.currentActiveRoomId != roomId) {
            ChatEventService.instance.scheduleRefresh(() {
              if (!isLoading.value) {
                fetchChatLists();
              }
            });
          }
        }
      }
    } catch (e) {
      print('❌ Error handling message deleted in groups: $e');
    }
  }*/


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
        return;
      }

      ChatEventService.instance.clearMessageEvents(roomId, messageId);

      final eventKey = 'delete-$roomId-$messageId-groups';

      if (!ChatEventService.instance.shouldProcessEvent(eventKey)) {
        return;
      }

      final chatIndex = chatList.indexWhere((chat) => chat.roomId == roomId);

      if (chatIndex != -1) {
        final chat = chatList[chatIndex];

        if (chat.lastMessageId == messageId) {
          final updatedChat = GroupChatModel(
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
            isOnline: chat.isOnline,
            lastSeen: chat.lastSeen,
            userProfileImg: chat.userProfileImg,
          );

          chatList[chatIndex] = updatedChat;
          chatList.refresh();
          _applySearch();
          filteredChatList.refresh();

          if (app.currentActiveRoomId != roomId) {
            ChatEventService.instance.scheduleRefresh(() {
              if (!isLoading.value) {
                fetchChatLists();
              }
            });
          }
        }
      }
    } catch (e) {
      print('❌ Error handling message deleted in groups: $e');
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

      final eventKey = 'edit-$roomId-$messageId-groups';

      if (!ChatEventService.instance.shouldProcessEvent(eventKey)) {
        return;
      }

      final chatIndex = chatList.indexWhere((chat) => chat.roomId == roomId);

      if (chatIndex != -1) {
        final chat = chatList[chatIndex];

        if (chat.lastMessageId == messageId) {
          final updatedChat = GroupChatModel(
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
            isOnline: chat.isOnline,
            lastSeen: chat.lastSeen,
            userProfileImg: chat.userProfileImg,
          );

          chatList[chatIndex] = updatedChat;
          chatList.refresh();
          _applySearch();
          filteredChatList.refresh();
        }
      }
    } catch (e) {
      print('❌ Error handling message edited in groups: $e');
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

        final isMyMessage = senderId == currentUserId;
        final isInActiveRoom = app.currentActiveRoomId == roomId;

        int newUnreadCount;
        if (isMyMessage) {
          newUnreadCount = 0;
        } else if (isInActiveRoom) {
          newUnreadCount = 0;
        } else {
          newUnreadCount = chat.unreadCount + 1;
        }

        final updatedChat = GroupChatModel(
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
          isOnline: chat.isOnline,
          lastSeen: chat.lastSeen,
          userProfileImg: chat.userProfileImg,
        );

        chatList.removeAt(chatIndex);
        chatList.insert(0, updatedChat);
        chatList.refresh();
        _applySearch();
        filteredChatList.refresh();
      } else {
        fetchChatLists();
      }
    } catch (e) {
      print('❌ Error handling new message: $e');
    }
  }

  void _handleRoomReadUpdate(Map<String, dynamic> updateData) {
    try {
      final roomId = updateData['room_id'];
      final userId = updateData['user_id'];
      final currentUserId = app.userModel.value.id;

      final chatIndex = chatList.indexWhere((chat) => chat.roomId == roomId);

      if (chatIndex != -1) {
        final chat = chatList[chatIndex];

        final updatedChat = GroupChatModel(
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
          unreadCount: userId == currentUserId ? 0 : chat.unreadCount,
          isOnline: chat.isOnline,
          lastSeen: chat.lastSeen,
          userProfileImg: chat.userProfileImg,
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

      final queryParams = {
        'skip': 0,
        'limit': 100,
      };

      final response = await chatRepo.getChatLists(queryParams: queryParams);

      if (response.isSuccess && response.data != null) {
        if (response.data is List) {
          chatList.value = (response.data as List)
              .map((json) => GroupChatModel.fromJson(json))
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
    if (query.trim().isEmpty) {
      filteredChatList.value = chatList;
    } else {
      filteredChatList.value = chatList
          .where((chat) =>
      chat.displayName.toLowerCase().contains(query.toLowerCase()) ||
          (chat.lastMessage?.toLowerCase().contains(query.toLowerCase()) ?? false))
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