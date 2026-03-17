import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/app_assets.dart';
import 'package:flutter_kinori/core/constants/app_colors.dart';
import 'package:flutter_kinori/core/constants/string_constants.dart';
import 'package:flutter_kinori/core/constants/url_const.dart';
import 'package:flutter_kinori/core/routes/app_routes.dart';
import 'package:flutter_kinori/presentation/utils/button_component.dart';
import 'package:flutter_kinori/presentation/utils/common_chip.dart';
import 'package:flutter_kinori/presentation/utils/loader_view.dart';
import 'package:flutter_kinori/presentation/utils/main_scaffold.dart';
import 'package:flutter_kinori/presentation/utils/svg_icon_component.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';
import 'package:html_unescape/html_unescape.dart';
import '../../home/notification/notification_scr.dart';
import '../../utils/clear_chat_dialog.dart';
import '../../utils/date_time_helper.dart';
import '../../utils/enums.dart';
import 'chat_room_ctrl.dart';
import 'chat_bubble.dart';
import 'date_divider.dart';

class ChatRoomScr extends StatelessWidget {
  ChatRoomScr({super.key});

  final ChatRoomCtrl c = Get.find<ChatRoomCtrl>();
  final HtmlUnescape htmlUnescape = HtmlUnescape();

  bool _isDeletedMessage(String content) {
    return content == '__DELETED_MESSAGE__' ||
        content.toLowerCase().contains('this message was deleted') ||
        content.toLowerCase().contains('deleted');
  }

  void _showMoreOptions(BuildContext context) {
    final RenderBox overlay =
    Overlay.of(context).context.findRenderObject() as RenderBox;

    showMenu(
      context: context,
      position: RelativeRect.fromLTRB(
        overlay.size.width,
        kToolbarHeight + 60,
        8,
        0,
      ),
      color: AppColors.dialogBgColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      items: [
        PopupMenuItem(
          onTap: () {
            Future.delayed(Duration.zero, () {
              ClearChatDialog.show(onClear: c.clearChatHistory);
            });
          },
          child: Row(
            children: [
              Icon(
                Icons.delete_sweep_outlined,
                color: AppColors.primaryColor,
                size: 20,
              ),
              SizedBox(width: 12),
              Text(
                StrConst.chatClearChat.tr,
                style: context.textTheme.titleSmall,
              ),
            ],
          ),
        ),
        PopupMenuItem(
          onTap: () {
            Future.delayed(Duration.zero, () {
              c.showReportDialog();
            });
          },
          child: Row(
            children: [
              Icon(
                Icons.report_outlined,
                color: AppColors.primaryColor,
                size: 20,
              ),
              SizedBox(width: 12),
              Text(StrConst.chatReport.tr, style: context.textTheme.titleSmall),
            ],
          ),
        ),
        PopupMenuItem(
          onTap: () {
            Future.delayed(Duration.zero, () {
              c.showBlockConfirmDialog();
            });
          },
          child: Obx(
                () => Row(
              children: [
                Icon(
                  c.isBlockedStatus.value == 1
                      ? Icons.check_circle_outline
                      : Icons.block_outlined,
                  color: AppColors.primaryColor,
                  size: 20,
                ),
                SizedBox(width: 12),
                c.isBlockProcessing.value
                    ? SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.primaryColor,
                    ),
                  ),
                )
                    : Text(
                  c.isBlockedStatus.value == 1
                      ? StrConst.chatUnblock.tr
                      : StrConst.chatBlock.tr,
                  style: context.textTheme.titleSmall,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = c.chat.profileImage.startsWith('http')
        ? c.chat.profileImage
        : '${UrlConst.imageBaseUrl}${c.chat.profileImage}';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        await c.handleBackPress();
        Get.back(result: {
          'isRequestPending': c.isRequestPending.value,
          'requestStatus': c.requestStatus.value,
        });
      },
      child: MainScaffold(
        body: GestureDetector(
          onTap: () {
            c.messageFocusNode.unfocus();
            c.hideEmojiPicker();
          },
          child: SafeArea(
            child: Column(
              children: [
                Row(
                  children: [
                    CommonBackButton(
                      onPressed: () {
                        c.handleBackPress().then((_) => Get.back(result: {
                          'isRequestPending': c.isRequestPending.value,
                          'requestStatus': c.requestStatus.value,
                        }));
                      },
                    ),
                    SizedBox(width: 12),
                    GestureDetector(
                      onTap: () {
                        Get.toNamed(
                          AppRoutes.otherUserProfileScr,
                          arguments: c.chat.lastSenderId,
                        );
                      },
                      child: Stack(
                        children: [
                          CircleAvatar(
                            radius: 20.r,
                            backgroundColor: AppColors.greyColor.withValues(
                              alpha: 0.2,
                            ),
                            backgroundImage: c.chat.profileImage.isNotEmpty
                                ? NetworkImage(imageUrl)
                                : null,
                            onBackgroundImageError: c.chat.profileImage.isNotEmpty
                                ? (_, __) {}
                                : null,
                            child: c.chat.profileImage.isEmpty
                                ? Icon(
                              Icons.person,
                              size: 24,
                              color: AppColors.greyColor,
                            )
                                : null,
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
                                    color: Get.isDarkMode
                                        ? AppColors.secondaryColor
                                        : AppColors.whiteColor,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          Get.toNamed(
                            AppRoutes.otherUserProfileScr,
                            arguments: c.chat.lastSenderId,
                          );
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              c.chat.displayName,
                              style: context.textTheme.headlineMedium?.copyWith(
                                fontSize: 18.sp,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (c.chat.locationText.isNotEmpty)
                              Text(
                                c.chat.locationText,
                                style: context.textTheme.labelMedium?.copyWith(
                                  color: AppColors.subtitleColor,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                          ],
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => _showMoreOptions(context),
                      child: Container(
                        padding: EdgeInsets.all(8),
                        child: Image.asset(
                          AppAssets.moreIcon,
                          width: 20.w,
                          height: 20.h,
                        ),
                      ),
                    ),
                  ],
                ).paddingOnly(left: 20, right: 20, top: 20),
                SvgIconComponent(
                  icon: AppAssets.dividerFullIcon,
                  color: AppColors.dividerColor,
                ),
                SizedBox.shrink(),
                Expanded(
                  child: Obx(() {
                    if (c.isLoading.value && c.messages.isEmpty) {
                      return Center(child: LottieLoader(isPrimary: true));
                    }

                    if (c.messages.isEmpty) {
                      return Center(
                        child: Text(
                          StrConst.noMessagesYet.tr,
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
                                child: LottieLoader(isPrimary: true),
                              ),
                            );
                          }

                          final msg = c.messages[index];
                          final isMe = c.isMyMessage(msg.senderId);
                          final isDeletedMessage = _isDeletedMessage(msg.content);
                          final isSystemMessage = msg.messageType == 4;

                          final currentMessageDate = DateTime.parse(msg.createdAt);
                          final previousMessageDate = index < c.messages.length - 1
                              ? DateTime.parse(c.messages[index + 1].createdAt)
                              : null;

                          final shouldShowDivider = DateTimeHelper.shouldShowDateDivider(
                            previousMessageDate,
                            currentMessageDate,
                          );

                          return Column(
                            children: [
                              if (shouldShowDivider)
                                ChatDateDivider(
                                  dateText: DateTimeHelper.getDateSection(currentMessageDate),
                                ),
                              if (isSystemMessage)
                                SystemMessageBubble(text: htmlUnescape.convert(msg.content))
                              else if (isDeletedMessage)
                                DeletedMessageBubble(
                                  isMe: isMe,
                                  time: msg.formattedTime,
                                )
                              else
                                Builder(
                                  builder: (context) {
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

                                    final displayContent = htmlUnescape.convert(msg.content);

                                    return ChatBubble(
                                      message: displayContent,
                                      fileUrl: msg.fileUrl,
                                      messageType: msg.messageType,
                                      time: msg.formattedTime,
                                      isMe: isMe,
                                      status: messageStatus,
                                      isEdited: msg.isEdited,
                                      isReported: msg.isReportedMsg,
                                      onMediaTap: msg.fileUrl != null
                                          ? () => _showFullMedia(
                                        context,
                                        msg.fileUrl!,
                                        msg.messageType,
                                      )
                                          : null,
                                      onLongPress: () => c.showMessageOptions(msg),
                                    );
                                  },
                                ),
                            ],
                          );
                        },
                      ),
                    );
                  }),
                ),
                Obx(() {
                  if (c.isBlockedStatus.value == 1) {
                    return AnimatedSwitcher(
                      duration: Duration(milliseconds: 200),
                      child: BlockedUserBanner(
                        key: ValueKey('blocked'),
                        onUnblock: () => c.showBlockConfirmDialog(),
                        onClearChat: c.clearChatHistory,
                        isProcessing: c.isBlockProcessing.value,
                      ),
                    );
                  }

                  if (c.chat.isRequest == 1 &&
                      c.isRequestPending.value &&
                      c.requestStatus.value == 0) {
                    return RequestBanner(
                      onAccept: () => c.respondToRequest(1),
                      onReject: () => c.respondToRequest(2),
                      isProcessing: c.isProcessingRequest.value,
                    );
                  }

                  if (c.requestStatus.value == 2 && c.chat.isRequest != 1) {
                    return RejectedRequestBanner();
                  }

                  if (c.requestStatus.value == 2 && c.chat.isRequest == 1) {
                    return SizedBox.shrink();
                  }

                  return AnimatedSwitcher(
                    duration: Duration(milliseconds: 200),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Obx(() {
                          if (c.selectedFile.value != null) {
                            final isVideo =
                                c.selectedFile.value!.path.toLowerCase().endsWith('.mp4') ||
                                    c.selectedFile.value!.path.toLowerCase().endsWith('.mov') ||
                                    c.selectedFile.value!.path.toLowerCase().endsWith('.avi') ||
                                    c.selectedFile.value!.path.toLowerCase().endsWith('.mkv');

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
                                    child: isVideo
                                        ? Container(
                                      width: 60,
                                      height: 60,
                                      color: Colors.black,
                                      child: Icon(
                                        Icons.videocam,
                                        color: Colors.white,
                                        size: 30,
                                      ),
                                    )
                                        : Image.file(
                                      c.selectedFile.value!,
                                      width: 60,
                                      height: 60,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      isVideo
                                          ? StrConst.chatVideoSelected.tr
                                          : StrConst.chatImageSelected.tr,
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
                        Obx(() {
                          if (c.showVerificationBanner.value) {
                            return VerificationBanner(
                              onVerify: () => c.submitVerification(1),
                              onNotSure: () => c.submitVerification(2),
                              onReport: () => c.submitVerification(3),
                            );
                          }
                          return SizedBox.shrink();
                        }),
                        ChatSuggestionChips(
                          suggestions: [
                            StrConst.chatHi.tr,
                            StrConst.chatWhereAreYouFrom.tr,
                            StrConst.chatLetsConnect.tr,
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
                            SendButton(onTap: c.sendMessage),
                          ],
                        ),
                        8.h.verticalSpace,
                        Obx(() {
                          if (c.isEmojiPickerVisible.value) {
                            return c.buildEmojiPicker();
                          }
                          return SizedBox.shrink();
                        }),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showFullMedia(BuildContext context, String mediaUrl, int messageType) {
    final fullUrl = mediaUrl.startsWith('http')
        ? mediaUrl
        : '${UrlConst.imageBaseUrl}$mediaUrl';

    final isVideo = mediaUrl.toLowerCase().endsWith('.mp4') ||
        mediaUrl.toLowerCase().endsWith('.mov') ||
        mediaUrl.toLowerCase().endsWith('.avi') ||
        mediaUrl.toLowerCase().endsWith('.mkv');

    if (isVideo) {
      Get.dialog(
        Dialog(
          backgroundColor: Colors.black,
          child: FullScreenVideoPlayer(videoUrl: fullUrl),
        ),
      );
    } else {
      Get.dialog(
        Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: EdgeInsets.zero,
          child: Stack(
            children: [
              GestureDetector(
                onTap: () => Get.back(),
                child: Container(
                  color: Colors.black,
                  child: Center(
                    child: InteractiveViewer(
                      child: CachedNetworkImage(
                        imageUrl: fullUrl,
                        placeholder: (context, url) => LottieLoader(isPrimary: true),
                        errorWidget: (context, url, error) =>
                            Icon(Icons.error, color: Colors.white, size: 50),
                      ),
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: GestureDetector(
                      onTap: () => Get.back(),
                      child: Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.close, color: Colors.white, size: 24),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
  }
}

class BlockedUserBanner extends StatelessWidget {
  final VoidCallback onUnblock;
  final VoidCallback onClearChat;
  final bool isProcessing;

  const BlockedUserBanner({
    super.key,
    required this.onUnblock,
    required this.onClearChat,
    required this.isProcessing,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return Container(
      margin: EdgeInsets.only(top: height * 0.01, left: 20, right: 20, bottom: 20),
      padding: EdgeInsets.all(width * 0.04),
      decoration: BoxDecoration(
        color: Get.isDarkMode
            ? AppColors.secondaryColor.withValues(alpha: 0.5)
            : AppColors.greyColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Get.isDarkMode
              ? AppColors.warmColor.withValues(alpha: 0.2)
              : AppColors.greyColor.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.block,
            color: Get.isDarkMode
                ? AppColors.warmColor.withValues(alpha: 0.6)
                : AppColors.greyColor.withValues(alpha: 0.7),
            size: 32,
          ),
          SizedBox(height: height * 0.015),
          Text(
            StrConst.chatUserBlockedMessage.tr,
            style: TextStyle(
              fontSize: height * 0.018,
              fontWeight: FontWeight.w500,
              color: Get.isDarkMode
                  ? AppColors.warmColor.withValues(alpha: 0.8)
                  : AppColors.secondaryColor.withValues(alpha: 0.8),
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: height * 0.02),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: isProcessing ? null : onClearChat,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Get.isDarkMode
                        ? AppColors.warmColor
                        : AppColors.secondaryColor,
                    side: BorderSide(
                      color: Get.isDarkMode
                          ? AppColors.warmColor.withValues(alpha: 0.3)
                          : AppColors.greyColor.withValues(alpha: 0.3),
                    ),
                    padding: EdgeInsets.symmetric(vertical: height * 0.015),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    StrConst.chatClearChat.tr,
                    style: TextStyle(
                      fontSize: height * 0.016,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              SizedBox(width: width * 0.03),
              Expanded(
                child: ElevatedButton(
                  onPressed: isProcessing
                      ? null
                      : () {
                    Get.find<ChatRoomCtrl>().showBlockConfirmDialog();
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
                  child: isProcessing
                      ? SizedBox(
                    height: 16,
                    width: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.whiteColor,
                      ),
                    ),
                  )
                      : Text(
                    StrConst.chatUnblock.tr,
                    style: TextStyle(
                      fontSize: height * 0.016,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MoreOptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const _MoreOptionTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: AppColors.primaryColor, size: 20),
            ),
            SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: context.textTheme.titleSmall?.copyWith(
                  color: Get.isDarkMode ? AppColors.warmColor : AppColors.secondaryColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: AppColors.greyColor.withValues(alpha: 0.5),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class RequestBanner extends StatelessWidget {
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final bool isProcessing;

  const RequestBanner({
    super.key,
    required this.onAccept,
    required this.onReject,
    required this.isProcessing,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return Container(
      margin: EdgeInsets.only(bottom: height * 0.02, top: height * 0.01, left: 20, right: 20),
      padding: EdgeInsets.all(width * 0.04),
      decoration: BoxDecoration(
        color: Get.isDarkMode
            ? AppColors.secondaryColor.withValues(alpha: 0.5)
            : AppColors.whiteColor.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Get.isDarkMode
              ? AppColors.warmColor.withValues(alpha: 0.2)
              : AppColors.greyColor.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            StrConst.chatRequestTitle.tr,
            style: TextStyle(
              fontSize: height * 0.02,
              fontWeight: FontWeight.w600,
              color: Get.isDarkMode ? AppColors.warmColor : AppColors.secondaryColor,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: height * 0.01),
          Text(
            StrConst.chatRequestSubtitle.tr,
            style: TextStyle(
              fontSize: height * 0.016,
              color: Get.isDarkMode
                  ? AppColors.warmColor.withValues(alpha: 0.7)
                  : AppColors.subtitleColor,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: height * 0.02),
          Row(
            children: [
              Expanded(
                child: _RequestButton(
                  label: StrConst.chatReject.tr,
                  onTap: isProcessing ? null : onReject,
                  isPrimary: false,
                  isProcessing: isProcessing,
                ),
              ),
              SizedBox(width: width * 0.03),
              Expanded(
                child: _RequestButton(
                  label: StrConst.chatAccept.tr,
                  onTap: isProcessing ? null : onAccept,
                  isPrimary: true,
                  isProcessing: isProcessing,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RequestButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final bool isPrimary;
  final bool isProcessing;

  const _RequestButton({
    required this.label,
    required this.onTap,
    required this.isPrimary,
    required this.isProcessing,
  });

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;

    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: isPrimary
            ? AppColors.primaryColor
            : Get.isDarkMode
            ? AppColors.warmColor.withValues(alpha: 0.1)
            : AppColors.greyColor.withValues(alpha: 0.1),
        foregroundColor: isPrimary
            ? AppColors.whiteColor
            : Get.isDarkMode
            ? AppColors.warmColor
            : AppColors.secondaryColor,
        padding: EdgeInsets.symmetric(vertical: height * 0.015),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isPrimary
                ? Colors.transparent
                : Get.isDarkMode
                ? AppColors.warmColor.withValues(alpha: 0.3)
                : AppColors.greyColor.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        elevation: 0,
      ),
      child: isProcessing
          ? SizedBox(
        height: 16,
        width: 16,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(
            isPrimary ? AppColors.whiteColor : AppColors.primaryColor,
          ),
        ),
      )
          : Text(
        label,
        style: TextStyle(
          fontSize: height * 0.018,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class DeletedMessageBubble extends StatelessWidget {
  final bool isMe;
  final String time;

  const DeletedMessageBubble({
    super.key,
    required this.isMe,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h, horizontal: 8.w),
      child: Row(
        mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
            decoration: BoxDecoration(
              border: Border.all(
                color: Get.isDarkMode
                    ? AppColors.greyColor.withValues(alpha: 0.3)
                    : AppColors.greyColor.withValues(alpha: 0.2),
                width: 1,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.block,
                  size: 14,
                  color: Get.isDarkMode
                      ? AppColors.greyColor.withValues(alpha: 0.6)
                      : AppColors.greyColor,
                ),
                SizedBox(width: 6.w),
                Text(
                  StrConst.chatMessageDeleted.tr,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: Get.isDarkMode
                        ? AppColors.greyColor.withValues(alpha: 0.6)
                        : AppColors.greyColor,
                    fontStyle: FontStyle.italic,
                    fontSize: 12.sp,
                  ),
                ),
                SizedBox(width: 8.w),
                Text(
                  time,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: Get.isDarkMode
                        ? AppColors.greyColor.withValues(alpha: 0.5)
                        : AppColors.greyColor.withValues(alpha: 0.7),
                    fontSize: 10.sp,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class FullScreenVideoPlayer extends StatefulWidget {
  final String videoUrl;

  const FullScreenVideoPlayer({super.key, required this.videoUrl});

  @override
  State<FullScreenVideoPlayer> createState() => _FullScreenVideoPlayerState();
}

class _FullScreenVideoPlayerState extends State<FullScreenVideoPlayer> {
  late VideoPlayerController _controller;
  bool _isInitialized = false;
  bool _showControls = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    try {
      _controller = VideoPlayerController.networkUrl(
        Uri.parse(widget.videoUrl),
      );
      await _controller.initialize();
      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
        _controller.play();
        _controller.addListener(() {
          if (mounted) {
            setState(() {});
          }
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasError = true;
        });
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _togglePlayPause() {
    setState(() {
      if (_controller.value.isPlaying) {
        _controller.pause();
      } else {
        _controller.play();
      }
    });
  }

  void _toggleControls() {
    setState(() {
      _showControls = !_showControls;
    });
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = duration.inHours;
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));

    if (hours > 0) {
      return '$hours:$minutes:$seconds';
    }
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggleControls,
      child: Container(
        color: Colors.black,
        child: _hasError
            ? Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, color: Colors.white, size: 60),
              SizedBox(height: 16),
              Text(
                StrConst.chatFailedToLoadVideo.tr,
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ],
          ),
        )
            : Stack(
          children: [
            Center(
              child: _isInitialized
                  ? AspectRatio(
                aspectRatio: _controller.value.aspectRatio,
                child: VideoPlayer(_controller),
              )
                  : LottieLoader(isPrimary: true),
            ),
            if (_isInitialized && _showControls)
              Center(
                child: GestureDetector(
                  onTap: _togglePlayPause,
                  child: Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
                      color: Colors.white,
                      size: 50,
                    ),
                  ),
                ),
              ),
            if (_isInitialized && _showControls)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: [
                        Colors.black.withOpacity(0.8),
                        Colors.transparent,
                      ],
                    ),
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SliderTheme(
                        data: SliderThemeData(
                          trackHeight: 3,
                          thumbShape: RoundSliderThumbShape(enabledThumbRadius: 6),
                          overlayShape: RoundSliderOverlayShape(overlayRadius: 12),
                          activeTrackColor: AppColors.primaryColor,
                          inactiveTrackColor: Colors.white.withOpacity(0.3),
                          thumbColor: AppColors.primaryColor,
                          overlayColor: AppColors.primaryColor.withOpacity(0.3),
                        ),
                        child: Slider(
                          value: _controller.value.position.inSeconds.toDouble(),
                          min: 0,
                          max: _controller.value.duration.inSeconds.toDouble(),
                          onChanged: (value) {
                            _controller.seekTo(Duration(seconds: value.toInt()));
                          },
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _formatDuration(_controller.value.position),
                            style: TextStyle(color: Colors.white, fontSize: 12),
                          ),
                          Text(
                            _formatDuration(_controller.value.duration),
                            style: TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                child: Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: GestureDetector(
                      onTap: () => Get.back(),
                      child: Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.close, color: Colors.white, size: 24),
                      ),
                    ),
                  ),
                ),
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
        padding: EdgeInsets.symmetric(horizontal: 20),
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
      height: 45.h,
      margin: EdgeInsets.only(left: 20),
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
          prefixIconConstraints: const BoxConstraints(minWidth: 30, minHeight: 18),
          prefixIcon: InkWell(
            onTap: onAdd,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              width: 18.w,
              height: 18.h,
              decoration: BoxDecoration(
                color: Get.isDarkMode ? AppColors.warmColor : AppColors.primaryColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.add,
                size: 14.sp,
                color: Get.isDarkMode
                    ? AppColors.secondaryColor
                    : AppColors.whiteColor.withValues(alpha: 0.7),
              ),
            ),
          ),
          suffixIconConstraints: const BoxConstraints(minWidth: 30, minHeight: 30),
          suffixIcon: GestureDetector(
            onTap: onEmoji,
            child: Icon(
              Icons.emoji_emotions,
              color: Get.isDarkMode ? AppColors.warmColor : AppColors.primaryColor,
              size: 22.sp,
            ),
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          filled: false,
          contentPadding: EdgeInsets.symmetric(vertical: 7.h, horizontal: 4.w),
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
        width: 45.w,
        height: 45.h,
        margin: EdgeInsets.only(right: 20),
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.primaryColor.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: SvgIconComponent(
          icon: AppAssets.messageSendIcon,
          color: Get.isDarkMode ? AppColors.warmColor : AppColors.primaryColor,
          height: 20.h,
          width: 20.w,
        ),
      ),
    );
  }
}

class RejectedRequestBanner extends StatelessWidget {
  const RejectedRequestBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return Container(
      margin: EdgeInsets.only(top: height * 0.01, bottom: 20, left: 20, right: 20),
      padding: EdgeInsets.symmetric(
        horizontal: width * 0.05,
        vertical: height * 0.022,
      ),
      decoration: BoxDecoration(
        color: Get.isDarkMode
            ? AppColors.secondaryColor.withValues(alpha: 0.5)
            : AppColors.greyColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Get.isDarkMode
              ? AppColors.warmColor.withValues(alpha: 0.15)
              : AppColors.greyColor.withValues(alpha: 0.25),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.cancel_outlined,
            size: 18,
            color: Get.isDarkMode
                ? AppColors.warmColor.withValues(alpha: 0.5)
                : AppColors.greyColor.withValues(alpha: 0.6),
          ),
          SizedBox(width: width * 0.025),
          Text(
            StrConst.chatRequestRejected.tr,
            style: TextStyle(
              fontSize: height * 0.016,
              fontWeight: FontWeight.w500,
              color: Get.isDarkMode
                  ? AppColors.warmColor.withValues(alpha: 0.6)
                  : AppColors.greyColor.withValues(alpha: 0.7),
              fontStyle: FontStyle.italic,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class VerificationBanner extends StatelessWidget {
  final VoidCallback onVerify;
  final VoidCallback onNotSure;
  final VoidCallback onReport;

  const VerificationBanner({
    super.key,
    required this.onVerify,
    required this.onNotSure,
    required this.onReport,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;

    return Container(
      margin: EdgeInsets.only(bottom: height * 0.02, top: height * 0.01),
      padding: EdgeInsets.all(width * 0.04),
      decoration: BoxDecoration(
        color: Get.isDarkMode
            ? AppColors.secondaryColor.withValues(alpha: 0.5)
            : Color(0xFFFFF5F0),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            StrConst.chatVerifyOriginTitle.tr,
            style: TextStyle(
              fontSize: height * 0.02,
              fontWeight: FontWeight.w600,
              color: Get.isDarkMode ? AppColors.warmColor : Color(0xFF2D3436),
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: height * 0.02),
          Row(
            children: [
              Expanded(
                child: _VerificationChip(
                  label: StrConst.chatVerify.tr,
                  onTap: onVerify,
                  isPrimary: true,
                ),
              ),
              SizedBox(width: width * 0.025),
              Expanded(
                child: _VerificationChip(
                  label: StrConst.chatNotSure.tr,
                  onTap: onNotSure,
                  isPrimary: false,
                ),
              ),
              SizedBox(width: width * 0.025),
              Expanded(
                child: _VerificationChip(
                  label: StrConst.chatReport.tr,
                  onTap: onReport,
                  isPrimary: false,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _VerificationChip extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final bool isPrimary;

  const _VerificationChip({
    required this.label,
    required this.onTap,
    required this.isPrimary,
  });

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    final bgColor = Get.isDarkMode
        ? (isPrimary
        ? AppColors.primaryColor.withValues(alpha: 0.2)
        : Colors.transparent)
        : (isPrimary ? Color(0xFFFFD7C4) : Colors.transparent);

    final textColor = Get.isDarkMode
        ? AppColors.warmColor
        : (isPrimary ? AppColors.secondaryColor : Color(0xFF8B8B8B));

    final borderColor = Get.isDarkMode
        ? (isPrimary ? AppColors.primaryColor : AppColors.warmColor)
        : (isPrimary
        ? Colors.transparent
        : AppColors.secondaryColor.withValues(alpha: 0.5));

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: width * 0.03,
          vertical: height * 0.013,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: borderColor, width: isPrimary ? 1 : 0.5),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: height * 0.015,
              fontWeight: isPrimary ? FontWeight.w600 : FontWeight.w500,
              color: textColor,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    );
  }
}

class SystemMessageBubble extends StatelessWidget {
  final String text;

  const SystemMessageBubble({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
      child: Row(
        children: [
          Expanded(
            child: Divider(
              color: Get.isDarkMode
                  ? AppColors.greyColor.withValues(alpha: 0.3)
                  : AppColors.greyColor.withValues(alpha: 0.25),
              thickness: 0.5,
            ),
          ),
          SizedBox(width: 8.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: Get.isDarkMode
                  ? AppColors.greyColor.withValues(alpha: 0.15)
                  : AppColors.greyColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              text,
              style: TextStyle(
                fontSize: 11.sp,
                color: Get.isDarkMode
                    ? AppColors.warmColor.withValues(alpha: 0.55)
                    : AppColors.secondaryColor.withValues(alpha: 0.5),
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Divider(
              color: Get.isDarkMode
                  ? AppColors.greyColor.withValues(alpha: 0.3)
                  : AppColors.greyColor.withValues(alpha: 0.25),
              thickness: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}