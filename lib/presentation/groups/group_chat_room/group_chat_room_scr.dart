import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/app_assets.dart';
import 'package:flutter_kinori/core/constants/app_colors.dart';
import 'package:flutter_kinori/core/constants/string_constants.dart';
import 'package:flutter_kinori/core/constants/url_const.dart';
import 'package:flutter_kinori/presentation/utils/button_component.dart';
import 'package:flutter_kinori/presentation/utils/common_chip.dart';
import 'package:flutter_kinori/presentation/utils/main_scaffold.dart';
import 'package:flutter_kinori/presentation/utils/svg_icon_component.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../utils/enums.dart';
import 'group_chat_room_ctrl.dart';
import 'group_chat_bubble.dart';

class GroupChatRoomScr extends StatelessWidget {
  GroupChatRoomScr({super.key});

  final GroupChatRoomCtrl c = Get.find<GroupChatRoomCtrl>();

  @override
  Widget build(BuildContext context) {
    final imageUrl = c.chat.profileImage.startsWith('http')
        ? c.chat.profileImage
        : '${UrlConst.imageBaseUrl}${c.chat.profileImage}';

    return MainScaffold(
      body: SafeArea(
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CommonBackButton(),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        c.chat.displayName,
                        style: context.textTheme.headlineMedium?.copyWith(
                          fontSize: 18,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        "53 ${StrConst.groupMembers.tr}",
                        style: context.textTheme.labelMedium?.copyWith(
                          color: AppColors.subtitleColor,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ).paddingSymmetric(horizontal: 8),
                ),
                /*Stack(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: AppColors.greyColor.withValues(alpha: 0.2),
                      child: c.chat.profileImage.isEmpty
                          ? Icon(Icons.person, size: 24, color: AppColors.greyColor)
                          : null,
                      backgroundImage: c.chat.profileImage.isNotEmpty
                          ? NetworkImage(imageUrl)
                          : null,
                      onBackgroundImageError: (_, __) {},
                    ),
                    if (c.chat.isOnline)
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: AppColors.greenColor,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                  ],
                )*/
                SizedBox(width: 20)
              ],
            ),
            SvgIconComponent(
              icon: AppAssets.dividerFullIcon,
              color: AppColors.dividerColor,
            ),

            Expanded(
              child: Obx(() {
                if (c.isLoading.value && c.messages.isEmpty) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryColor,
                    ),
                  );
                }

                if (c.messages.isEmpty) {
                  return Center(
                    child: Text(
                      'No messages yet',
                      style: context.textTheme.bodyMedium,
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: c.refreshMessages,
                  color: AppColors.primaryColor,
                  child: ListView.builder(
                    controller: c.scrollController,
                    reverse: true,
                    padding: EdgeInsets.symmetric(vertical: 10),
                    itemCount: c.messages.length + (c.isLoading.value ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (c.isLoading.value && index == c.messages.length) {
                        return Center(
                          child: Padding(
                            padding: EdgeInsets.all(16),
                            child: CircularProgressIndicator(
                              color: AppColors.primaryColor,
                            ),
                          ),
                        );
                      }

                      final msg = c.messages[index];
                      final isMe = c.isMyMessage(msg.senderId);

                      MessageStatus messageStatus;
                      if (msg.status == 1) {
                        messageStatus = MessageStatus.sent;
                      } else if (msg.status == 2) {
                        messageStatus = MessageStatus.delivered;
                      } else if (msg.status == 3) {
                        messageStatus = MessageStatus.read;
                      } else {
                        messageStatus = MessageStatus.sent;
                      }

                      return GroupChatBubble(
                        message: msg.content,
                        fileUrl: msg.fileUrl,
                        messageType: msg.messageType,
                        time: msg.formattedTime,
                        isMe: isMe,
                        status: messageStatus,
                        onImageTap: msg.fileUrl != null
                            ? () => _showFullImage(context, msg.fileUrl!)
                            : null,
                      );
                    },
                  ),
                );
              }),
            ),

            Column(
              children: [
                Obx(() {
                  if (c.selectedFile.value != null) {
                    return Container(
                      margin: EdgeInsets.only(bottom: 8),
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primaryColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: Image.file(
                              c.selectedFile.value!,
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                            ),
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Image selected',
                              style: context.textTheme.bodyMedium,
                            ),
                          ),
                          IconButton(
                            onPressed: c.clearSelectedFile,
                            icon: Icon(Icons.close, color: AppColors.primaryColor),
                          ),
                        ],
                      ),
                    );
                  }
                  return SizedBox.shrink();
                }),

                ChatSuggestionChips(
                  suggestions: [
                    StrConst.chatHi.tr,
                    StrConst.chatWhereAreYouFrom.tr,
                    StrConst.chatLetsConnect.tr
                  ],
                  onTap: c.onSuggestionTap,
                ),
                10.h.verticalSpace,
                Row(
                  children: [
                    Expanded(
                      child: ChatInputBar(
                        controller: c.messageController,
                        focusNode: c.messageFocusNode,
                        onAdd: c.onAttachmentTap,
                        onEmoji: c.onEmojiTap,
                      ),
                    ),
                    8.w.horizontalSpace,
                    SendButton(
                      onTap: c.sendMessage,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ).paddingSymmetric(horizontal: 20.w, vertical: 20.h),
      ),
    );
  }

  void _showFullImage(BuildContext context, String imageUrl) {
    final fullUrl = imageUrl.startsWith('http')
        ? imageUrl
        : '${UrlConst.imageBaseUrl}$imageUrl';

    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                child: CachedNetworkImage(
                  imageUrl: fullUrl,
                  placeholder: (context, url) => CircularProgressIndicator(
                    color: AppColors.primaryColor,
                  ),
                  errorWidget: (context, url, error) => Icon(Icons.error),
                ),
              ),
            ),
            Positioned(
              top: 40,
              right: 20,
              child: IconButton(
                icon: Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: () => Get.back(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ChatSuggestionChips extends StatelessWidget {
  final List<String> suggestions;
  final Function(String) onTap;

  const ChatSuggestionChips({
    super.key,
    required this.suggestions,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 26.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: suggestions.length,
        separatorBuilder: (_, __) => 8.w.horizontalSpace,
        itemBuilder: (context, index) {
          return InkWell(
            onTap: () => onTap(suggestions[index]),
            borderRadius: BorderRadius.circular(20),
            child: ProfileChip(
              title: suggestions[index],
              isSelected: false,
              onTap: () => onTap(suggestions[index]),
            ),
          );
        },
      ),
    );
  }
}

class ChatInputBar extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onAdd;
  final VoidCallback onEmoji;

  const ChatInputBar({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onAdd,
    required this.onEmoji,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
     padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: AppColors.primaryColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        decoration: InputDecoration(
          isDense: true,
          hintText: StrConst.chatTypeMessage.tr,
          hintStyle: context.textTheme.labelMedium?.copyWith(
            color: AppColors.subtitleColor,
          ),
          prefixIconConstraints: const BoxConstraints(
            minWidth: 30,
            minHeight: 18,
          ),
          prefixIcon: InkWell(
            onTap: onAdd,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: 18,
              height: 18,
              decoration:  BoxDecoration(
                color: Get.isDarkMode? AppColors.warmColor: AppColors.primaryColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.add,
                size: 14,
                color:Get.isDarkMode? AppColors.secondaryColor: AppColors.whiteColor.withValues(alpha: 0.7),
              ),
            ),
          ),
          suffixIconConstraints: const BoxConstraints(
            minWidth: 30,
            minHeight: 30,
          ),
          suffixIcon: GestureDetector(
            onTap: onEmoji,
            child: Icon(
              Icons.emoji_emotions,
              color: Get.isDarkMode? AppColors.warmColor:AppColors.primaryColor,
              size: 22,
            ),
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          filled: false,
          contentPadding: EdgeInsets.symmetric(
            vertical: 10.h,
            horizontal: 4.w,
          ),
        ),
        style: context.textTheme.labelLarge,
      ),
    );
  }
}

class SendButton extends StatelessWidget {
  final VoidCallback onTap;

  const SendButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 45,
        height: 45,
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.primaryColor.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: SvgIconComponent(
          icon: AppAssets.messageSendIcon,
          color:Get.isDarkMode? AppColors.warmColor: AppColors.primaryColor,
          height: 20,
          width: 20,
        ),
      ),
    );
  }
}