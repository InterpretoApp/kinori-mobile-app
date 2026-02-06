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
import 'package:flutter_kinori/presentation/utils/custom_toast_and_loader_component.dart';
import 'package:flutter_kinori/presentation/utils/toast_view.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:html_unescape/html_unescape.dart';

import '../../../core/services/chat_event_service.dart';

class ChatRoomCtrl extends GetxController {
  final ChatRepo chatRepo;
  final HtmlUnescape htmlUnescape = HtmlUnescape();

  ChatRoomCtrl(this.chatRepo);

  late ChatModel chat;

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

  RxInt messagesSentCount = 0.obs;
  RxBool showVerificationBanner = false.obs;
  final int verificationMessageThreshold = 5;

  RxBool isRequestPending = false.obs;
  RxBool isProcessingRequest = false.obs;

  RxBool isSendingMessage = false.obs;
  RxBool chatCleared = false.obs;

  @override
  void onInit() {
    chat = Get.arguments as ChatModel;
    isRequestPending.value = chat.isPendingRequest;

    if (chat.roomId != null) {
      app.setActiveRoom(chat.roomId);
      connectSocket.joinRoom(chat.roomId!);
    }

    _setupScrollListener();
    _setupSocketListener();
    _setupFocusListener();
    fetchChatMessages();
    super.onInit();
  }

  @override
  void onClose() {
    if (messages.isNotEmpty && chat.roomId != null) {
      final lastMessage = messages.first;
      chatRepo
          .markRoomAsRead(roomId: chat.roomId!, lastMessageId: lastMessage.id)
          .catchError((_) {});
    }

    if (chat.roomId != null) {
      connectSocket.leaveRoom(chat.roomId!);
    }

    app.setActiveRoom(null);
    messageController.dispose();
    scrollController.dispose();
    messageFocusNode.dispose();

    super.onClose();
  }

  void _setupFocusListener() {
    messageFocusNode.addListener(() {
      if (messageFocusNode.hasFocus) {
        isEmojiPickerVisible.value = false;
      }
    });
  }

  Future<void> markRoomAsRead() async {
    if (messages.isEmpty || chat.roomId == null) return;

    try {
      final lastMessage = messages.first;
      await chatRepo.markRoomAsRead(
        roomId: chat.roomId!,
        lastMessageId: lastMessage.id,
      );
    } catch (e) {}
  }

  void _setupScrollListener() {
    scrollController.addListener(() {
      if (scrollController.position.pixels >=
          scrollController.position.maxScrollExtent - 200) {
        if (!isLoading.value && hasMoreMessages.value) {
          fetchChatMessages(isPagination: true);
        }
      }
    });
  }

  void _setupSocketListener() {
    final Set<int> deletedMessageIds = {};

    ever(connectSocket.socketData, (data) {
      if (data.containsKey('message_deleted')) {
        final deleteData = data['message_deleted'];

        if (deleteData is List && deleteData.isNotEmpty) {
          final firstDelete = deleteData[0];
          if (firstDelete is Map) {
            final castedDelete = Map<String, dynamic>.from(firstDelete);
            if (castedDelete['room_id'] == chat.roomId) {
              final messageId =
                  castedDelete['id'] ?? castedDelete['message_id'];
              if (messageId != null) {
                deletedMessageIds.add(messageId);
                _handleMessageDeletedInRoom(castedDelete);
              }
            }
          }
        } else if (deleteData is Map) {
          final castedDelete = Map<String, dynamic>.from(deleteData);
          if (castedDelete['room_id'] == chat.roomId) {
            final messageId = castedDelete['id'] ?? castedDelete['message_id'];
            if (messageId != null) {
              deletedMessageIds.add(messageId);
              _handleMessageDeletedInRoom(castedDelete);
            }
          }
        }
      }

      if (data.containsKey('new_message')) {
        final messageData = data['new_message'];

        if (messageData is List && messageData.isNotEmpty) {
          final firstMessage = messageData[0];

          if (firstMessage['room_id'] == chat.roomId) {
            final messageId = firstMessage['id'];

            if (deletedMessageIds.contains(messageId)) {
              return;
            }

            if (firstMessage['status'] == -1) {
              return;
            }

            final newMessage = ChatMessageModel.fromJson(firstMessage);
            final currentUserId = app.userModel.value.id;

            if (newMessage.senderId == currentUserId) {
              messages.removeWhere((msg) =>
              msg.senderId == currentUserId &&
                  msg.id > 1000000000000
              );
            }

            final exists = messages.any((msg) => msg.id == newMessage.id);
            if (!exists) {
              messages.insert(0, newMessage);
              messages.refresh();
              _scrollToBottom();

              if (!newMessage.isMyMessage(currentUserId)) {
                markRoomAsRead();
              }
            }
          }
        }
      }

      if (data.containsKey('room_read_update')) {
        final updateData = data['room_read_update'];

        if (updateData is List && updateData.isNotEmpty) {
          final firstUpdate = updateData[0];
          if (firstUpdate is Map) {
            final castedUpdate = Map<String, dynamic>.from(firstUpdate);
            if (castedUpdate['room_id'] == chat.roomId) {
              _updateMessageStatus(castedUpdate);
            }
          }
        } else if (updateData is Map) {
          final castedUpdate = Map<String, dynamic>.from(updateData);
          if (castedUpdate['room_id'] == chat.roomId) {
            _updateMessageStatus(castedUpdate);
          }
        }
      }

      if (data.containsKey('message_edited')) {
        final editData = data['message_edited'];

        if (editData is List && editData.isNotEmpty) {
          final firstEdit = editData[0];
          if (firstEdit is Map) {
            final castedEdit = Map<String, dynamic>.from(firstEdit);
            if (castedEdit['room_id'] == chat.roomId) {
              _handleMessageEditedInRoom(castedEdit);
            }
          }
        } else if (editData is Map) {
          final castedEdit = Map<String, dynamic>.from(editData);
          if (castedEdit['room_id'] == chat.roomId) {
            _handleMessageEditedInRoom(castedEdit);
          }
        }
      }

      if (data.containsKey('chat_cleared')) {
        final clearData = data['chat_cleared'];
        if (clearData is Map && clearData['room_id'] == chat.roomId) {
          messages.clear();
          chatCleared.value = true;
        }
      }
    });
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

      if (chat.roomId != null) {
        ChatEventService.instance.clearMessageEvents(chat.roomId!, messageId);
      }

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
          status: msg.status,
          createdAt: msg.createdAt,
          updatedAt: msg.updatedAt,
          fName: msg.fName,
          lName: msg.lName,
          profileImg: msg.profileImg,
        );

        messages.refresh();
      }
    } catch (e) {}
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
        newContent = editData['content'] ?? editData['new_content'] ?? '';
      } else {
        return;
      }

      final index = messages.indexWhere((msg) => msg.id == messageId);

      if (index != -1) {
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
          status: msg.status,
          createdAt: msg.createdAt,
          updatedAt: msg.updatedAt,
          fName: msg.fName,
          lName: msg.lName,
          profileImg: msg.profileImg,
        );

        messages.refresh();
      }
    } catch (e) {}
  }

  void _updateMessageStatus(Map<String, dynamic> updateData) {
    try {
      final roomId = updateData['room_id'];
      final userId = updateData['user_id'];
      final lastMessageId = updateData['last_message_id'];
      final currentUserId = app.userModel.value.id;

      if (roomId != chat.roomId) {
        return;
      }

      if (userId == currentUserId) {
        return;
      }

      bool hasUpdates = false;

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
            status: 3,
            createdAt: msg.createdAt,
            updatedAt: msg.updatedAt,
            fName: msg.fName,
            lName: msg.lName,
            profileImg: msg.profileImg,
          );
          hasUpdates = true;
        }
      }

      if (hasUpdates) {
        messages.refresh();
      }
    } catch (e) {}
  }

  void _checkVerificationBanner() {
    if (messagesSentCount.value >= verificationMessageThreshold && !showVerificationBanner.value) {
      showVerificationBanner.value = true;
    }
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
              chatCleared.value = true;
            } else {
              messages.value = newMessages;
              currentSkip.value = newMessages.length;
              chatCleared.value = false;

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
        CustomToastMessage.showToast(response.message, ToastType.error);
      }
    } catch (e) {
      // CustomToastMessage.showToast(StrConst.somethingWentWrong.tr, ToastType.error);
    } finally {
      isLoading.value = false;
    }
  }

  void onSuggestionTap(String text) {
    final unescapedText = htmlUnescape.convert(text);
    sendQuickMessage(unescapedText);
  }


  Future<void> sendQuickMessage(String messageText) async {
    if (messageText.isEmpty) return;
    if (isRequestPending.value) return;
    if (isSendingMessage.value) return;

    if (chatCleared.value) {
      chatCleared.value = false;
    }

    isSendingMessage.value = true;

    final tempMessageId = DateTime.now().millisecondsSinceEpoch;

    try {
      final Map<String, dynamic> messageData = {
        'message_type': 1,
        'content': messageText,
      };

      if (chat.roomType == 1 && chat.roomId != null) {
        messageData['room_id'] = chat.roomId;
      } else {
        messageData['receiver_id'] = chat.lastSenderId;
      }

      final tempMessage = ChatMessageModel(
        id: tempMessageId,
        roomId: chat.roomId ?? 0,
        senderId: app.userModel.value.id,
        messageType: 1,
        content: messageText,
        fileUrl: null,
        edited: 0,
        status: 1,
        createdAt: DateTime.now().toUtc().toIso8601String(),
        updatedAt: DateTime.now().toUtc().toIso8601String(),
        fName: app.userModel.value.fName,
        lName: app.userModel.value.lName,
        profileImg: app.userModel.value.profileImg,
      );

      messages.insert(0, tempMessage);
      _scrollToBottom();

      final response = await chatRepo.sendMessage(data: messageData, file: null);

      messages.removeWhere((msg) => msg.id == tempMessageId);

      if (response.isSuccess) {
        messagesSentCount.value++;
        _checkVerificationBanner();
      } else {
        CustomToastMessage.showToast(response.message, ToastType.error);
      }
    } catch (e) {
      messages.removeWhere((msg) => msg.id == tempMessageId);
    } finally {
      isSendingMessage.value = false;
    }
  }




  Future<void> onAttachmentTap() async {
    messageFocusNode.unfocus();
    isEmojiPickerVisible.value = false;

    await Get.bottomSheet(
      Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.warmColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(
                Icons.photo_library,
                color: AppColors.primaryColor,
              ),
              title: Text(
                StrConst.chatChooseFromGallery.tr,
                style: Get.context!.textTheme.titleSmall?.copyWith(
                  color: AppColors.secondaryColor,
                ),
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
                style: Get.context!.textTheme.titleSmall?.copyWith(
                  color: AppColors.secondaryColor,
                ),
              ),
              onTap: () {
                Get.back();
                takePhoto();
              },
            ),
            ListTile(
              leading: Icon(Icons.video_library, color:AppColors.primaryColor),
              title: Text(StrConst.chatChooseVideo.tr),
              onTap: () {
                Get.back();
                pickVideo();
              },
            ),
          ],
        ),
      ),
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
    } catch (e) {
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
    } catch (e) {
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

  Future<void> submitVerification(int action) async {
    try {
      showVerificationBanner.value = false;

      final response = await chatRepo.submitVerification(
        userId: chat.lastSenderId,
        action: action,
      );

      if (response.isSuccess) {
        if (action == 1) {
          CustomToastMessage.showToast(
            StrConst.chatVerificationSubmitted.tr,
            ToastType.success,
          );
        } else if (action == 3) {
          CustomToastMessage.showToast(
            StrConst.chatReportSubmitted.tr,
            ToastType.success,
          );
        }
      } else {
        CustomToastMessage.showToast(response.message, ToastType.error);
      }
    } catch (e) {
    }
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

            if (chat.roomId != null) {
              connectSocket.leaveRoom(chat.roomId!);
            }

            app.setActiveRoom(newRoomId);
            connectSocket.joinRoom(newRoomId!);
          }

          currentSkip.value = 0;
          hasMoreMessages.value = true;
          messages.clear();

          await Future.delayed(const Duration(milliseconds: 500));

          int retryCount = 0;
          const maxRetries = 3;

          while (retryCount < maxRetries) {
            await fetchChatMessages();

            if (messages.isNotEmpty && newRoomId != null) {
              try {
                final lastMessage = messages.first;
                await chatRepo.markRoomAsRead(
                  roomId: newRoomId,
                  lastMessageId: lastMessage.id,
                );
                break;
              } catch (e) {}
            }

            retryCount++;
            if (retryCount < maxRetries && messages.isEmpty) {
              await Future.delayed(const Duration(milliseconds: 500));
            } else {
              break;
            }
          }
        } else {
          Get.back();
        }
      } else {
        CustomToastMessage.showToast(response.message, ToastType.error);
      }
    } catch (e) {
      // CustomToastMessage.showToast(StrConst.somethingWentWrong.tr, ToastType.error);
    } finally {
      isProcessingRequest.value = false;
    }
  }

  Future<void> sendMessage() async {
    final rawText = messageController.text.trim();
    final messageText = htmlUnescape.convert(rawText);
    final hasText = messageText.isNotEmpty;
    final hasFile = selectedFile.value != null;

    if (!hasText && !hasFile) return;
    if (isRequestPending.value) return;
    if (isSendingMessage.value) return;

    if (chatCleared.value) {
      chatCleared.value = false;
    }

    isSendingMessage.value = true;
    messageController.clear();

    final file = selectedFile.value;
    final fileType = selectedFileType.value;
    clearSelectedFile();

    final tempMessageId = DateTime.now().millisecondsSinceEpoch;

    try {
      final Map<String, dynamic> messageData = {
        'message_type': hasFile ? fileType : 1,
      };

      if (hasText) {
        messageData['content'] = messageText;
      } else if (!hasFile) {
        messageData['content'] = '';
      }

      if (chat.roomType == 1 && chat.roomId != null) {
        messageData['room_id'] = chat.roomId;
      } else {
        messageData['receiver_id'] = chat.lastSenderId;
      }

      final tempMessage = ChatMessageModel(
        id: tempMessageId,
        roomId: chat.roomId ?? 0,
        senderId: app.userModel.value.id,
        messageType: hasFile ? fileType : 1,
        content: hasText ? messageText : '',
        fileUrl: hasFile ? file!.path : null,
        edited: 0,
        status: 1,
        createdAt: DateTime.now().toUtc().toIso8601String(),
        updatedAt: DateTime.now().toUtc().toIso8601String(),
        fName: app.userModel.value.fName,
        lName: app.userModel.value.lName,
        profileImg: app.userModel.value.profileImg,
      );

      messages.insert(0, tempMessage);
      _scrollToBottom();

      final response = await chatRepo.sendMessage(data: messageData, file: file);

      messages.removeWhere((msg) => msg.id == tempMessageId);

      if (response.isSuccess) {
        messagesSentCount.value++;
        _checkVerificationBanner();
      } else {
        CustomToastMessage.showToast(response.message, ToastType.error);
      }
    } catch (e) {
      messages.removeWhere((msg) => msg.id == tempMessageId);
      // CustomToastMessage.showToast(StrConst.somethingWentWrong.tr, ToastType.error);
    } finally {
      isSendingMessage.value = false;
    }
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
      } else {
        CustomToastMessage.showToast(response.message, ToastType.error);
      }
    } catch (e) {
      // CustomToastMessage.showToast(StrConst.somethingWentWrong.tr, ToastType.error);
    }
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
      final lastMessage = messages.first;

      final response = await chatRepo.clearChatHistory(
        roomId: chat.roomId!,
        fromMessageId: lastMessage.id,
      );

      if (response.isSuccess) {
        messages.clear();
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
    } catch (e) {
      // CustomToastMessage.showToast(StrConst.somethingWentWrong.tr, ToastType.error);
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
        CustomToastMessage.showToast(
          StrConst.chatMessageEdited.tr,
          ToastType.success,
        );
      } else {
        CustomToastMessage.showToast(response.message, ToastType.error);
      }
    } catch (e) {
      // CustomToastMessage.showToast(StrConst.somethingWentWrong.tr, ToastType.error);
    }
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
              if (isMyMessage(message.senderId) &&
                  message.messageType == 1 &&
                  !isDeletedMessage)
                _OptionTile(
                  icon: Icons.edit_outlined,
                  iconColor: Get.isDarkMode
                      ? AppColors.primaryColor
                      : AppColors.primaryColor,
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
                  Icon(
                    Icons.edit,
                    color: Get.isDarkMode
                        ? AppColors.primaryColor
                        : AppColors.primaryColor,
                    size: 24,
                  ),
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
  bool isMyMessage(int userId) {
    return senderId == userId;
  }
}
