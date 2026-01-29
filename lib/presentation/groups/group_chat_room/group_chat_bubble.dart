/*
import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/app_assets.dart';
import 'package:flutter_kinori/presentation/utils/svg_icon_component.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';

import '../../../core/constants/app_colors.dart';
import '../../utils/enums.dart';

class ChatBubble extends StatelessWidget {
  final String message;
  final String time;
  final bool isMe;
  final MessageStatus status;

  const ChatBubble({
    super.key,
    required this.message,
    required this.time,
    required this.isMe,
    this.status = MessageStatus.sent,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
      isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        /// Bubble
        Align(
          alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 300),
            padding: const EdgeInsets.all(10),
            margin: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              color: isMe
                  ? AppColors.primaryColor
                  : AppColors.whiteColor.withValues(alpha: 0.8),
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(15),
                topRight: const Radius.circular(15),
                bottomLeft: Radius.circular(isMe ? 15 : 0),
                bottomRight: Radius.circular(isMe ? 0 : 15),
              ),
            ),
            child: Text(
              message,
              style: context.textTheme.labelLarge?.copyWith(
                color:
                isMe ? AppColors.whiteColor : AppColors.secondaryColor,
              ),
            ),
          ),
        ),

        /// Time + Status
        Padding(
          padding: EdgeInsets.only(
            left: isMe ? 0 : 6,
            right: isMe ? 6 : 0,
            bottom: 6,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                time,
                style: context.textTheme.labelSmall?.copyWith(
                  fontSize: 8.sp,
                  color: AppColors.subtitleColor,
                ),
              ),
              if (isMe) ...[
                const SizedBox(width: 4),
                _buildStatusIcon(),
              ],
            ],
          ),
        ),
      ],
    );
  }

  /// ✔️ Status Icon
  Widget _buildStatusIcon() {
    switch (status) {
      case MessageStatus.sent:
        return SvgIconComponent(
          icon: AppAssets.messageDeliveredIcon,
          height: 10,
          width: 10,
        );
      case MessageStatus.delivered:
        return SvgIconComponent(
          icon: AppAssets.messageDeliveredIcon,
          height: 10,
          width: 10,
        );
      case MessageStatus.read:
        return SvgIconComponent(
          icon: AppAssets.messageReadIcon,
          height: 10,
          width: 10,
        );
    }
  }
}

*/
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/app_assets.dart';
import 'package:flutter_kinori/core/constants/url_const.dart';
import 'package:flutter_kinori/presentation/utils/svg_icon_component.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';

import '../../../core/constants/app_colors.dart';
import '../../utils/enums.dart';

class GroupChatBubble extends StatelessWidget {
  final String message;
  final String? fileUrl;
  final int messageType;
  final String time;
  final bool isMe;
  final MessageStatus status;
  final VoidCallback? onImageTap;

  const GroupChatBubble({
    super.key,
    required this.message,
    this.fileUrl,
    required this.messageType,
    required this.time,
    required this.isMe,
    this.status = MessageStatus.sent,
    this.onImageTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment:
      isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        if (!isMe)
        Padding(
          padding: EdgeInsets.only(
            left: isMe ? 0 : 40,
            right: isMe ? 6 : 0,
            top: 15,
          ),
          child: Text(
            'Alina Rose',
            style: context.textTheme.labelSmall
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment:
          isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            if (!isMe)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: CircleAvatar(
                  radius: 16,
                  backgroundImage: CachedNetworkImageProvider(
                    'https://i.pravatar.cc/150?img=5', // Placeholder image URL
                  ),
                ),
              ),
            Flexible(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 300),
                padding: const EdgeInsets.all(10),
                margin: const EdgeInsets.symmetric(vertical: 4),
                decoration: BoxDecoration(
                  color: isMe
                      ? AppColors.primaryColor
                      : Get.isDarkMode?AppColors.whiteColor.withValues(alpha: 0.13) :AppColors.whiteColor.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(15),
                    topRight: const Radius.circular(15),
                    bottomLeft: Radius.circular(isMe ? 15 : 0),
                    bottomRight: Radius.circular(isMe ? 0 : 15),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (messageType == 2 && fileUrl != null) ...[
                      GestureDetector(
                        onTap: onImageTap,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: CachedNetworkImage(
                            imageUrl: fileUrl!.startsWith('http')
                                ? fileUrl!
                                : '${UrlConst.imageBaseUrl}$fileUrl',
                            width: 250,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              width: 250,
                              height: 200,
                              color: Colors.grey[300],
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.primaryColor,
                                ),
                              ),
                            ),
                            errorWidget: (context, url, error) => Container(
                              width: 250,
                              height: 200,
                              color: Colors.grey[300],
                              child: Icon(Icons.error),
                            ),
                          ),
                        ),
                      ),
                      if (message.isNotEmpty) SizedBox(height: 8),
                    ],
                    if (message.isNotEmpty)
                      Text(
                        message,
                        style: context.textTheme.labelLarge?.copyWith(
                          color: isMe
                              ? AppColors.whiteColor
                              : Get.isDarkMode? AppColors.warmColor:AppColors.secondaryColor,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),

        Padding(
          padding: EdgeInsets.only(
            left: isMe ? 0 : 40,
            right: isMe ? 6 : 0,
            bottom: 6,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                time,
                style: context.textTheme.labelSmall?.copyWith(
                  fontSize: 8.sp,
                  color: AppColors.subtitleColor,
                ),
              ),
              if (isMe) ...[
                const SizedBox(width: 4),
                _buildStatusIcon(),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusIcon() {
    switch (status) {
      case MessageStatus.sent:
        return SvgIconComponent(
          icon: AppAssets.messageDeliveredIcon,
          height: 10,
          width: 10,
        );
      case MessageStatus.delivered:
        return SvgIconComponent(
          icon: AppAssets.messageDeliveredIcon,
          height: 10,
          width: 10,
        );
      case MessageStatus.read:
        return SvgIconComponent(
          icon: AppAssets.messageReadIcon,
          height: 10,
          width: 10,
        );
    }
  }
}