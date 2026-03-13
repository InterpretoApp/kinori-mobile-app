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
  Timer? _debounceTimer;

  @override
  void onInit() {
    logger.i("user_id=${app.userModel.value.id}");
    fetchChatLists();
    _setupSocketListener();
    _setupFCMListener();
    super.onInit();
  }

  @override
  void onClose() {
    // searchController.dispose();
    _socketSubscription?.cancel();
    _fcmSubscription?.cancel();
    _debounceTimer?.cancel();
    super.onClose();
  }

  void _setupSocketListener() {
    _socketSubscription = connectSocket.socketData.stream.listen((data) {
      _handleSocketEvent('user_online', data, (d) => _handleUserStatus(d, true));
      _handleSocketEvent('user_offline', data, (d) => _handleUserStatus(d, false));
      _handleSocketEvent('new_message', data, _handleNewMessage);
      _handleSocketEvent('room_read_update', data, _handleRoomReadUpdate);
      _handleSocketEvent('message_deleted', data, _handleMessageDeleted);
      _handleSocketEvent('message_edited', data, _handleMessageEdited);
    });
  }

  void _handleSocketEvent(String key, Map<dynamic, dynamic> data, Function(Map<String, dynamic>) handler) {
    if (!data.containsKey(key)) return;

    final eventData = data[key];
    Map<String, dynamic>? eventMap;

    if (eventData is List && eventData.isNotEmpty) {
      eventMap = eventData[0] is Map ? Map<String, dynamic>.from(eventData[0]) : null;
    } else if (eventData is Map) {
      eventMap = Map<String, dynamic>.from(eventData);
    }

    if (eventMap != null) handler(eventMap);
  }

  void _handleUserStatus(Map<String, dynamic> data, bool online) {
    final userId = data['user_id'];
    if (online) {
      connectedUserIds.add(userId);
    } else {
      connectedUserIds.remove(userId);
    }
    _updateChatListSocketStatus();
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
      final type = message.data['type'];
      if (type == 'new_message' || type == 'new_messages') {
        try {
          final payload = jsonDecode(message.data['payload']);
          _handleNewMessage({
            'room_id': int.parse(payload['room_id'].toString()),
            'id': int.parse(payload['message_id'].toString()),
            'sender_id': int.parse(payload['sender_id'].toString()),
            'content': payload['body'] ?? '',
            'message_type': 1,
            'created_at': DateTime.now().toIso8601String(),
            'f_name': payload['sender_name'] ?? '',
            'l_name': null,
            'profile_img': payload['sender_profile_img'],
          });
        } catch (_) {}
      }
    });
  }

  void _handleNewMessage(Map<String, dynamic> messageData) {
    try {
      final roomId = messageData['room_id'];
      final senderId = messageData['sender_id'];
      final messageId = messageData['id'];
      final messageType = messageData['message_type'] ?? 1;
      final currentUserId = app.userModel.value.id;

      logger.i("📨 CHAT_CTRL new_message FULL=${messageData.toString()}");

      final eventKey = 'new-$roomId-$messageId-chat';
      if (!ChatEventService.instance.shouldProcessEvent(eventKey)) return;

      final chatIndex = chatList.indexWhere((chat) => chat.roomId == roomId);

      if (chatIndex != -1) {
        final chat = chatList[chatIndex];
        final isMyMessage = senderId != null && senderId == currentUserId;
        final isInActiveRoom = app.currentActiveRoomId == roomId;

        int newUnreadCount;
        if (isMyMessage || isInActiveRoom) {
          newUnreadCount = 0;
        } else {
          newUnreadCount = chat.unreadCount + 1;
        }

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
          lastMessageType: messageType,
          lastMessageTime: messageData['created_at'],
          lastSenderId: senderId ?? chat.lastSenderId,
          senderFName: messageData['f_name'] ?? chat.senderFName,
          senderLName: messageData['l_name'] ?? chat.senderLName,
          senderProfileImg: messageData['profile_img'] ?? chat.senderProfileImg,
          unreadCount: newUnreadCount,
          isSocketConnected: connectedUserIds.contains(senderId ?? chat.lastSenderId),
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

        if (app.currentActiveRoomId != roomId) {
          _scheduleSilentRefresh();
        }
      } else {
        _scheduleSilentRefresh();
      }
    } catch (_) {}
  }

  void _handleMessageDeleted(Map<String, dynamic> deleteData) {
    try {
      final roomId = deleteData['room_id'];
      final messageId = deleteData['id'] ?? deleteData['message_id'];
      if (messageId == null) return;

      ChatEventService.instance.clearMessageEvents(roomId, messageId);

      final eventKey = 'delete-$roomId-$messageId-chat';
      if (!ChatEventService.instance.shouldProcessEvent(eventKey)) return;

      final chatIndex = chatList.indexWhere((chat) => chat.roomId == roomId);
      if (chatIndex == -1) return;

      final chat = chatList[chatIndex];
      if (chat.lastMessageId != messageId) return;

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
        isSocketConnected: connectedUserIds.contains(chat.lastSenderId),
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
        _scheduleSilentRefresh();
      }
    } catch (_) {}
  }

  void _handleMessageEdited(Map<String, dynamic> editData) {
    try {
      final roomId = editData['room_id'];
      final messageId = editData['id'] ?? editData['message_id'];
      final newContent = editData['content'] ?? editData['new_content'] ?? '';
      if (messageId == null) return;

      final eventKey = 'edit-$roomId-$messageId-chat';
      if (!ChatEventService.instance.shouldProcessEvent(eventKey)) return;

      final chatIndex = chatList.indexWhere((chat) => chat.roomId == roomId);
      if (chatIndex == -1) return;

      final chat = chatList[chatIndex];
      if (chat.lastMessageId != messageId) return;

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
        isSocketConnected: connectedUserIds.contains(chat.lastSenderId),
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
    } catch (_) {}
  }

  void _handleRoomReadUpdate(Map<String, dynamic> updateData) {
    try {
      final roomId = updateData['room_id'];
      final userId = updateData['user_id'];
      final currentUserId = app.userModel.value.id;

      if (userId != currentUserId) return;
      if (app.currentActiveRoomId != roomId) return;

      final chatIndex = chatList.indexWhere((chat) => chat.roomId == roomId);
      if (chatIndex == -1) return;

      final chat = chatList[chatIndex];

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
        isSocketConnected: connectedUserIds.contains(chat.lastSenderId),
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
    } catch (_) {}
  }

  void _scheduleSilentRefresh() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(seconds: 2), () {
      if (!isLoading.value) {
        _silentRefresh();
      }
    });
  }

  Future<void> _silentRefresh() async {
    try {
      final queryParams = {'room_type': 1, 'skip': 0, 'limit': 100};
      final response = await chatRepo.getChatLists(queryParams: queryParams);

      if (response.isSuccess && response.data is List) {
        chatList.value = (response.data as List).map((json) {
          final chat = ChatModel.fromJson(json);
          return chat.copyWith(isSocketConnected: connectedUserIds.contains(chat.lastSenderId));
        }).toList();
        _applySearch();
      }
    } catch (_) {}
  }

  Future<void> fetchChatLists() async {
    if (isLoading.value) return;

    try {
      isLoading.value = true;

      final queryParams = {'room_type': 1, 'skip': 0, 'limit': 100};
      final response = await chatRepo.getChatLists(queryParams: queryParams);

      if (response.isSuccess && response.data is List) {
        logger.f("user_id=${app.userModel.value.id}");
        chatList.value = (response.data as List).map((json) {
          final chat = ChatModel.fromJson(json);
          return chat.copyWith(isSocketConnected: connectedUserIds.contains(chat.lastSenderId));
        }).toList();
        filteredChatList.value = chatList;
      } else {
        CustomToastMessage.showToast(response.message, ToastType.error);
      }
    } catch (_) {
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

  Future<void> deleteDirectChat({int? roomId, int? requestId}) async {
    try {
      final response = await chatRepo.deleteDirectChat(roomId: roomId, requestId: requestId);

      if (response.isSuccess) {
        chatList.removeWhere((chat) => chat.roomId == roomId || chat.requestId == requestId);
        chatList.refresh();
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