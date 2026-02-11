import 'dart:io';
import 'dart:async';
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
import '../../core/utils/logger.dart';

class GroupsCtrl extends GetxController {
  final ChatRepo chatRepo;

  GroupsCtrl(this.chatRepo);

  RxList<GroupChatModel> chatList = <GroupChatModel>[].obs;
  RxList<GroupChatModel> filteredChatList = <GroupChatModel>[].obs;
  RxBool isLoading = false.obs;
  RxBool hasNetworkConnection = true.obs;

  final TextEditingController searchController = TextEditingController();

  Timer? _networkCheckTimer;
  Timer? _debounceTimer;

  @override
  void onInit() {
    fetchChatLists();
    _setupSocketListener();
    _setupFCMListener();
    _startNetworkMonitoring();
    super.onInit();
  }

  @override
  void onClose() {
    searchController.dispose();
    _networkCheckTimer?.cancel();
    _debounceTimer?.cancel();
    super.onClose();
  }

  void _startNetworkMonitoring() {
    _networkCheckTimer = Timer.periodic(const Duration(seconds: 2), (_) async {
      final hasNetwork = await _checkNetworkConnection();
      if (hasNetworkConnection.value != hasNetwork) {
        hasNetworkConnection.value = hasNetwork;

        if (hasNetwork) {
          _onNetworkRestored();
        }
      }
    });
  }

  Future<bool> _checkNetworkConnection() async {
    try {
      final result = await InternetAddress.lookup('google.com').timeout(
        const Duration(seconds: 3),
      );
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  void _onNetworkRestored() {
    _debouncedRefresh();
  }

  void _debouncedRefresh() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(seconds: 2), () {
      if (!isLoading.value) {
        _silentRefresh();
      }
    });
  }

  Future<void> _silentRefresh() async {
    try {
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

          _applySearch();
        }
      }
    } catch (e) {
      logger.e('Error in silent refresh: $e');
    }
  }

  void _setupSocketListener() {
    ever(connectSocket.socketData, (data) {
      logger.f('🔌 [SOCKET] Data received in GroupsCtrl: ${data.keys}');

      if (data.containsKey('new_message')) {
        logger.f('📨 [NEW_MESSAGE] Event received in GroupsCtrl');
        final messageData = data['new_message'];

        if (messageData is List && messageData.isNotEmpty) {
          final firstMessage = messageData[0];
          final roomId = firstMessage['room_id'];
          final roomType = firstMessage['room_type'] ?? 2;
          logger.f('📨 [NEW_MESSAGE] Data: room_id=$roomId, room_type=$roomType, sender_id=${firstMessage['sender_id']}');

          if (roomType == 2) {
            _handleNewMessage(firstMessage);
          }
        }
      }

      if (data.containsKey('room_read_update')) {
        logger.f('👁️ [ROOM_READ_UPDATE] Event received in GroupsCtrl');
        final updateData = data['room_read_update'];

        if (updateData is List && updateData.isNotEmpty) {
          final firstUpdate = updateData[0];
          if (firstUpdate is Map) {
            final castedUpdate = Map<String, dynamic>.from(firstUpdate);
            logger.f('👁️ [ROOM_READ_UPDATE] Data: room_id=${castedUpdate['room_id']}, user_id=${castedUpdate['user_id']}');
            _handleRoomReadUpdate(castedUpdate);
          }
        } else if (updateData is Map) {
          final castedUpdate = Map<String, dynamic>.from(updateData);
          logger.f('👁️ [ROOM_READ_UPDATE] Data: room_id=${castedUpdate['room_id']}, user_id=${castedUpdate['user_id']}');
          _handleRoomReadUpdate(castedUpdate);
        }
      }

      if (data.containsKey('message_deleted')) {
        logger.f('🗑️ [MESSAGE_DELETED] Event received in GroupsCtrl');
        final deleteData = data['message_deleted'];

        if (deleteData is List && deleteData.isNotEmpty) {
          final firstDelete = deleteData[0];
          if (firstDelete is Map) {
            final castedDelete = Map<String, dynamic>.from(firstDelete);
            logger.f('🗑️ [MESSAGE_DELETED] Data: room_id=${castedDelete['room_id']}, message_id=${castedDelete['id'] ?? castedDelete['message_id']}');
            _handleMessageDeleted(castedDelete);
          }
        } else if (deleteData is Map) {
          final castedDelete = Map<String, dynamic>.from(deleteData);
          logger.f('🗑️ [MESSAGE_DELETED] Data: room_id=${castedDelete['room_id']}, message_id=${castedDelete['id'] ?? castedDelete['message_id']}');
          _handleMessageDeleted(castedDelete);
        }
      }

      if (data.containsKey('message_edited')) {
        logger.f('✏️ [MESSAGE_EDITED] Event received in GroupsCtrl');
        final editData = data['message_edited'];

        if (editData is List && editData.isNotEmpty) {
          final firstEdit = editData[0];
          if (firstEdit is Map) {
            final castedEdit = Map<String, dynamic>.from(firstEdit);
            logger.f('✏️ [MESSAGE_EDITED] Data: room_id=${castedEdit['room_id']}, message_id=${castedEdit['id'] ?? castedEdit['message_id']}');
            _handleMessageEdited(castedEdit);
          }
        } else if (editData is Map) {
          final castedEdit = Map<String, dynamic>.from(editData);
          logger.f('✏️ [MESSAGE_EDITED] Data: room_id=${castedEdit['room_id']}, message_id=${castedEdit['id'] ?? castedEdit['message_id']}');
          _handleMessageEdited(castedEdit);
        }
      }

      if (data.containsKey('room_created')) {
        logger.f('🆕 [ROOM_CREATED] Event received in GroupsCtrl');
        final roomData = data['room_created'];
        logger.f('🆕 [ROOM_CREATED] Data: $roomData');
      }
    });
  }

  void _setupFCMListener() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      logger.f('🔔 [FCM] Message received in GroupsCtrl');
      logger.f('🔔 [FCM] Data: ${message.data}');

      final type = message.data['type'];

      if (type == 'group_updates' || type == 'new_message') {
        final payloadStr = message.data['payload'];
        if (payloadStr != null) {
          try {
            final payload = jsonDecode(payloadStr);
            final roomId = int.tryParse(payload['room_id']?.toString() ?? '');
            final messageId = int.tryParse(payload['message_id']?.toString() ?? '');
            final senderId = int.tryParse(payload['sender_id']?.toString() ?? '');

            if (roomId != null && messageId != null && senderId != null) {
              logger.w('⚠️ [FCM] Using FCM as fallback to update chat list');

              final messageData = {
                'room_id': roomId,
                'room_type': 2,
                'id': messageId,
                'sender_id': senderId,
                'content': message.notification?.body ?? '',
                'message_type': 1,
                'created_at': DateTime.now().toIso8601String(),
                'f_name': payload['sender_name'] ?? '',
                'l_name': null,
                'profile_img': payload['sender_profile_img'],
              };

              _handleNewMessage(messageData);
            }
          } catch (e) {
            logger.e('❌ [FCM] Error parsing payload: $e');
          }
        }
      }
    });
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
        return;
      }

      ChatEventService.instance.clearMessageEvents(roomId, messageId);

      final eventKey = 'delete-$roomId-$messageId-groups';

      if (!ChatEventService.instance.shouldProcessEvent(eventKey)) {
        logger.w('⚠️ [MESSAGE_DELETED] Duplicate event, skipping');
        return;
      }

      final chatIndex = chatList.indexWhere((chat) => chat.roomId == roomId);

      if (chatIndex != -1) {
        final chat = chatList[chatIndex];

        if (chat.lastMessageId == messageId) {
          logger.f('✅ [MESSAGE_DELETED] Updating last message to deleted');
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
                _silentRefresh();
              }
            });
          }
        }
      }
    } catch (e) {
      logger.e('❌ [MESSAGE_DELETED] Error: $e');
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
        logger.w('⚠️ [MESSAGE_EDITED] Duplicate event, skipping');
        return;
      }

      final chatIndex = chatList.indexWhere((chat) => chat.roomId == roomId);

      if (chatIndex != -1) {
        final chat = chatList[chatIndex];

        if (chat.lastMessageId == messageId) {
          logger.f('✅ [MESSAGE_EDITED] Updating last message content');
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
      logger.e('❌ [MESSAGE_EDITED] Error: $e');
    }
  }

  void _handleNewMessage(Map<String, dynamic> messageData) {
    try {
      final roomId = messageData['room_id'];
      final senderId = messageData['sender_id'];
      final messageId = messageData['id'];
      final currentUserId = app.userModel.value.id;

      final eventKey = 'new-$roomId-$messageId-groups';

      if (!ChatEventService.instance.shouldProcessEvent(eventKey)) {
        logger.w('⚠️ [NEW_MESSAGE] Duplicate event, skipping');
        return;
      }

      final chatIndex = chatList.indexWhere((chat) => chat.roomId == roomId);

      if (chatIndex != -1) {
        final chat = chatList[chatIndex];

        final isMyMessage = senderId == currentUserId;
        final isInActiveRoom = app.currentActiveRoomId == roomId;

        logger.f('🔍 [NEW_MESSAGE] Debug: senderId=$senderId, currentUserId=$currentUserId, activeRoomId=${app.currentActiveRoomId}, roomId=$roomId');
        logger.f('🔍 [NEW_MESSAGE] Debug: isMyMessage=$isMyMessage, isInActiveRoom=$isInActiveRoom');

        int newUnreadCount;
        if (isMyMessage) {
          newUnreadCount = 0;
          logger.f('📊 [NEW_MESSAGE] Sender message, unread: ${chat.unreadCount} → 0');
        } else if (isInActiveRoom) {
          newUnreadCount = 0;
          logger.f('📊 [NEW_MESSAGE] Active room, unread: ${chat.unreadCount} → 0');
        } else {
          newUnreadCount = chat.unreadCount + 1;
          logger.f('📊 [NEW_MESSAGE] Incrementing unread: ${chat.unreadCount} → $newUnreadCount');
        }

        DateTime parsedTime;
        try {
          final timeString = messageData['created_at'];
          parsedTime = timeString is String ? DateTime.parse(timeString) : (timeString is DateTime ? timeString : DateTime.now());
        } catch (e) {
          logger.w('⚠️ [NEW_MESSAGE] Failed to parse time: $e');
          parsedTime = DateTime.now();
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
          lastMessageTime: parsedTime,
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

        logger.f('✅ [NEW_MESSAGE] Chat list updated with unread: $newUnreadCount');
      } else {
        logger.w('⚠️ [NEW_MESSAGE] Room not found, fetching all chats');
        _debouncedRefresh();
      }
    } catch (e) {
      logger.e('❌ [NEW_MESSAGE] Error: $e');
    }
  }

  void _handleRoomReadUpdate(Map<String, dynamic> updateData) {
    try {
      final roomId = updateData['room_id'];
      final userId = updateData['user_id'];
      final currentUserId = app.userModel.value.id;

      if (userId != currentUserId) {
        logger.f('👁️ [ROOM_READ_UPDATE] Ignoring - update is for user $userId, not current user $currentUserId');
        return;
      }

      final chatIndex = chatList.indexWhere((chat) => chat.roomId == roomId);
      if (chatIndex == -1) return;

      final chat = chatList[chatIndex];

      logger.f('👁️ [ROOM_READ_UPDATE] Clearing unread count for room $roomId');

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
        unreadCount: 0,
        isOnline: chat.isOnline,
        lastSeen: chat.lastSeen,
        userProfileImg: chat.userProfileImg,
      );

      chatList[chatIndex] = updatedChat;
      chatList.refresh();
      _applySearch();
      filteredChatList.refresh();

      logger.f('✅ [ROOM_READ_UPDATE] Unread count cleared');
    } catch (e) {
      logger.e('❌ [ROOM_READ_UPDATE] Error: $e');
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