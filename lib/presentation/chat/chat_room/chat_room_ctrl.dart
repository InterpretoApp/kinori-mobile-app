import 'dart:io';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/app_colors.dart';
import 'package:flutter_kinori/core/constants/string_constants.dart';
import 'package:flutter_kinori/core/services/init_service.dart';
import 'package:flutter_kinori/core/services/socket_service.dart';
import 'package:flutter_kinori/data/models/chat_message_model.dart';
import 'package:flutter_kinori/data/models/chat_model.dart';
import 'package:flutter_kinori/domain/repositories/chat_repo.dart';
import 'package:flutter_kinori/presentation/chat/chat_room/report_dialog.dart';
import 'package:flutter_kinori/presentation/utils/custom_toast_and_loader_component.dart';
import 'package:flutter_kinori/presentation/utils/toast_view.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:html_unescape/html_unescape.dart';
import 'dart:async';
import '../../../core/services/chat_event_service.dart';
import '../../../core/utils/logger.dart';
import '../message_queue_service.dart';

class ChatRoomCtrl extends GetxController {
  final ChatRepo chatRepo;
  final HtmlUnescape htmlUnescape = HtmlUnescape();

  ChatRoomCtrl(this.chatRepo);
  bool _isSendingMessage = false;
  ChatMessageModel? _pendingSystemMessage;
  late ChatModel chat;
  RxBool isBlockProcessing = false.obs;
  RxList<ChatMessageModel> messages = <ChatMessageModel>[].obs;
  RxBool isLoading = false.obs;
  RxBool hasMoreMessages = true.obs;
  RxInt currentSkip = 0.obs;
  final int pageLimit = 30;
  RxInt messagesSentCount = 0.obs;
  RxBool showVerificationBanner = false.obs;
  final int verificationMessageThreshold = 5;
  RxInt verificationStatus = 0.obs;
  RxInt lastVerificationMessageCount = 0.obs;
  RxInt isBlockedStatus = 0.obs;
  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();
  final FocusNode messageFocusNode = FocusNode();

  final ImagePicker _imagePicker = ImagePicker();

  Rx<File?> selectedFile = Rx<File?>(null);
  RxInt selectedFileType = 0.obs;

  RxBool isEmojiPickerVisible = false.obs;
  RxBool isRequestPending = false.obs;
  RxBool isRequestSender = false.obs;
  RxBool isProcessingRequest = false.obs;
  RxBool isSendingMessage = false.obs;
  RxBool chatCleared = false.obs;
  RxBool isSocketConnected = true.obs;
  RxBool hasNetworkConnection = true.obs;
  RxInt requestStatus = 0.obs;

  Timer? _networkCheckTimer;
  Timer? _reconnectTimer;
  Timer? _roomJoinRetryTimer;
  Timer? _markAsReadTimer;

  final Set<int> _processedMessageIds = {};
  bool _isRoomJoined = false;
  bool _shouldFetchAfterAccept = false;
  bool _isDisposed = false;

  @override
  void onInit() {
    chat = Get.arguments as ChatModel;
    isRequestPending.value = chat.isPendingRequest;
    isBlockedStatus.value = chat.isBlocked;
    requestStatus.value = chat.requestStatus ?? 0;
    isRequestSender.value = chat.isRequest != 1;

    _initializeMessageQueue();

    if (chat.roomId != null) {
      app.setActiveRoom(chat.roomId);
      _joinRoomWithRetry(chat.roomId!);
    }

    _setupScrollListener();
    _setupSocketListener();
    _setupFocusListener();
    _setupSocketStatusListener();
    _startNetworkMonitoring();
    fetchChatMessages();
    super.onInit();
  }

  @override
  void onClose() {
    _cleanupOnExit();
    _isDisposed = true;
    super.onClose();
  }

  void _cleanupOnExit() {
    if (_isDisposed) return;

    if (messages.isNotEmpty &&
        chat.roomId != null &&
        isBlockedStatus.value == 0) {
      markRoomAsRead();
    }

    if (chat.roomId != null) {
      connectSocket.leaveRoom(chat.roomId!);
    }

    app.setActiveRoom(null);
    messageController.dispose();
    scrollController.dispose();
    messageFocusNode.dispose();
    _networkCheckTimer?.cancel();
    _reconnectTimer?.cancel();
    _roomJoinRetryTimer?.cancel();
    _markAsReadTimer?.cancel();
  }

  Future<bool> handleBackPress() async {
    if (!_isDisposed &&
        messages.isNotEmpty &&
        chat.roomId != null &&
        isBlockedStatus.value == 0) {
      await markRoomAsRead();
    }
    return true;
  }

  int? _deriveRequestStatusFromMessages(List<ChatMessageModel> msgs) {
    for (final msg in msgs) {
      if (msg.messageType == 4) {
        final content = msg.content.toLowerCase();
        if (content.contains('reject')) return 2;
        if (content.contains('accept') || content.contains('approved')) return 1;
      }
    }
    return null;
  }
  void _joinRoomWithRetry(int roomId) async {
    _isRoomJoined = false;
    int retryCount = 0;
    const maxRetries = 5;
    const retryDelay = Duration(milliseconds: 500);

    while (!_isRoomJoined && retryCount < maxRetries) {
      try {
        connectSocket.joinRoom(roomId);
        _isRoomJoined = true;
        break;
      } catch (_) {
        retryCount++;
        if (retryCount < maxRetries) {
          await Future.delayed(retryDelay);
        }
      }
    }

    if (_isRoomJoined && _shouldFetchAfterAccept) {
      _shouldFetchAfterAccept = false;
      await Future.delayed(const Duration(milliseconds: 300));
      await _refreshMessagesAfterAccept();
    }
  }

  Future<void> toggleBlockUser() async {
    if (isBlockProcessing.value) return;

    try {
      isBlockProcessing.value = true;
      final isCurrentlyBlocked = isBlockedStatus.value == 1;
      final action = isCurrentlyBlocked ? 0 : 1;

      if (action == 1 && messages.isNotEmpty && chat.roomId != null) {
        final currentUserId = app.userModel.value.id;
        final lastMessage = messages.first;

        if (lastMessage.senderId != currentUserId) {
          try {
            await chatRepo.markRoomAsRead(
              roomId: chat.roomId!,
              lastMessageId: lastMessage.id,
            );
          } catch (e) {
            logger.e("❌ Failed to mark as read before blocking: $e");
          }
        }
      }

      final response = await chatRepo.blockUnblockUser(
        userId: chat.lastSenderId,
        action: action,
      );

      if (response.isSuccess) {
        chat = chat.copyWith(isBlocked: action);
        isBlockedStatus.value = action;

        CustomToastMessage.showToast(
          isCurrentlyBlocked
              ? StrConst.chatUserUnblocked.tr
              : StrConst.chatUserBlocked.tr,
          ToastType.success,
        );
        currentSkip.value = 0;
        hasMoreMessages.value = true;
        await fetchChatMessages();
      } else {
        CustomToastMessage.showToast(response.message, ToastType.error);
      }
    } catch (e) {
      logger.e("Toggle block user error: $e");
    } finally {
      isBlockProcessing.value = false;
    }
  }

  void _initializeMessageQueue() {
    MessageQueueService.instance.initialize(
      sendCallback: (message) async {
        try {
          final response = await chatRepo.sendMessage(
            data: message.data,
            file: message.filePath != null ? File(message.filePath!) : null,
          );

          if (response.isSuccess) {
            final messageData = response.data;
            if (messageData != null && messageData is Map<String, dynamic>) {
              final actualMessageId = messageData['id'];

              if (actualMessageId != null) {
                messages.removeWhere((msg) => msg.id == message.tempMessageId);

                if (!_processedMessageIds.contains(actualMessageId) &&
                    !messages.any((msg) => msg.id == actualMessageId)) {
                  final newMessage = ChatMessageModel.fromJson(messageData);
                  messages.insert(0, newMessage);
                  _processedMessageIds.add(actualMessageId);
                  messages.refresh();
                }
              } else {
                messages.refresh();
              }
            }
          } else {
            if (response.message.toLowerCase().contains('pending') ||
                response.message.toLowerCase().contains('already') ||
                response.message.toLowerCase().contains('request')) {
              isRequestPending.value = true;
              isRequestSender.value = true;
              messages.refresh();
              return;
            }
            throw Exception(response.message);
          }
        } catch (e) {
          rethrow;
        }
      },
    );
  }

  Future<void> showReportDialog() async {
    final result = await ReportBottomSheet.show(
      userId: chat.lastSenderId,
      chatRepo: chatRepo,
      reportType: ReportType.user,
    );

    if (result != null && result is Map) {
      if (result['blocked'] == true) {
        isBlockedStatus.value = 1;
        chat = chat.copyWith(isBlocked: 1);

        currentSkip.value = 0;
        hasMoreMessages.value = true;
        await fetchChatMessages();
      }
    }
  }

  /*
  Future<void> _checkAndUpdateBlockStatus() async {
    if (chat.roomId == null) return;

    try {
      final response = await chatRepo.getChatMessages(queryParams: {
        'chat_user_id': chat.lastSenderId,
        'skip': 0,
        'limit': 1,
      });

      if (!response.isSuccess && response.message.contains("Access denied")) {
        logger.i("🚫 Detected blocked status from API error");
        isBlockedStatus.value = 1;
        chat = chat.copyWith(isBlocked: 1);
      }
    } catch (e) {
      logger.e("Error checking block status: $e");
    }
  }
*/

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
      final result = await InternetAddress.lookup(
        'google.com',
      ).timeout(const Duration(seconds: 3));
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  void _onNetworkRestored() {
    if (!connectSocket.isConnected.value && chat.roomId != null) {
      _reconnectTimer?.cancel();
      _reconnectTimer = Timer(const Duration(milliseconds: 500), () {
        _joinRoomWithRetry(chat.roomId!);
        _processPendingMessages();
      });
    } else {
      _processPendingMessages();
    }
  }

  void _setupFocusListener() {
    messageFocusNode.addListener(() {
      if (messageFocusNode.hasFocus) {
        isEmojiPickerVisible.value = false;
      }
    });
  }

  void _setupSocketStatusListener() {
    ever(connectSocket.isConnected, (connected) {
      isSocketConnected.value = connected;
      if (connected && hasNetworkConnection.value) {
        _processPendingMessages();
        if (chat.roomId != null && !_isRoomJoined) {
          Future.delayed(const Duration(milliseconds: 300), () {
            _joinRoomWithRetry(chat.roomId!);
          });
        }
      }
    });
  }

  Future<void> _processPendingMessages() async {
    if (!isSocketConnected.value || !hasNetworkConnection.value) return;

    final queueService = MessageQueueService.instance;
    if (queueService.hasMessages) {
      await Future.delayed(const Duration(milliseconds: 500));
      await queueService.processQueue();
    }
  }

  Future<void> markRoomAsRead() async {
    if (messages.isEmpty || chat.roomId == null || isBlockedStatus.value == 1)
      return;

    try {
      final lastMessage = messages.first;
      final currentUserId = app.userModel.value.id;

      if (lastMessage.senderId == currentUserId) return;
      if (lastMessage.messageType == 4) return;

      final response = await chatRepo.markRoomAsRead(
        roomId: chat.roomId!,
        lastMessageId: lastMessage.id,
      );

      if (response.isSuccess) {
        logger.i("✅ Room marked as read");
      } else {
        if (response.message.toLowerCase().contains("access denied") ||
            response.message.toLowerCase().contains("blocked")) {
          isBlockedStatus.value = 1;
          chat = chat.copyWith(isBlocked: 1);
          _markAsReadTimer?.cancel();
        } else {
          logger.e("❌ Mark as read failed: ${response.message}");
        }
      }
    } catch (e) {
      logger.e("❌ Mark as read error: $e");
    }
  }

  void _scheduleMarkAsRead() {
    _markAsReadTimer?.cancel();

    if (messages.isEmpty || chat.roomId == null || isBlockedStatus.value == 1)
      return;

    final currentUserId = app.userModel.value.id;
    final lastMessage = messages.first;

    if (lastMessage.senderId == currentUserId) return;
    if (lastMessage.messageType == 4) return;

    _markAsReadTimer = Timer(const Duration(milliseconds: 500), () {
      if (!_isDisposed) {
        markRoomAsRead();
      }
    });
  }

  void _setupScrollListener() {
    try {
      scrollController.addListener(() {
        if (scrollController.hasClients &&
            scrollController.position.pixels >=
                scrollController.position.maxScrollExtent - 200) {
          if (!isLoading.value && hasMoreMessages.value) {
            fetchChatMessages(isPagination: true);
          }
        }
      });
    } catch (e) {
      logger.e('Error setting up scroll listener: $e');
    }
  }

  /*void _setupScrollListener() {
    scrollController.addListener(() {
      if (scrollController.position.pixels <= 200) {
        if (!isLoading.value && hasMoreMessages.value) {
          fetchChatMessages(isPagination: true);
        }
      }

      if (scrollController.position.pixels <=
          scrollController.position.minScrollExtent + 50) {
        if (!isLoading.value) {
          refreshMessages();
        }
      }
    });
  }*/

  void _setupSocketListener() {
    ever(connectSocket.socketData, (data) {
      if (data.containsKey('new_message')) {
        logger.i("🔴 RAW_NEW_MESSAGE IN CHAT_ROOM_CTRL: ${data['new_message']}");
      }
      _handleSocketEvent('message_deleted', data, _handleMessageDeletedInRoom);
      _handleSocketEvent('new_message', data, _handleNewMessage);
      _handleSocketEvent('room_read_update', data, _updateMessageStatus);
      _handleSocketEvent('message_edited', data, _handleMessageEditedInRoom);
      _handleChatCleared(data);
      _handleRoomCreated(data);
    });
  }

  void _handleSocketEvent(
      String eventKey,
      Map<dynamic, dynamic> data,
      Function(Map<String, dynamic>) handler,
      ) {
    if (!data.containsKey(eventKey)) return;

    final eventData = data[eventKey];
    Map<String, dynamic>? eventMap;

    if (eventData is List && eventData.isNotEmpty) {
      final first = eventData[0];
      if (first is Map) eventMap = Map<String, dynamic>.from(first);
    } else if (eventData is Map) {
      eventMap = Map<String, dynamic>.from(eventData);
    }

    if (eventMap != null) {
      final eventRoomId = eventMap['room_id'];
      final currentUserId = app.userModel.value.id;
      final messageType = eventMap['message_type'] ?? 1;

      final bool isRoomMatch = eventRoomId != null && eventRoomId == chat.roomId;

      final bool isRequestMatch = eventRoomId == null &&
          chat.roomId == null &&
          (eventMap['sender_id'] == chat.lastSenderId ||
              eventMap['sender_id'] == currentUserId) &&
          (eventMap['receiver_id'] == chat.lastSenderId ||
              eventMap['receiver_id'] == currentUserId);

      final bool isVisibilityMatch = messageType == 4 &&
          eventMap['sender_id'] == null &&
          eventMap['visibility'] is List &&
          (eventMap['visibility'] as List).contains(currentUserId);

      final bool isRoomJustCreated = chat.roomId == null &&
          eventRoomId != null &&
          (eventMap['sender_id'] == currentUserId ||
              eventMap['sender_id'] == chat.lastSenderId);

      if (eventKey == 'new_message') {
        final side = eventMap['sender_id'] == currentUserId ? 'SENDER_SIDE' : 'RECEIVER_SIDE';
        logger.i("[$side] 📡 new_message received → message_type=${eventMap['message_type']}, room_id=${eventMap['room_id']}, content='${eventMap['content']}'");
        logger.i("[$side] 🔍 Routing → isRoomMatch=$isRoomMatch, isRequestMatch=$isRequestMatch, isVisibilityMatch=$isVisibilityMatch, isRoomJustCreated=$isRoomJustCreated, chat.roomId=${chat.roomId}");
      }

      if (isRoomMatch || isRequestMatch || isVisibilityMatch || isRoomJustCreated) {
        if (isRoomJustCreated && chat.roomId == null && eventRoomId != null) {
          logger.i("[SENDER_SIDE] 🔧 Early heal from socket → chat.roomId: null → $eventRoomId");
          chat = chat.copyWith(roomId: eventRoomId);
          app.setActiveRoom(eventRoomId);
          _isRoomJoined = false;
          _joinRoomWithRetry(eventRoomId);
        }

        if (eventKey != 'room_read_update') {
          final messageId = eventMap['id'] ?? eventMap['message_id'];
          final isType4 = (eventMap['message_type'] ?? 1) == 4;

          if (!isType4) {
            if (messageId != null && _processedMessageIds.contains(messageId)) {
              logger.w("[BOTH_SIDES] ⚠️ Duplicate suppressed → message_id=$messageId (already in _processedMessageIds)");
              return;
            }
            if (messageId != null) _processedMessageIds.add(messageId);
          }
        }

        handler(eventMap);
      } else if (eventKey == 'new_message') {
        final side = eventMap['sender_id'] == currentUserId ? 'SENDER_SIDE' : 'RECEIVER_SIDE';
        logger.e("[$side] ❌ new_message DROPPED — no routing match! chat.roomId=${chat.roomId}, eventRoomId=$eventRoomId");
      }
    }
  }

  void _handleChatCleared(Map<dynamic, dynamic> data) {
    if (data.containsKey('chat_cleared')) {
      final clearData = data['chat_cleared'];
      if (clearData is Map && clearData['room_id'] == chat.roomId) {
        messages.clear();
        _processedMessageIds.clear();
        chatCleared.value = true;
      }
    }
  }

  void _handleRoomCreated(Map<dynamic, dynamic> data) {
    if (!data.containsKey('room_created')) return;
    if (_isDisposed) return;
    logger.i("[SENDER_SIDE] 🏠 room_created event raw data: ${data['room_created']}");
    try {
      final roomData = data['room_created'];
      Map<String, dynamic>? roomMap;

      if (roomData is List && roomData.isNotEmpty) {
        final first = roomData[0];
        if (first is Map) roomMap = Map<String, dynamic>.from(first);
      } else if (roomData is Map) {
        roomMap = Map<String, dynamic>.from(roomData);
      }

      if (roomMap == null) return;

      final currentUserId = app.userModel.value.id;
      final otherUserId = chat.lastSenderId;

      bool isRelevant = false;

      final participants = roomMap['participants'];
      if (participants is List) {
        final participantIds = participants.map((p) {
          if (p is Map) return p['user_id'] ?? p['id'];
          return p;
        }).toList();
        isRelevant =
            participantIds.contains(currentUserId) &&
            participantIds.contains(otherUserId);
      }

      if (!isRelevant) {
        final roomSenderId = roomMap['sender_id'];
        final roomReceiverId = roomMap['receiver_id'];
        if (roomSenderId != null && roomReceiverId != null) {
          isRelevant =
              (roomSenderId == currentUserId &&
                  roomReceiverId == otherUserId) ||
              (roomSenderId == otherUserId && roomReceiverId == currentUserId);
        }
      }

      if (!isRelevant) return;

      final newRoomId = roomMap['room_id'] ?? roomMap['id'];
      if (newRoomId == null) return;

      logger.i("🏠 room_created event received - newRoomId: $newRoomId");

      if (chat.roomId != null && chat.roomId != newRoomId) {
        connectSocket.leaveRoom(chat.roomId!);
      }

      chat = chat.copyWith(roomId: newRoomId);
      app.setActiveRoom(newRoomId);
      isRequestPending.value = false;
      isRequestSender.value = false;

      _isRoomJoined = false;
      _joinRoomWithRetry(newRoomId);

      Future.delayed(const Duration(milliseconds: 400), () {
        if (!_isDisposed) {
          _refreshMessagesAfterAccept();
        }
      });
    } catch (e) {
      logger.e("❌ Error handling room_created: $e");
    }
  }

  /*void _handleNewMessage(Map<String, dynamic> messageData) {
    try {
      if (messageData['status'] == -1) return;

      final messageId = messageData['id'];
      final senderId = messageData['sender_id'];
      final currentUserId = app.userModel.value.id;
      final messageType = messageData['message_type'] ?? 1;
      final side = senderId == currentUserId ? 'SENDER_SIDE' : 'RECEIVER_SIDE';

      logger.i("[$side] ✅ _handleNewMessage reached → message_type=$messageType, id=$messageId, content='${messageData['content']}'");

      if (senderId != null && senderId == currentUserId) {
        messages.removeWhere(
              (msg) => msg.senderId == currentUserId && msg.id > 1000000000000,
        );
      }

      if (messages.any((msg) => msg.id == messageId)) return;

      final newMessage = ChatMessageModel.fromJson(messageData);

      if (messageType == 4) {
        if (_isSendingInternalMessage) {
          logger.i("[SENDER_SIDE] ⏳ type=4 arrived while POST in-flight → holding for flush");
          _pendingSystemMessageData = messageData;
          return;
        }

        // Find the last message sent by current user (lowest index = most recent in reversed list)
        // System message should appear BELOW it, i.e. at a higher index
        final senderIndex = messages.indexWhere((msg) => msg.senderId == currentUserId);

        if (senderIndex != -1) {
          messages.insert(senderIndex + 1, newMessage);
        } else {
          messages.insert(0, newMessage);
        }

        messages.refresh();
        _scrollToBottom();

        final content = (messageData['content'] ?? '').toString().toLowerCase();
        final derived = _deriveRequestStatusFromMessages(messages);
        Future.delayed(const Duration(milliseconds: 100), () {
          if (!_isDisposed) {
            isRequestPending.value = false;
            if (derived != null) {
              requestStatus.value = derived;
            } else if (content.contains('reject')) {
              requestStatus.value = 2;
            } else if (content.contains('accept') || content.contains('approved')) {
              requestStatus.value = 1;
            }
          }
        });
        return;
      }

      messages.insert(0, newMessage);
      messages.refresh();
      _scrollToBottom();

      if (senderId != null &&
          !newMessage.isMyMessage(currentUserId) &&
          isBlockedStatus.value == 0) {
        _scheduleMarkAsRead();
      }
    } catch (_) {}
  }*/

  void _updateMessageStatus(Map<String, dynamic> updateData) {
    try {
      final userId = updateData['user_id'];
      final lastMessageId = updateData['last_message_id'];
      final currentUserId = app.userModel.value.id;

      logger.i("📖 Read update - userId: $userId, lastMsgId: $lastMessageId");

      if (userId == currentUserId) return;

      bool hasUpdates = false;
      int updatedCount = 0;

      for (int i = 0; i < messages.length; i++) {
        final msg = messages[i];

        if (msg.senderId == currentUserId &&
            msg.status < 3 &&
            msg.id <= lastMessageId) {
          messages[i] = ChatMessageModel(
            id: msg.id,
            roomId: msg.roomId,
            senderId: msg.senderId,
            messageType: msg.messageType,
            content: msg.content,
            fileUrl: msg.fileUrl,
            replyTo: msg.replyTo,
            edited: msg.edited,
            isReported: msg.isReported,
            status: 3,
            isRequest: msg.isRequest,
            createdAt: msg.createdAt,
            updatedAt: msg.updatedAt,
            fName: msg.fName,
            lName: msg.lName,
            profileImg: msg.profileImg,
          );

          hasUpdates = true;
          updatedCount++;
        }
      }

      if (hasUpdates) {
        messages.refresh();
        logger.i("✅ Updated $updatedCount messages to READ");
      }
    } catch (e) {
      logger.e("❌ Update status error: $e");
    }
  }

  void _handleMessageDeletedInRoom(Map<String, dynamic> deleteData) {
    try {
      final messageId = deleteData['id'] ?? deleteData['message_id'];
      if (messageId == null) return;

      if (chat.roomId != null) {
        ChatEventService.instance.clearMessageEvents(chat.roomId!, messageId);
      }

      final index = messages.indexWhere((msg) => msg.id == messageId);
      if (index == -1) return;

      final msg = messages[index];
      messages[index] = ChatMessageModel(
        id: msg.id,
        roomId: msg.roomId,
        senderId: msg.senderId,
        messageType: msg.messageType,
        content: '__DELETED_MESSAGE__',
        fileUrl: null,
        replyTo: msg.replyTo,
        edited: 0,
        isReported: msg.isReported,
        status: msg.status,
        isRequest: msg.isRequest,
        createdAt: msg.createdAt,
        updatedAt: msg.updatedAt,
        fName: msg.fName,
        lName: msg.lName,
        profileImg: msg.profileImg,
      );
      messages.refresh();
    } catch (_) {}
  }

  void _handleMessageEditedInRoom(Map<String, dynamic> editData) {
    try {
      final messageId = editData['id'] ?? editData['message_id'];
      final newContent = editData['content'] ?? editData['new_content'] ?? '';
      if (messageId == null) return;

      final index = messages.indexWhere((msg) => msg.id == messageId);
      if (index == -1) return;

      final msg = messages[index];
      messages[index] = ChatMessageModel(
        id: msg.id,
        roomId: msg.roomId,
        senderId: msg.senderId,
        messageType: msg.messageType,
        content: newContent,
        fileUrl: msg.fileUrl,
        replyTo: msg.replyTo,
        edited: 1,
        isReported: msg.isReported,
        status: msg.status,
        isRequest: msg.isRequest,
        createdAt: msg.createdAt,
        updatedAt: msg.updatedAt,
        fName: msg.fName,
        lName: msg.lName,
        profileImg: msg.profileImg,
      );
      messages.refresh();
    } catch (_) {}
  }

  void _checkVerificationBanner() {
    if (verificationStatus.value == 1 || verificationStatus.value == 3) {
      return;
    }

    if (verificationStatus.value == 2) {
      final messagesSinceLastCheck =
          messagesSentCount.value - lastVerificationMessageCount.value;
      if (messagesSinceLastCheck >= verificationMessageThreshold &&
          !showVerificationBanner.value) {
        showVerificationBanner.value = true;
      }
    } else {
      if (messagesSentCount.value >= verificationMessageThreshold &&
          !showVerificationBanner.value) {
        showVerificationBanner.value = true;
      }
    }
  }

  Future<void> submitVerification(int action) async {
    try {
      showVerificationBanner.value = false;
      verificationStatus.value = action;
      lastVerificationMessageCount.value = messagesSentCount.value;

      final response = await chatRepo.submitVerification(
        userId: chat.lastSenderId,
        action: action,
      );

      if (response.isSuccess) {
        CustomToastMessage.showToast(
          action == 1
              ? StrConst.chatVerificationSubmitted.tr
              : StrConst.chatReportSubmitted.tr,
          ToastType.success,
        );
      } else {
        CustomToastMessage.showToast(response.message, ToastType.error);
      }
    } catch (_) {}
  }

  Future<void> fetchChatMessages({bool isPagination = false}) async {
    if (isLoading.value || (!hasMoreMessages.value && isPagination)) return;

    try {
      isLoading.value = true;

      final queryParams = {
        'chat_user_id': chat.lastSenderId,
        'skip': currentSkip.value,
        'limit': pageLimit,
      };

      final response = await chatRepo.getChatMessages(queryParams: queryParams);

      if (response.isSuccess &&
          response.data != null &&
          response.data is List) {
        final List<ChatMessageModel> newMessages = (response.data as List)
            .map((json) => ChatMessageModel.fromJson(json))
            .toList();

        if (isPagination) {
          if (newMessages.isEmpty) {
            hasMoreMessages.value = false;
          } else {
            for (var msg in newMessages) {
              if (!messages.any((m) => m.id == msg.id)) {
                messages.add(msg);
                _processedMessageIds.add(msg.id);
              }
            }
            currentSkip.value += newMessages.length;
            if (newMessages.length < pageLimit) hasMoreMessages.value = false;
          }
        } else {
          if (newMessages.isEmpty) {
            hasMoreMessages.value = false;
            messages.clear();
            _processedMessageIds.clear();
            chatCleared.value = true;
            isRequestSender.value = false;
          } else {
            messages.value = newMessages;
            _processedMessageIds.clear();
            for (var msg in newMessages) {
              _processedMessageIds.add(msg.id);
            }
            currentSkip.value = newMessages.length;
            chatCleared.value = false;
            if (newMessages.length < pageLimit) hasMoreMessages.value = false;

            Future.delayed(const Duration(milliseconds: 100), _scrollToBottom);

            final currentUserId = app.userModel.value.id;
            final shouldMarkAsRead = newMessages.any(
                  (msg) => msg.senderId != currentUserId,
            );

            if (shouldMarkAsRead && isBlockedStatus.value == 0) {
              _scheduleMarkAsRead();
            }

            isRequestSender.value = false;

            final derivedStatus = _deriveRequestStatusFromMessages(newMessages);
            if (derivedStatus != null) {
              requestStatus.value = derivedStatus;
              if (derivedStatus == 1 || derivedStatus == 2) {
                isRequestPending.value = false;
              }
            }
          }
        }
      } else {
        if (response.message.toLowerCase().contains("access denied") ||
            response.message.toLowerCase().contains("blocked")) {
          logger.i("🚫 Detected blocked status from fetch error");
          isBlockedStatus.value = 1;
          chat = chat.copyWith(isBlocked: 1);
          messages.clear();
          chatCleared.value = true;
        }
      }
    } catch (_) {
    } finally {
      isLoading.value = false;
    }
  }



  void onSuggestionTap(String text) {
    sendQuickMessage(htmlUnescape.convert(text));
  }

  Future<void> sendQuickMessage(String messageText) async {
    if (messageText.isEmpty || isSendingMessage.value) return;

    if (chatCleared.value) chatCleared.value = false;

    await _sendMessageInternal(messageText: messageText);
  }

  Future<void> sendMessage() async {
    final rawText = messageController.text.trim();
    final messageText = htmlUnescape.convert(rawText);
    final hasText = messageText.isNotEmpty;
    final hasFile = selectedFile.value != null;

    if ((!hasText && !hasFile) || isSendingMessage.value) return;

    if (chatCleared.value) chatCleared.value = false;

    messageController.clear();
    final file = selectedFile.value;
    final fileType = selectedFileType.value;
    clearSelectedFile();

    await _sendMessageInternal(
      messageText: hasText ? messageText : null,
      file: file,
      fileType: hasFile ? fileType : null,
    );
  }

  Future<void> _sendMessageInternal({
    String? messageText,
    File? file,
    int? fileType,
  }) async {
    _isSendingInternalMessage = true;
    isSendingMessage.value = true;
    final tempMessageId = DateTime.now().millisecondsSinceEpoch;

    final Map<String, dynamic> messageData = {
      'message_type': file != null ? fileType! : 1,
    };

    if (messageText != null && messageText.isNotEmpty) {
      messageData['content'] = messageText;
    } else if (file == null) {
      messageData['content'] = '';
    }

    if (chat.roomType == 1 && chat.roomId != null) {
      messageData['room_id'] = chat.roomId;
    } else {
      messageData['receiver_id'] = chat.lastSenderId;
    }

    int? _confirmedLocalId;

    try {
      final canSendNow = isSocketConnected.value && hasNetworkConnection.value;

      final tempMessage = ChatMessageModel(
        id: tempMessageId,
        roomId: chat.roomId ?? 0,
        senderId: app.userModel.value.id,
        messageType: file != null ? fileType! : 1,
        content: messageText ?? '',
        fileUrl: file?.path,
        edited: 0,
        isReported: 0,
        status: canSendNow ? 1 : 0,
        createdAt: DateTime.now().toUtc().toIso8601String(),
        updatedAt: DateTime.now().toUtc().toIso8601String(),
        fName: app.userModel.value.fName,
        lName: app.userModel.value.lName,
        profileImg: app.userModel.value.profileImg,
      );

      messages.insert(0, tempMessage);
      messages.refresh();
      _scrollToBottom();

      if (!canSendNow) {
        MessageQueueService.instance.addMessage(
          messageData,
          tempMessageId: tempMessageId,
          filePath: file?.path,
        );
        return;
      }

      final response = await chatRepo.sendMessage(
        data: messageData,
        file: file,
      );

      if (response.isSuccess) {
        final responseData = response.data;
        if (responseData != null && responseData is Map<String, dynamic>) {
          final actualMessageId = responseData['id'];

          final responseRoomId = responseData['room_id'];
          if (chat.roomId == null && responseRoomId != null) {
            logger.i("[SENDER_SIDE] 🔧 chat.roomId healed: null → $responseRoomId");
            chat = chat.copyWith(roomId: responseRoomId);
            app.setActiveRoom(responseRoomId);
            _isRoomJoined = false;
            _joinRoomWithRetry(responseRoomId);
          }

          if (actualMessageId != null) {
            messages.removeWhere((msg) => msg.id == tempMessageId);

            if (!messages.any((msg) => msg.id == actualMessageId)) {
              final confirmedMessage = ChatMessageModel.fromJson(responseData);
              messages.insert(0, confirmedMessage);
              _confirmedLocalId = actualMessageId;
              _processedMessageIds.add(actualMessageId);
              logger.i("[SENDER_SIDE] ✅ Confirmed message inserted → id=$actualMessageId");
            } else {
              logger.i("[SENDER_SIDE] ⏭️ Already in list (by socket) → id=$actualMessageId");
              _processedMessageIds.add(actualMessageId);
            }

            messages.refresh();
            _scrollToBottom();
          } else {
            messages.removeWhere((msg) => msg.id == tempMessageId);

            final stableLocalId = -(DateTime.now().millisecondsSinceEpoch);
            _confirmedLocalId = stableLocalId;

            final confirmedLocalMessage = ChatMessageModel(
              id: stableLocalId,
              roomId: chat.roomId ?? 0,
              senderId: app.userModel.value.id,
              messageType: file != null ? fileType! : 1,
              content: messageText ?? '',
              fileUrl: file?.path,
              edited: 0,
              isReported: 0,
              status: 1,
              createdAt: DateTime.now().toUtc().toIso8601String(),
              updatedAt: DateTime.now().toUtc().toIso8601String(),
              fName: app.userModel.value.fName,
              lName: app.userModel.value.lName,
              profileImg: app.userModel.value.profileImg,
            );
            messages.insert(0, confirmedLocalMessage);
            messages.refresh();

            isRequestPending.value = true;
            isRequestSender.value = true;
            logger.i("[SENDER_SIDE] 📨 Request sent — no message id, stableLocalId=$stableLocalId");
          }
        }
      } else {
        messages.removeWhere((msg) => msg.id == tempMessageId);
        messages.refresh();

        if (response.message.toLowerCase().contains('pending')) {
          CustomToastMessage.showToast(response.message, ToastType.error);
        } else {
          MessageQueueService.instance.addMessage(
            messageData,
            tempMessageId: tempMessageId,
            filePath: file?.path,
          );
          CustomToastMessage.showToast(response.message, ToastType.error);
        }
      }
    } catch (_) {
      final index = messages.indexWhere((msg) => msg.id == tempMessageId);
      if (index != -1) {
        final msg = messages[index];
        messages[index] = ChatMessageModel(
          id: msg.id,
          roomId: msg.roomId,
          senderId: msg.senderId,
          messageType: msg.messageType,
          content: msg.content,
          fileUrl: msg.fileUrl,
          replyTo: msg.replyTo,
          edited: msg.edited,
          isReported: msg.isReported,
          status: 0,
          isRequest: msg.isRequest,
          createdAt: msg.createdAt,
          updatedAt: msg.updatedAt,
          fName: msg.fName,
          lName: msg.lName,
          profileImg: msg.profileImg,
        );
        messages.refresh();
      }
      MessageQueueService.instance.addMessage(
        messageData,
        tempMessageId: tempMessageId,
        filePath: file?.path,
      );
    } finally {
      _isSendingInternalMessage = false;
      isSendingMessage.value = false;

      if (_pendingSystemMessageData != null) {
        final pending = _pendingSystemMessageData!;
        _pendingSystemMessageData = null;
        logger.i("[SENDER_SIDE] 🔓 Flushing held type=4 after POST — anchorId=$_confirmedLocalId");
        _handleNewMessage(pending, anchorSenderMessageId: _confirmedLocalId);
      }
    }
  }

  void _handleNewMessage(Map<String, dynamic> messageData, {int? anchorSenderMessageId}) {
    try {
      if (messageData['status'] == -1) return;

      final messageId = messageData['id'];
      final senderId = messageData['sender_id'];
      final currentUserId = app.userModel.value.id;
      final messageType = messageData['message_type'] ?? 1;
      final side = senderId == currentUserId ? 'SENDER_SIDE' : 'RECEIVER_SIDE';

      logger.i("[$side] ✅ _handleNewMessage reached → message_type=$messageType, id=$messageId, content='${messageData['content']}'");

      if (messageType == 4 && _isSendingInternalMessage) {
        logger.i("[SENDER_SIDE] ⏳ type=4 arrived while POST in-flight → holding for flush");
        _pendingSystemMessageData = messageData;
        return;
      }

      if (senderId != null && senderId == currentUserId) {
        messages.removeWhere(
              (msg) => msg.senderId == currentUserId && msg.id > 1000000000000,
        );
      }

      if (messages.any((msg) => msg.id == messageId)) return;

      if (messageType != 4 && messageId != null && _processedMessageIds.contains(messageId)) {
        logger.w("[$side] ⚠️ type=$messageType duplicate suppressed inside _handleNewMessage → id=$messageId");
        return;
      }

      final newMessage = ChatMessageModel.fromJson(messageData);

      if (messageType == 4) {
        if (messageId != null) _processedMessageIds.add(messageId);

        int insertIndex;

        if (anchorSenderMessageId != null) {
          final anchorIndex = messages.indexWhere((msg) => msg.id == anchorSenderMessageId);
          insertIndex = anchorIndex != -1 ? anchorIndex : 0;
          logger.i("[SENDER_SIDE] 📌 type=4 placed before anchor id=$anchorSenderMessageId at index=$insertIndex");
        } else {
          final senderIndex = messages.indexWhere((msg) => msg.senderId == currentUserId);
          insertIndex = senderIndex != -1 ? senderIndex : 0;
          logger.i("[BOTH_SIDES] 📌 type=4 placed before sender msg at index=$insertIndex");
        }

        messages.insert(insertIndex, newMessage);
        messages.refresh();
        _scrollToBottom();

        final content = (messageData['content'] ?? '').toString().toLowerCase();
        final derived = _deriveRequestStatusFromMessages(messages);
        Future.delayed(const Duration(milliseconds: 100), () {
          if (!_isDisposed) {
            isRequestPending.value = false;
            if (derived != null) {
              requestStatus.value = derived;
            } else if (content.contains('reject')) {
              requestStatus.value = 2;
            } else if (content.contains('accept') || content.contains('approved')) {
              requestStatus.value = 1;
            }
          }
        });
        return;
      }

      messages.insert(0, newMessage);
      messages.refresh();
      _scrollToBottom();

      if (senderId != null &&
          !newMessage.isMyMessage(currentUserId) &&
          isBlockedStatus.value == 0) {
        _scheduleMarkAsRead();
      }
    } catch (_) {}
  }


  bool _isSendingInternalMessage = false;
  Map<String, dynamic>? _pendingSystemMessageData;


  Future<void> onAttachmentTap() async {
    messageFocusNode.unfocus();
    isEmojiPickerVisible.value = false;

    await Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.dialogBgColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildAttachmentOption(
              Icons.photo_library,
              StrConst.chatChooseFromGallery.tr,
              pickImage,
            ),
            _buildAttachmentOption(
              Icons.camera_alt,
              StrConst.chatTakePhoto.tr,
              takePhoto,
            ),
            _buildAttachmentOption(
              Icons.video_library,
              StrConst.chatChooseVideo.tr,
              pickVideo,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttachmentOption(
    IconData icon,
    String label,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primaryColor),
      title: Text(label, style: Get.context!.textTheme.titleSmall),
      onTap: () {
        Get.back();
        onTap();
      },
    );
  }

  Future<void> pickImage() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (image != null) {
        selectedFile.value = File(image.path);
        selectedFileType.value = 2;
      }
    } catch (_) {
      CustomToastMessage.showToast(
        StrConst.chatFailedToPickImage.tr,
        ToastType.error,
      );
    }
  }

  Future<void> takePhoto() async {
    try {
      final XFile? photo = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );
      if (photo != null) {
        selectedFile.value = File(photo.path);
        selectedFileType.value = 2;
      }
    } catch (_) {
      CustomToastMessage.showToast(
        StrConst.chatFailedToTakePhoto.tr,
        ToastType.error,
      );
    }
  }

  Future<void> pickVideo() async {
    try {
      final XFile? video = await _imagePicker.pickVideo(
        source: ImageSource.gallery,
      );
      if (video != null) {
        selectedFile.value = File(video.path);
        selectedFileType.value = 3;
      }
    } catch (_) {
      CustomToastMessage.showToast(
        StrConst.chatFailedToPickVideo.tr,
        ToastType.error,
      );
    }
  }

  void clearSelectedFile() {
    selectedFile.value = null;
    selectedFileType.value = 0;
  }

  void onEmojiTap() {
    messageFocusNode.unfocus();
    isEmojiPickerVisible.value = !isEmojiPickerVisible.value;
  }

  void hideEmojiPicker() {
    isEmojiPickerVisible.value = false;
  }

  void onEmojiSelected(Emoji emoji) {
    messageController.text += emoji.emoji;
  }

  Widget buildEmojiPicker() {
    return SizedBox(
      height: 250,
      child: EmojiPicker(
        onEmojiSelected: (category, emoji) => onEmojiSelected(emoji),
        config: Config(
          height: 256,
          checkPlatformCompatibility: true,
          emojiViewConfig: EmojiViewConfig(
            emojiSizeMax: 28,
            verticalSpacing: 0,
            horizontalSpacing: 0,
            gridPadding: EdgeInsets.zero,
            backgroundColor: Get.isDarkMode ? Colors.grey[900]! : Colors.white,
            buttonMode: ButtonMode.MATERIAL,
            columns: 7,
            recentsLimit: 28,
          ),
          skinToneConfig: const SkinToneConfig(),
          categoryViewConfig: CategoryViewConfig(
            backgroundColor: Get.isDarkMode ? Colors.grey[900]! : Colors.white,
            iconColor: Colors.grey,
            iconColorSelected: AppColors.primaryColor,
            indicatorColor: AppColors.primaryColor,
            tabIndicatorAnimDuration: kTabScrollDuration,
            categoryIcons: const CategoryIcons(),
            recentTabBehavior: RecentTabBehavior.RECENT,
          ),
          bottomActionBarConfig: const BottomActionBarConfig(
            showBackspaceButton: false,
            showSearchViewButton: false,
          ),
          searchViewConfig: const SearchViewConfig(),
        ),
      ),
    );
  }

  Future<void> respondToRequest(int status) async {
    if (isProcessingRequest.value || chat.requestId == null) return;

    try {
      isProcessingRequest.value = true;
      final response = await chatRepo.respondToRequest(
        requestId: chat.requestId!,
        status: status,
      );

      if (response.isSuccess) {
        isRequestPending.value = false;
        isRequestSender.value = false;
        CustomToastMessage.showToast(
          status == 1
              ? StrConst.chatRequestAccepted.tr
              : StrConst.chatRequestRejected.tr,
          ToastType.success,
        );

        if (status == 1) {
          int? newRoomId;
          if (response.data != null && response.data['roomId'] != null) {
            newRoomId = response.data['roomId'];

            if (chat.roomId != null && chat.roomId != newRoomId) {
              connectSocket.leaveRoom(chat.roomId!);
            }

            chat = chat.copyWith(roomId: newRoomId);
            app.setActiveRoom(newRoomId);

            _shouldFetchAfterAccept = true;
            _joinRoomWithRetry(newRoomId!);
          }
        } else {
          // chat.isRequest == 1 means current user is the RECEIVER
          // Receiver stays in room to see the rejection system message
          // Only the sender (isRequest != 1) navigates back
          if (chat.isRequest != 1) {
            Get.back();
          }
        }
      } else {
        CustomToastMessage.showToast(response.message, ToastType.error);
      }
    } catch (_) {
    } finally {
      isProcessingRequest.value = false;
    }
  }

  Future<void> _refreshMessagesAfterAccept() async {
    currentSkip.value = 0;
    hasMoreMessages.value = true;
    messages.clear();
    _processedMessageIds.clear();

    int retryCount = 0;
    const maxRetries = 3;

    while (retryCount < maxRetries) {
      await fetchChatMessages();

      if (messages.isNotEmpty && chat.roomId != null) {
        try {
          await chatRepo.markRoomAsRead(
            roomId: chat.roomId!,
            lastMessageId: messages.first.id,
          );
          break;
        } catch (_) {}
      }

      retryCount++;
      if (retryCount < maxRetries && messages.isEmpty) {
        await Future.delayed(const Duration(milliseconds: 500));
      } else {
        break;
      }
    }
  }

  Future<void> deleteMessage(
    int messageId,
    int deleteFor, {
    int isRequest = 0,
  }) async {
    try {
      final response = await chatRepo.deleteMessage(
        messageId: messageId,
        deleteFor: deleteFor,
        isRequest: isRequest,
      );

      if (response.isSuccess) {
        if (deleteFor == 1) {
          final index = messages.indexWhere((msg) => msg.id == messageId);
          if (index != -1) {
            final msg = messages[index];
            messages[index] = ChatMessageModel(
              id: msg.id,
              roomId: msg.roomId,
              senderId: msg.senderId,
              messageType: msg.messageType,
              content: '__DELETED_MESSAGE__',
              fileUrl: null,
              replyTo: msg.replyTo,
              edited: 0,
              isReported: msg.isReported,
              status: msg.status,
              isRequest: msg.isRequest,
              createdAt: msg.createdAt,
              updatedAt: msg.updatedAt,
              fName: msg.fName,
              lName: msg.lName,
              profileImg: msg.profileImg,
            );
            messages.refresh();
          }
        } else {
          messages.removeWhere((msg) => msg.id == messageId);
          _processedMessageIds.remove(messageId);
        }
        CustomToastMessage.showToast(
          StrConst.chatMessageDeleted.tr,
          ToastType.success,
        );
      } else {
        CustomToastMessage.showToast(response.message, ToastType.error);
      }
    } catch (_) {}
  }

  Future<void> clearChatHistory() async {
    if (chatCleared.value || messages.isEmpty || chat.roomId == null) {
      CustomToastMessage.showToast(
        StrConst.chatNothingToClear.tr,
        ToastType.info,
      );
      return;
    }

    if (isSendingMessage.value) {
      CustomToastMessage.showToast(
        StrConst.chatWaitForUpload.tr,
        ToastType.info,
      );
      return;
    }

    try {
      final response = await chatRepo.clearChatHistory(
        roomId: chat.roomId!,
        fromMessageId: messages.first.id,
      );

      if (response.isSuccess) {
        messages.clear();
        _processedMessageIds.clear();
        currentSkip.value = 0;
        hasMoreMessages.value = true;
        chatCleared.value = true;
        CustomToastMessage.showToast(
          StrConst.chatHistoryCleared.tr,
          ToastType.success,
        );
      } else {
        CustomToastMessage.showToast(response.message, ToastType.error);
      }
    } catch (_) {}
  }

  Future<void> editMessage(
    int messageId,
    String newContent, {
    int isRequest = 0,
  }) async {
    try {
      final effectiveIsRequest = chat.roomId == null ? 1 : isRequest;
      final response = await chatRepo.editMessage(
        messageId: messageId,
        newContent: htmlUnescape.convert(newContent),
        isRequest: effectiveIsRequest,
      );

      if (response.isSuccess) {
        final index = messages.indexWhere((msg) => msg.id == messageId);
        if (index != -1) {
          final msg = messages[index];
          messages[index] = ChatMessageModel(
            id: msg.id,
            roomId: msg.roomId,
            senderId: msg.senderId,
            messageType: msg.messageType,
            content: htmlUnescape.convert(newContent),
            fileUrl: msg.fileUrl,
            replyTo: msg.replyTo,
            edited: 1,
            isReported: msg.isReported,
            status: msg.status,
            isRequest: msg.isRequest,
            createdAt: msg.createdAt,
            updatedAt: msg.updatedAt,
            fName: msg.fName,
            lName: msg.lName,
            profileImg: msg.profileImg,
          );
          messages.refresh();
        }
        CustomToastMessage.showToast(
          StrConst.chatMessageEdited.tr,
          ToastType.success,
        );
      } else {
        CustomToastMessage.showToast(response.message, ToastType.error);
      }
    } catch (_) {}
  }

  bool _isDeletedMessage(String content) {
    return content == '__DELETED_MESSAGE__' ||
        content.toLowerCase().contains('this message was deleted') ||
        content.toLowerCase().contains('deleted');
  }

  void showMessageOptions(ChatMessageModel message) {
    final context = Get.context!;
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;
    final isDeletedMessage = _isDeletedMessage(message.content);
    final isRequestMsg = chat.roomId == null;

    Get.bottomSheet(
      Container(
        padding: EdgeInsets.symmetric(
          horizontal: width * 0.05,
          vertical: height * 0.02,
        ),
        decoration: BoxDecoration(
          color: Get.isDarkMode
              ? AppColors.secondaryColor
              : AppColors.whiteColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: width * 0.1,
                height: height * 0.005,
                margin: EdgeInsets.only(bottom: height * 0.02),
                decoration: BoxDecoration(
                  color: Get.isDarkMode
                      ? AppColors.greyColor.withValues(alpha: 0.3)
                      : AppColors.greyColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              if (isRequestMsg) ...[
                if (isMyMessage(message.senderId) &&
                    message.messageType == 1 &&
                    !isDeletedMessage)
                  _OptionTile(
                    icon: Icons.edit_outlined,
                    iconColor: AppColors.primaryColor,
                    title: StrConst.chatEditMessage.tr,
                    onTap: () {
                      Get.back();
                      _showEditDialog(message);
                    },
                  ),
              ] else ...[
                if (isMyMessage(message.senderId) &&
                    message.messageType == 1 &&
                    !isDeletedMessage)
                  _OptionTile(
                    icon: Icons.edit_outlined,
                    iconColor: AppColors.primaryColor,
                    title: StrConst.chatEditMessage.tr,
                    onTap: () {
                      Get.back();
                      _showEditDialog(message);
                    },
                  ),
                if (!isDeletedMessage)
                  _OptionTile(
                    icon: Icons.delete_outline,
                    iconColor: Get.isDarkMode
                        ? Colors.red.withValues(alpha: 0.8)
                        : Colors.red.withValues(alpha: 0.7),
                    title: StrConst.chatDeleteForMe.tr,
                    onTap: () {
                      Get.back();
                      deleteMessage(message.id, 0);
                    },
                  ),
                if (isMyMessage(message.senderId) && !isDeletedMessage)
                  _OptionTile(
                    icon: Icons.delete_forever_outlined,
                    iconColor: Colors.red,
                    title: StrConst.chatDeleteForEveryone.tr,
                    onTap: () {
                      Get.back();
                      deleteMessage(message.id, 1);
                    },
                  ),
                if (!isMyMessage(message.senderId) && !isDeletedMessage)
                  _OptionTile(
                    icon: Icons.report_outlined,
                    iconColor: AppColors.primaryColor,
                    title: StrConst.chatReport.tr,
                    onTap: () async {
                      Get.back();

                      final result = await ReportBottomSheet.show(
                        userId: message.senderId,
                        chatRepo: chatRepo,
                        reportType: ReportType.message,
                        messageId: message.id,
                      );

                      if (result == true) {
                        final index = messages.indexWhere(
                          (m) => m.id == message.id,
                        );

                        if (index != -1) {
                          messages[index].isReported = 1;
                          messages.refresh();
                        }
                      }
                    },
                  ),
              ],
              SizedBox(height: height * 0.02),
            ],
          ),
        ),
      ),
      backgroundColor: Colors.transparent,
    );
  }

  void _showEditDialog(ChatMessageModel message) {
    final editController = TextEditingController(text: message.content);
    final context = Get.context!;
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: EdgeInsets.all(width * 0.05),
          decoration: BoxDecoration(
            color: Get.isDarkMode
                ? AppColors.secondaryColor
                : AppColors.whiteColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.edit, color: AppColors.primaryColor, size: 24),
                  SizedBox(width: width * 0.03),
                  Text(
                    'Edit Message',
                    style: context.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: Get.isDarkMode
                          ? AppColors.warmColor
                          : AppColors.secondaryColor,
                    ),
                  ),
                ],
              ),
              SizedBox(height: height * 0.02),
              Container(
                decoration: BoxDecoration(
                  color: Get.isDarkMode
                      ? AppColors.warmColor.withValues(alpha: 0.05)
                      : AppColors.greyColor.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Get.isDarkMode
                        ? AppColors.warmColor.withValues(alpha: 0.2)
                        : AppColors.greyColor.withValues(alpha: 0.2),
                  ),
                ),
                child: TextField(
                  controller: editController,
                  maxLines: 5,
                  minLines: 3,
                  autofocus: true,
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: Get.isDarkMode
                        ? AppColors.warmColor
                        : AppColors.secondaryColor,
                  ),
                  decoration: InputDecoration(
                    hintText: StrConst.chatEnterMessage.tr,
                    hintStyle: context.textTheme.bodyMedium?.copyWith(
                      color: Get.isDarkMode
                          ? AppColors.warmColor.withValues(alpha: 0.5)
                          : AppColors.greyColor.withValues(alpha: 0.6),
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.all(width * 0.04),
                  ),
                ),
              ),
              SizedBox(height: height * 0.025),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Get.back(),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: height * 0.015),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: Get.isDarkMode
                                ? AppColors.warmColor.withValues(alpha: 0.3)
                                : AppColors.greyColor.withValues(alpha: 0.3),
                          ),
                        ),
                      ),
                      child: Text(
                        StrConst.chatCancel.tr,
                        style: context.textTheme.titleSmall?.copyWith(
                          color: Get.isDarkMode
                              ? AppColors.warmColor
                              : AppColors.greyColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: width * 0.03),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        final newContent = editController.text.trim();
                        if (newContent.isNotEmpty &&
                            newContent != message.content) {
                          Get.back();
                          editMessage(
                            message.id,
                            newContent,
                            isRequest: message.isRequest,
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryColor,
                        foregroundColor: AppColors.whiteColor,
                        padding: EdgeInsets.symmetric(vertical: height * 0.015),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        StrConst.chatSave.tr,
                        style: context.textTheme.titleSmall?.copyWith(
                          color: AppColors.whiteColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void showBlockConfirmDialog() {
    final context = Get.context!;
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;
    final isCurrentlyBlocked = isBlockedStatus.value == 1;

    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: EdgeInsets.all(width * 0.05),
          decoration: BoxDecoration(
            color: Get.isDarkMode
                ? AppColors.secondaryColor
                : AppColors.whiteColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(width * 0.04),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isCurrentlyBlocked ? Icons.check_circle_outline : Icons.block,
                  color: AppColors.primaryColor,
                  size: 32,
                ),
              ),
              SizedBox(height: height * 0.02),
              Text(
                isCurrentlyBlocked
                    ? StrConst.chatUnblockTitle.tr
                    : StrConst.chatBlockTitle.tr,
                style: context.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Get.isDarkMode
                      ? AppColors.warmColor
                      : AppColors.secondaryColor,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: height * 0.015),
              Text(
                isCurrentlyBlocked
                    ? StrConst.chatUnblockMessage.tr
                    : StrConst.chatBlockMessage.tr,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: Get.isDarkMode
                      ? AppColors.warmColor.withValues(alpha: 0.7)
                      : AppColors.greyColor,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: height * 0.025),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Get.back(),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: height * 0.015),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: Get.isDarkMode
                                ? AppColors.warmColor.withValues(alpha: 0.3)
                                : AppColors.greyColor.withValues(alpha: 0.3),
                          ),
                        ),
                      ),
                      child: Text(
                        StrConst.chatCancel.tr,
                        style: context.textTheme.titleSmall?.copyWith(
                          color: Get.isDarkMode
                              ? AppColors.warmColor
                              : AppColors.greyColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: width * 0.03),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back();
                        toggleBlockUser();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryColor,
                        foregroundColor: AppColors.whiteColor,
                        padding: EdgeInsets.symmetric(vertical: height * 0.015),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        isCurrentlyBlocked
                            ? StrConst.chatUnblock.tr
                            : StrConst.chatBlock.tr,
                        style: context.textTheme.titleSmall?.copyWith(
                          color: AppColors.whiteColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void showClearChatDialog() {
    final context = Get.context!;
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: EdgeInsets.all(width * 0.05),
          decoration: BoxDecoration(
            color: Get.isDarkMode
                ? AppColors.secondaryColor
                : AppColors.whiteColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(width * 0.04),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.delete_sweep,
                  color: AppColors.primaryColor,
                  size: 32,
                ),
              ),
              SizedBox(height: height * 0.02),
              Text(
                StrConst.chatClearHistoryTitle.tr,
                style: context.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Get.isDarkMode
                      ? AppColors.warmColor
                      : AppColors.secondaryColor,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: height * 0.015),
              Text(
                StrConst.chatClearHistoryMessage.tr,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: Get.isDarkMode
                      ? AppColors.warmColor.withValues(alpha: 0.7)
                      : AppColors.greyColor,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: height * 0.025),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Get.back(),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: height * 0.015),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: Get.isDarkMode
                                ? AppColors.warmColor.withValues(alpha: 0.3)
                                : AppColors.greyColor.withValues(alpha: 0.3),
                          ),
                        ),
                      ),
                      child: Text(
                        'Cancel',
                        style: context.textTheme.titleSmall?.copyWith(
                          color: Get.isDarkMode
                              ? AppColors.warmColor
                              : AppColors.greyColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: width * 0.03),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back();
                        clearChatHistory();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryColor,
                        foregroundColor: AppColors.whiteColor,
                        padding: EdgeInsets.symmetric(vertical: height * 0.015),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        StrConst.chatClear.tr,
                        style: context.textTheme.titleSmall?.copyWith(
                          color: AppColors.whiteColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> refreshMessages() async {
    currentSkip.value = 0;
    hasMoreMessages.value = true;
    messages.clear();
    _processedMessageIds.clear();
    await fetchChatMessages();
  }

  void _scrollToBottom() {
    if (scrollController.hasClients) {
      scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  bool isMyMessage(int senderId) {
    return senderId == app.userModel.value.id;
  }
}

class _OptionTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final VoidCallback onTap;

  const _OptionTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: width * 0.04,
          vertical: height * 0.017,
        ),
        margin: EdgeInsets.only(bottom: height * 0.01),
        decoration: BoxDecoration(
          color: Get.isDarkMode
              ? AppColors.warmColor.withValues(alpha: 0.05)
              : AppColors.greyColor.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(width * 0.02),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: iconColor, size: width * 0.05),
            ),
            SizedBox(width: width * 0.04),
            Expanded(
              child: Text(
                title,
                style: Get.context!.textTheme.titleSmall?.copyWith(
                  color: Get.isDarkMode
                      ? AppColors.warmColor
                      : AppColors.secondaryColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

extension on ChatMessageModel {
  bool isMyMessage(int userId) => senderId == userId;
}

extension on ChatModel {
  ChatModel copyWith({int? roomId, int? isBlocked}) {
    return ChatModel(
      roomId: roomId ?? this.roomId,
      roomType: this.roomType,
      name: this.name,
      description: this.description,
      groupCoverImage: this.groupCoverImage,
      createdAt: this.createdAt,
      memberStatus: this.memberStatus,
      lastMessageId: this.lastMessageId,
      lastMessage: this.lastMessage,
      lastMessageType: this.lastMessageType,
      lastMessageTime: this.lastMessageTime,
      lastSenderId: this.lastSenderId,
      senderFName: this.senderFName,
      senderLName: this.senderLName,
      senderProfileImg: this.senderProfileImg,
      unreadCount: this.unreadCount,
      isSocketConnected: this.isSocketConnected,
      isOnlineStatus: this.isOnlineStatus,
      lastSeen: this.lastSeen,
      hometownCity: this.hometownCity,
      birthplaceCity: this.birthplaceCity,
      currentCity: this.currentCity,
      familyCity: this.familyCity,
      isBlocked: isBlocked ?? this.isBlocked,
      requestId: this.requestId,
      requestStatus: this.requestStatus,
      isRequest: this.isRequest,
    );
  }
}
