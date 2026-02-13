import 'dart:io';
import 'dart:async';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/app_colors.dart';
import 'package:flutter_kinori/core/constants/string_constants.dart';
import 'package:flutter_kinori/core/services/init_service.dart';
import 'package:flutter_kinori/core/services/socket_service.dart';
import 'package:flutter_kinori/data/models/chat_message_model.dart';
import 'package:flutter_kinori/data/models/group_chat_model.dart';
import 'package:flutter_kinori/domain/repositories/chat_repo.dart';
import 'package:flutter_kinori/presentation/utils/custom_toast_and_loader_component.dart';
import 'package:flutter_kinori/presentation/utils/toast_view.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:html_unescape/html_unescape.dart';
import '../../../core/utils/logger.dart';
import '../../chat/chat_room/report_dialog.dart';
import '../../chat/message_queue_service.dart';

class GroupChatRoomCtrl extends GetxController {
  final ChatRepo chatRepo;
  final HtmlUnescape htmlUnescape = HtmlUnescape();

  GroupChatRoomCtrl(this.chatRepo);

  late GroupChatModel chat;

  RxList<ChatMessageModel> messages = <ChatMessageModel>[].obs;
  RxBool isLoading = false.obs;
  RxBool hasMoreMessages = true.obs;
  RxInt currentSkip = 0.obs;
  final int pageLimit = 50;

  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();
  final FocusNode messageFocusNode = FocusNode();

  final ImagePicker _imagePicker = ImagePicker();

  Rx<File?> selectedFile = Rx<File?>(null);
  RxInt selectedFileType = 0.obs;

  RxBool isEmojiPickerVisible = false.obs;
  RxBool socketInitialized = false.obs;
  RxBool isSocketConnected = true.obs;
  RxBool hasNetworkConnection = true.obs;
  RxBool isSendingMessage = false.obs;

  Worker? _socketWorker;
  Timer? _networkCheckTimer;
  Timer? _reconnectTimer;

  @override
  void onInit() {
    super.onInit();

    try {
      chat = Get.arguments as GroupChatModel;
    } catch (e) {
      logger.e("Error getting chat arguments: $e");
      Get.back();
      return;
    }

    _initializeController();
  }

  void _initializeController() {
    try {
      app.setActiveRoom(chat.roomId);

      _initializeMessageQueue();
      _setupScrollListener();
      _setupFocusListener();
      _setupSocketListener();
      _setupSocketStatusListener();
      _startNetworkMonitoring();

      fetchChatMessages();
      _joinRoomSafely();
      _processPendingMessages();
    } catch (e) {
      logger.e("Error initializing controller: $e");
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
            messages.removeWhere((msg) => msg.id == message.tempMessageId);
            messages.refresh();
          } else {
            throw Exception(response.message);
          }
        } catch (e) {
          rethrow;
        }
      },
    );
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
    if (!connectSocket.isConnected.value) {
      _reconnectTimer?.cancel();
      _reconnectTimer = Timer.periodic(const Duration(milliseconds: 500), (timer) {
        if (connectSocket.isConnected.value) {
          timer.cancel();
          connectSocket.joinRoom(chat.roomId);
          _processPendingMessages();
        }
      });

      Future.delayed(const Duration(seconds: 5), () {
        _reconnectTimer?.cancel();
      });
    } else {
      _processPendingMessages();
    }
  }

  void _setupSocketStatusListener() {
    ever(connectSocket.isConnected, (connected) {
      isSocketConnected.value = connected;
      if (connected && hasNetworkConnection.value) {
        _processPendingMessages();
        Future.delayed(const Duration(milliseconds: 800), () {
          if (connectSocket.isConnected.value) {
            connectSocket.joinRoom(chat.roomId);
          }
        });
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

  void _joinRoomSafely() {
    try {
      if (connectSocket.hasSocket) {
        logger.f('🟢 [JOIN_ROOM] Joining room: ${chat.roomId}');
        connectSocket.joinRoom(chat.roomId);
        socketInitialized.value = true;
      } else {
        logger.w('⚠️ [JOIN_ROOM] Socket not initialized, initializing...');
        connectSocket.initialize();

        Future.delayed(const Duration(seconds: 2), () {
          if (connectSocket.hasSocket) {
            logger.f('🟢 [JOIN_ROOM] Joining room after retry: ${chat.roomId}');
            connectSocket.joinRoom(chat.roomId);
            socketInitialized.value = true;
          } else {
            logger.e('❌ [JOIN_ROOM] Socket initialization failed');
          }
        });
      }
    } catch (e) {
      logger.e('❌ [JOIN_ROOM] Error: $e');
    }
  }

  @override
  void onClose() async {
    try {
      await markRoomAsRead();

      if (connectSocket.hasSocket) {
        logger.f('🔴 [LEAVE_ROOM] Leaving room: ${chat.roomId}');
        connectSocket.leaveRoom(chat.roomId);
      }

      app.setActiveRoom(null);

      messageController.dispose();
      scrollController.dispose();
      messageFocusNode.dispose();
      _networkCheckTimer?.cancel();
      _reconnectTimer?.cancel();

      _socketWorker?.dispose();
    } catch (e) {
      logger.e('Error in onClose: $e');
    }

    super.onClose();
  }

  void _setupFocusListener() {
    try {
      messageFocusNode.addListener(() {
        if (messageFocusNode.hasFocus) {
          isEmojiPickerVisible.value = false;
        }
      });
    } catch (e) {
      logger.e('Error setting up focus listener: $e');
    }
  }

  Future<void> markRoomAsRead() async {
    if (messages.isEmpty) return;

    try {
      final lastMessage = messages.first;

      await chatRepo.markRoomAsRead(
        roomId: chat.roomId,
        lastMessageId: lastMessage.id,
      );
    } catch (e) {
      logger.e('Error marking room as read: $e');
    }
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

  void _setupSocketListener() {
    try {
      final Set<int> deletedMessageIds = {};

      _socketWorker = ever(connectSocket.socketData, (data) {
        if (data == null || data.isEmpty) return;

        try {
          if (data.containsKey('message_deleted')) {
            _handleMessageDeleted(data['message_deleted'], deletedMessageIds);
          }

          if (data.containsKey('new_message')) {
            _handleNewMessage(data['new_message'], deletedMessageIds);
          }

          if (data.containsKey('room_read_update')) {
            _handleRoomReadUpdate(data['room_read_update']);
          }

          if (data.containsKey('message_edited')) {
            _handleMessageEdited(data['message_edited']);
          }

          if (data.containsKey('chat_cleared')) {
            _handleChatCleared(data['chat_cleared']);
          }
        } catch (e) {
          logger.e('Error handling socket event: $e');
        }
      });
    } catch (e) {
      logger.e('Error setting up socket listener: $e');
    }
  }

  void _handleMessageDeleted(dynamic deleteData, Set<int> deletedMessageIds) {
    try {
      logger.f('🗑️ [MESSAGE_DELETED] Event received in GroupChatRoomCtrl');

      if (deleteData is List && deleteData.isNotEmpty) {
        final firstDelete = deleteData[0];
        if (firstDelete is Map) {
          final castedDelete = Map<String, dynamic>.from(firstDelete);
          _processDeletedMessage(castedDelete, deletedMessageIds);
        }
      } else if (deleteData is Map) {
        final castedDelete = Map<String, dynamic>.from(deleteData);
        _processDeletedMessage(castedDelete, deletedMessageIds);
      }
    } catch (e) {
      logger.e('Error handling message deleted: $e');
    }
  }

  void _processDeletedMessage(Map<String, dynamic> deleteData, Set<int> deletedMessageIds) {
    try {
      logger.f('🗑️ [MESSAGE_DELETED] Data: room_id=${deleteData['room_id']}, message_id=${deleteData['id'] ?? deleteData['message_id']}');

      if (deleteData['room_id'] == chat.roomId) {
        final messageId = deleteData['id'] ?? deleteData['message_id'];
        if (messageId != null) {
          deletedMessageIds.add(messageId);
          _handleMessageDeletedInRoom(deleteData);
        }
      }
    } catch (e) {
      logger.e('Error processing deleted message: $e');
    }
  }

  void _handleNewMessage(dynamic messageData, Set<int> deletedMessageIds) {
    try {
      logger.f('📨 [NEW_MESSAGE] Event received in GroupChatRoomCtrl');

      if (messageData is! List || messageData.isEmpty) return;

      final firstMessage = messageData[0];
      if (firstMessage is! Map) return;

      final castedMessage = Map<String, dynamic>.from(firstMessage);

      logger.f('📨 [NEW_MESSAGE] Data: room_id=${castedMessage['room_id']}, sender_id=${castedMessage['sender_id']}, message_id=${castedMessage['id']}');

      if (castedMessage['room_id'] != chat.roomId) return;

      final messageId = castedMessage['id'];
      final senderId = castedMessage['sender_id'];
      final currentUserId = app.userModel.value?.id ?? 0;

      if (deletedMessageIds.contains(messageId)) {
        logger.f('⚠️ [NEW_MESSAGE] Skipping deleted message: $messageId');
        return;
      }

      if (castedMessage['status'] == -1) {
        logger.f('⚠️ [NEW_MESSAGE] Skipping message with status -1');
        return;
      }

      if (senderId == currentUserId) {
        messages.removeWhere((msg) => msg.senderId == currentUserId && msg.id > 1000000000000);
      }

      final exists = messages.any((msg) => msg.id == messageId);
      if (exists) {
        logger.f('⚠️ [NEW_MESSAGE] Message already exists in list, skipping');
        return;
      }

      final newMessage = ChatMessageModel.fromJson(castedMessage);

      logger.f('✅ [NEW_MESSAGE] Adding message to list');
      messages.insert(0, newMessage);
      messages.refresh();
      _scrollToBottom();


    } catch (e) {
      logger.e('Error handling new message: $e');
    }
  }

  void _handleRoomReadUpdate(dynamic updateData) {
    try {
      logger.f('👁️ [ROOM_READ_UPDATE] Event received in GroupChatRoomCtrl');

      if (updateData is! Map) return;

      final Map<String, dynamic> castedUpdate = Map<String, dynamic>.from(updateData);
      logger.f('👁️ [ROOM_READ_UPDATE] Data: room_id=${castedUpdate['room_id']}, user_id=${castedUpdate['user_id']}');

      if (castedUpdate['room_id'] == chat.roomId) {
        _updateMessageStatus(castedUpdate);
      }
    } catch (e) {
      logger.e('Error handling room read update: $e');
    }
  }

  void _handleMessageEdited(dynamic editData) {
    try {
      logger.f('✏️ [MESSAGE_EDITED] Event received in GroupChatRoomCtrl');

      if (editData is List && editData.isNotEmpty) {
        final firstEdit = editData[0];
        if (firstEdit is Map) {
          final castedEdit = Map<String, dynamic>.from(firstEdit);
          _processEditedMessage(castedEdit);
        }
      } else if (editData is Map) {
        final castedEdit = Map<String, dynamic>.from(editData);
        _processEditedMessage(castedEdit);
      }
    } catch (e) {
      logger.e('Error handling message edited: $e');
    }
  }

  void _processEditedMessage(Map<String, dynamic> editData) {
    try {
      logger.f('✏️ [MESSAGE_EDITED] Data: room_id=${editData['room_id']}, message_id=${editData['id'] ?? editData['message_id']}');

      if (editData['room_id'] == chat.roomId) {
        _handleMessageEditedInRoom(editData);
      }
    } catch (e) {
      logger.e('Error processing edited message: $e');
    }
  }

  void _handleChatCleared(dynamic clearData) {
    try {
      logger.f('🧹 [CHAT_CLEARED] Event received in GroupChatRoomCtrl');

      if (clearData is Map && clearData['room_id'] == chat.roomId) {
        logger.f('🧹 [CHAT_CLEARED] Clearing messages for room: ${chat.roomId}');
        messages.clear();
      }
    } catch (e) {
      logger.e('Error handling chat cleared: $e');
    }
  }

  void _handleMessageDeletedInRoom(Map<String, dynamic> deleteData) {
    try {
      final int messageId;

      if (deleteData.containsKey('id')) {
        messageId = deleteData['id'];
      } else if (deleteData.containsKey('message_id')) {
        messageId = deleteData['message_id'];
      } else {
        return;
      }

      final index = messages.indexWhere((msg) => msg.id == messageId);

      if (index != -1) {
        logger.f('✅ [MESSAGE_DELETED] Marking message as deleted: $messageId');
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
          createdAt: msg.createdAt,
          updatedAt: msg.updatedAt,
          fName: msg.fName,
          lName: msg.lName,
          profileImg: msg.profileImg,
        );

        messages.refresh();
      }
    } catch (e) {
      logger.e('Error handling message deleted in room: $e');
    }
  }

  void _handleMessageEditedInRoom(Map<String, dynamic> editData) {
    try {
      final int messageId;
      final String newContent;

      if (editData.containsKey('id')) {
        messageId = editData['id'];
        newContent = editData['content'] ?? '';
      } else if (editData.containsKey('message_id')) {
        messageId = editData['message_id'];
        newContent = editData['new_content'] ?? editData['content'] ?? '';
      } else {
        return;
      }

      final index = messages.indexWhere((msg) => msg.id == messageId);

      if (index != -1) {
        logger.f('✅ [MESSAGE_EDITED] Updating message: $messageId');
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
          createdAt: msg.createdAt,
          updatedAt: msg.updatedAt,
          fName: msg.fName,
          lName: msg.lName,
          profileImg: msg.profileImg,
        );

        messages.refresh();
      }
    } catch (e) {
      logger.e('Error handling message edited in room: $e');
    }
  }

  void _updateMessageStatus(Map<String, dynamic> updateData) {
    try {
      logger.f('✅ [ROOM_READ_UPDATE] Updating message status to READ');

      final userId = updateData['user_id'];
      final currentUserId = app.userModel.value?.id ?? 0;

      if (userId == currentUserId) return;

      for (var i = 0; i < messages.length; i++) {
        final msg = messages[i];
        if (msg.senderId == currentUserId) {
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
            createdAt: msg.createdAt,
            updatedAt: msg.updatedAt,
            fName: msg.fName,
            lName: msg.lName,
            profileImg: msg.profileImg,
          );
        }
      }
      messages.refresh();
    } catch (e) {
      logger.e('Error updating message status: $e');
    }
  }

  Future<void> fetchChatMessages({bool isPagination = false}) async {
    if (isLoading.value || (!hasMoreMessages.value && isPagination)) return;

    try {
      isLoading.value = true;

      final queryParams = {
        'room_id': chat.roomId,
        'skip': currentSkip.value,
        'limit': pageLimit,
      };

      final response = await chatRepo.getChatMessages(queryParams: queryParams);

      if (response.isSuccess && response.data != null) {
        if (response.data is List) {
          final List<ChatMessageModel> newMessages = (response.data as List)
              .map((json) => ChatMessageModel.fromJson(json))
              .toList();

          if (isPagination) {
            if (newMessages.isEmpty) {
              hasMoreMessages.value = false;
            } else {
              messages.addAll(newMessages);
              currentSkip.value += newMessages.length;

              if (newMessages.length < pageLimit) {
                hasMoreMessages.value = false;
              }
            }
          } else {
            if (newMessages.isEmpty) {
              hasMoreMessages.value = false;
              messages.clear();
            } else {
              messages.value = newMessages;
              currentSkip.value = newMessages.length;

              if (newMessages.length < pageLimit) {
                hasMoreMessages.value = false;
              }

              Future.delayed(const Duration(milliseconds: 100), () {
                _scrollToBottom();
              });
            }
          }
        }
      } else {
        if (response.message.isNotEmpty) {
          CustomToastMessage.showToast(
            response.message,
            ToastType.error,
          );
        }
      }
    } catch (e) {
      logger.e('Error fetching chat messages: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> onSuggestionTap(String text) async {
    if (isSendingMessage.value) return;

    try {
      final unescapedText = htmlUnescape.convert(text);
      await _sendMessageInternal(messageText: unescapedText);
    } catch (e) {
      logger.e('Error on suggestion tap: $e');
    }
  }

  Future<void> sendMessage() async {
    final rawText = messageController.text.trim();
    final messageText = htmlUnescape.convert(rawText);
    final hasText = messageText.isNotEmpty;
    final hasFile = selectedFile.value != null;

    if ((!hasText && !hasFile) || isSendingMessage.value) return;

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
    isSendingMessage.value = true;
    final tempMessageId = DateTime.now().millisecondsSinceEpoch;

    final Map<String, dynamic> messageData = {
      'message_type': file != null ? fileType! : 1,
      'room_id': chat.roomId,
    };

    if (messageText != null && messageText.isNotEmpty) {
      messageData['content'] = messageText;
    } else if (file == null) {
      messageData['content'] = '';
    }

    try {
      final canSendNow = isSocketConnected.value && hasNetworkConnection.value;

      final tempMessage = ChatMessageModel(
        id: tempMessageId,
        roomId: chat.roomId,
        senderId: app.userModel.value?.id ?? 0,
        messageType: file != null ? fileType! : 1,
        content: messageText ?? '',
        fileUrl: file?.path,
        edited: 0,
        isReported: 0,
        status: canSendNow ? 1 : 0,
        createdAt: DateTime.now().toUtc().toIso8601String(),
        updatedAt: DateTime.now().toUtc().toIso8601String(),
        fName: app.userModel.value?.fName ?? '',
        lName: app.userModel.value?.lName,
        profileImg: app.userModel.value?.profileImg?? '',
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

      final response = await chatRepo.sendMessage(data: messageData, file: file);

      if (response.isSuccess) {
        messages.removeWhere((msg) => msg.id == tempMessageId);
        messages.refresh();
      } else {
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

        if (response.message.isNotEmpty) {
          CustomToastMessage.showToast(response.message, ToastType.error);
        }
      }
    } catch (e) {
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
      logger.e('Error sending message: $e');
    } finally {
      isSendingMessage.value = false;
    }
  }

  Future<void> onAttachmentTap() async {
    try {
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
              ListTile(
                leading: Icon(Icons.photo_library, color: AppColors.primaryColor),
                title: Text(
                  StrConst.chatChooseFromGallery.tr,
                  style: Get.context!.textTheme.titleSmall,
                ),
                onTap: () {
                  Get.back();
                  pickImage();
                },
              ),
              ListTile(
                leading: Icon(Icons.camera_alt, color: AppColors.primaryColor),
                title: Text(
                  StrConst.chatTakePhoto.tr,
                  style: Get.context!.textTheme.titleSmall,
                ),
                onTap: () {
                  Get.back();
                  takePhoto();
                },
              ),
              ListTile(
                leading: Icon(Icons.video_library, color: AppColors.primaryColor),
                title: Text(StrConst.chatChooseVideo.tr, style: Get.context!.textTheme.titleSmall),
                onTap: () {
                  Get.back();
                  pickVideo();
                },
              ),
            ],
          ),
        ),
      );
    } catch (e) {
      logger.e('Error on attachment tap: $e');
    }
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
    } catch (e) {
      logger.e('Error picking image: $e');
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
    } catch (e) {
      logger.e('Error taking photo: $e');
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
        selectedFileType.value = 2;
      }
    } catch (e) {
      logger.e('Error picking video: $e');
      CustomToastMessage.showToast(
        StrConst.chatFailedToPickVideo.tr,
        ToastType.error,
      );
    }
  }

  void clearSelectedFile() {
    try {
      selectedFile.value = null;
      selectedFileType.value = 0;
    } catch (e) {
      logger.e('Error clearing selected file: $e');
    }
  }

  void onEmojiTap() {
    try {
      messageFocusNode.unfocus();
      isEmojiPickerVisible.value = !isEmojiPickerVisible.value;
    } catch (e) {
      logger.e('Error on emoji tap: $e');
    }
  }

  void hideEmojiPicker() {
    try {
      isEmojiPickerVisible.value = false;
    } catch (e) {
      logger.e('Error hiding emoji picker: $e');
    }
  }

  void onEmojiSelected(Emoji emoji) {
    try {
      messageController.text += emoji.emoji;
    } catch (e) {
      logger.e('Error on emoji selected: $e');
    }
  }

  Widget buildEmojiPicker() {
    return SizedBox(
      height: 250,
      child: EmojiPicker(
        onEmojiSelected: (category, emoji) {
          onEmojiSelected(emoji);
        },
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

  Future<void> deleteMessage(int messageId, int deleteFor) async {
    try {
      final response = await chatRepo.deleteMessage(
        messageId: messageId,
        deleteFor: deleteFor,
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
        }

        CustomToastMessage.showToast(
          StrConst.chatMessageDeleted.tr,
          ToastType.success,
        );
      } else if (response.message.isNotEmpty) {
        CustomToastMessage.showToast(
          response.message,
          ToastType.error,
        );
      }
    } catch (e) {
      logger.e('Error deleting message: $e');
    }
  }

  Future<void> clearChatHistory() async {
    try {
      if (messages.isEmpty) {
        CustomToastMessage.showToast(
          'No messages to clear',
          ToastType.info,
        );
        return;
      }

      if (selectedFile.value != null) {
        CustomToastMessage.showToast(
          'Please wait for file upload to complete',
          ToastType.info,
        );
        return;
      }

      final lastMessage = messages.first;

      final response = await chatRepo.clearChatHistory(
        roomId: chat.roomId,
        fromMessageId: lastMessage.id,
      );

      if (response.isSuccess) {
        messages.clear();
        currentSkip.value = 0;
        hasMoreMessages.value = true;
      } else if (response.message.isNotEmpty) {
        CustomToastMessage.showToast(
          response.message,
          ToastType.error,
        );
      }
    } catch (e) {
      logger.e('Error clearing chat history: $e');
    }
  }

  Future<void> editMessage(int messageId, String newContent) async {
    try {
      final unescapedContent = htmlUnescape.convert(newContent);

      final response = await chatRepo.editMessage(
        messageId: messageId,
        newContent: unescapedContent,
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
            content: unescapedContent,
            fileUrl: msg.fileUrl,
            replyTo: msg.replyTo,
            edited: 1,
            isReported: msg.isReported,
            status: msg.status,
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
      } else if (response.message.isNotEmpty) {
        CustomToastMessage.showToast(
          response.message,
          ToastType.error,
        );
      }
    } catch (e) {
      logger.e('Error editing message: $e');
    }
  }

  bool _isDeletedMessage(String content) {
    return content == '__DELETED_MESSAGE__' ||
        content.toLowerCase().contains('this message was deleted') ||
        content.toLowerCase().contains('deleted');
  }

  void showMessageOptions(ChatMessageModel message) {
    try {
      final context = Get.context;
      if (context == null) return;

      final width = MediaQuery.of(context).size.width;
      final height = MediaQuery.of(context).size.height;

      final isDeletedMessage = _isDeletedMessage(message.content);

      Get.bottomSheet(
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: width * 0.05,
            vertical: height * 0.02,
          ),
          decoration: BoxDecoration(
            color: Get.isDarkMode ? AppColors.secondaryColor : AppColors.whiteColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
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
              if (isMyMessage(message.senderId) &&
                  message.messageType == 1 &&
                  !isDeletedMessage)
                _OptionTile(
                  icon: Icons.edit_outlined,
                  iconColor: Get.isDarkMode ? AppColors.primaryColor : AppColors.primaryColor,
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
                      final index = messages.indexWhere((m) => m.id == message.id);

                      if (index != -1) {
                        messages[index].isReported = 1;   // 👈 mark reported
                        messages.refresh();               // 👈 force rebuild
                      }
                    }

                  },
                ),

              SizedBox(height: height * 0.02),
            ],
          ),
        ),
        backgroundColor: Colors.transparent,
      );
    } catch (e) {
      logger.e('Error showing message options: $e');
    }
  }

  void _showEditDialog(ChatMessageModel message) {
    try {
      final editController = TextEditingController(text: message.content);
      final context = Get.context;
      if (context == null) return;

      final width = MediaQuery.of(context).size.width;
      final height = MediaQuery.of(context).size.height;

      Get.dialog(
        Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: EdgeInsets.all(width * 0.05),
            decoration: BoxDecoration(
              color: Get.isDarkMode ? AppColors.secondaryColor : AppColors.whiteColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.edit,
                      color: Get.isDarkMode ? AppColors.primaryColor : AppColors.primaryColor,
                      size: 24,
                    ),
                    SizedBox(width: width * 0.03),
                    Text(
                      StrConst.chatEditMessage.tr,
                      style: context.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: Get.isDarkMode ? AppColors.warmColor : AppColors.secondaryColor,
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
                      color: Get.isDarkMode ? AppColors.warmColor : AppColors.secondaryColor,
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
                            color: Get.isDarkMode ? AppColors.warmColor : AppColors.greyColor,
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
                          if (newContent.isNotEmpty && newContent != message.content) {
                            Get.back();
                            editMessage(message.id, newContent);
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
    } catch (e) {
      logger.e('Error showing edit dialog: $e');
    }
  }

  Future<void> refreshMessages() async {
    try {
      currentSkip.value = 0;
      hasMoreMessages.value = true;
      messages.clear();
      await fetchChatMessages();
    } catch (e) {
      logger.e('Error refreshing messages: $e');
    }
  }

  void _scrollToBottom() {
    try {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    } catch (e) {
      logger.e('Error scrolling to bottom: $e');
    }
  }

  bool isMyMessage(int senderId) {
    try {
      return senderId == (app.userModel.value?.id ?? 0);
    } catch (e) {
      logger.e('Error checking if my message: $e');
      return false;
    }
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
              child: Icon(
                icon,
                color: iconColor,
                size: width * 0.05,
              ),
            ),
            SizedBox(width: width * 0.04),
            Expanded(
              child: Text(
                title,
                style: Get.context!.textTheme.titleSmall?.copyWith(
                  color: Get.isDarkMode ? AppColors.warmColor : AppColors.secondaryColor,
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
  bool isMyMessage(int userId) {
    return senderId == userId;
  }
}