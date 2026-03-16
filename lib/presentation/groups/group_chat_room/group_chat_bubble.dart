import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/app_assets.dart';
import 'package:flutter_kinori/core/constants/app_colors.dart';
import 'package:flutter_kinori/core/constants/string_constants.dart';
import 'package:flutter_kinori/core/constants/url_const.dart';
import 'package:flutter_kinori/presentation/utils/enums.dart';
import 'package:flutter_kinori/presentation/utils/svg_icon_component.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:video_player/video_player.dart';

import '../../../core/routes/app_routes.dart';

class GroupChatBubble extends StatelessWidget {
  final String message;
  final String? fileUrl;
  final int messageType;
  final String time;
  final bool isMe;
  final MessageStatus status;
  final bool isEdited;
  final String senderName;
  final int senderId;
  final String senderProfileImg;
  final VoidCallback? onMediaTap;
  final VoidCallback? onLongPress;
  final bool isReported;

  const GroupChatBubble({
    super.key,
    required this.message,
    this.fileUrl,
    required this.messageType,
    required this.time,
    required this.isMe,
    this.status = MessageStatus.sent,
    this.isEdited = false,
    required this.senderName,
    required this.senderId,
    required this.senderProfileImg,
    this.onMediaTap,
    this.onLongPress,
    this.isReported = false,
  });

  @override
  Widget build(BuildContext context) {
    final isVideo = fileUrl != null &&
        (fileUrl!.toLowerCase().endsWith('.mp4') ||
            fileUrl!.toLowerCase().endsWith('.mov') ||
            fileUrl!.toLowerCase().endsWith('.avi') ||
            fileUrl!.toLowerCase().endsWith('.mkv'));

    final isMessageJustFilename = message.toLowerCase().endsWith('.mp4') ||
        message.toLowerCase().endsWith('.mov') ||
        message.toLowerCase().endsWith('.avi') ||
        message.toLowerCase().endsWith('.mkv') ||
        message.toLowerCase().endsWith('.jpg') ||
        message.toLowerCase().endsWith('.jpeg') ||
        message.toLowerCase().endsWith('.png') ||
        message.toLowerCase().endsWith('.gif');

    final shouldShowMessage = message.isNotEmpty && !isMessageJustFilename;

    final isLocalFile = fileUrl != null &&
        !fileUrl!.startsWith('http') &&
        !fileUrl!.startsWith('/uploads');

    final isUploading = status == MessageStatus.pending && isLocalFile;

    return Column(
      crossAxisAlignment:
      isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        if (!isMe)
          Padding(
            padding: EdgeInsets.only(
              left: 40,
              top: 15,
            ),
            child: Text(
              senderName,
              style: context.textTheme.labelSmall?.copyWith(
                color: AppColors.subtitleColor,
                fontWeight: FontWeight.w500,
              ),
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
                child: GestureDetector(
                  onTap: (){
                    Get.toNamed(AppRoutes.otherUserProfileScr, arguments: senderId);
                  },
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: AppColors.greyColor.withValues(alpha: 0.2),
                    backgroundImage: senderProfileImg.isNotEmpty
                        ? CachedNetworkImageProvider(
                      senderProfileImg.startsWith('http')
                          ? senderProfileImg
                          : '${UrlConst.imageBaseUrl}$senderProfileImg',
                    )
                        : null,
                    child: senderProfileImg.isEmpty
                        ? Icon(
                      Icons.person,
                      size: 20,
                      color: AppColors.greyColor,
                    )
                        : null,
                  ),
                ),
              ),
            Flexible(
              child: GestureDetector(
                onLongPress: isUploading ? null : onLongPress,
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 300),
                  padding: const EdgeInsets.all(10),
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  decoration: BoxDecoration(
                    color: isMe
                        ? AppColors.primaryColor
                        : Get.isDarkMode
                        ? AppColors.whiteColor.withValues(alpha: 0.13)
                        : AppColors.whiteColor.withValues(alpha: 0.8),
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
                      if (isVideo && fileUrl != null) ...[
                        if (isLocalFile)
                          _LocalVideoPreview()
                        else
                          VideoThumbnail(
                            videoUrl: fileUrl!.startsWith('http')
                                ? fileUrl!
                                : '${UrlConst.imageBaseUrl}$fileUrl',
                            onTap: onMediaTap,
                            isTemporary: false,
                          ),
                        if (shouldShowMessage) SizedBox(height: 8),
                      ] else if (!isVideo && fileUrl != null) ...[
                        GestureDetector(
                          onTap: isLocalFile ? null : onMediaTap,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: isLocalFile
                                ? Image.file(
                              File(fileUrl!),
                              width: 250,
                              fit: BoxFit.cover,
                            )
                                : CachedNetworkImage(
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
                              errorWidget: (context, url, error) =>
                                  Container(
                                    width: 250,
                                    height: 200,
                                    color: Colors.grey[300],
                                    child: Icon(Icons.error),
                                  ),
                            ),
                          ),
                        ),
                        if (shouldShowMessage) SizedBox(height: 8),
                      ],
                      if (shouldShowMessage)
                        Text(
                          message,
                          style: context.textTheme.labelLarge?.copyWith(
                            color: isMe
                                ? AppColors.whiteColor
                                : Get.isDarkMode
                                ? AppColors.warmColor
                                : AppColors.secondaryColor,
                          ),
                        ),
                      if (isEdited)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            StrConst.chatEdited.tr,
                            style: context.textTheme.labelSmall?.copyWith(
                              fontSize: 8,
                              color: isMe
                                  ? AppColors.whiteColor
                                  .withValues(alpha: 0.7)
                                  : AppColors.subtitleColor,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                    ],
                  ),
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
                if (isUploading)
                  SizedBox(
                    width: 10,
                    height: 10,
                    child: CircularProgressIndicator(
                      strokeWidth: 1.5,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.subtitleColor,
                      ),
                    ),
                  )
                else
                  _buildStatusIcon(),
              ],
              if (isReported && !isMe) ...[
                const SizedBox(width: 4),
                Icon(
                  Icons.flag,
                  size: 10,
                  color: Colors.red.withValues(alpha: 0.8),
                ),

                Text(
                  StrConst.reported.tr,
                  style: context.textTheme.labelSmall?.copyWith(
                    fontSize: 8,
                    color: Colors.red.withValues(alpha: 0.8),
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(width: 6),
              ],
            ],
          ),
        ),
      ],
    ).paddingSymmetric(horizontal: 20);
  }

  Widget _buildStatusIcon() {
    switch (status) {
      case MessageStatus.pending:
        return Icon(
          Icons.schedule,
          size: 10,
          color: AppColors.subtitleColor,
        );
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

class _LocalVideoPreview extends StatelessWidget {
  const _LocalVideoPreview();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 250,
        height: 200,
        color: Colors.black,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.7),
              ),
            ),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.videocam,
                  color: Colors.white.withOpacity(0.7),
                  size: 50,
                ),
                SizedBox(height: 8),
                CircularProgressIndicator(
                  color: AppColors.primaryColor,
                  strokeWidth: 2,
                ),
                SizedBox(height: 8),
                Text(
                  StrConst.chatUploading.tr,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class VideoThumbnail extends StatefulWidget {
  final String videoUrl;
  final VoidCallback? onTap;
  final bool isTemporary;

  const VideoThumbnail({
    super.key,
    required this.videoUrl,
    this.onTap,
    this.isTemporary = false,
  });

  @override
  State<VideoThumbnail> createState() => _VideoThumbnailState();
}

class _VideoThumbnailState extends State<VideoThumbnail> {
  VideoPlayerController? _controller;
  bool _isInitialized = false;
  bool _hasError = false;
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    if (!widget.isTemporary) {
      _initializeVideo();
    }
  }

  @override
  void didUpdateWidget(VideoThumbnail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoUrl != widget.videoUrl) {
      _disposeController();
      if (!widget.isTemporary) {
        _initializeVideo();
      }
    }
  }

  Future<void> _initializeVideo() async {
    if (_isDisposed || widget.isTemporary) return;

    try {
      _controller =
          VideoPlayerController.networkUrl(Uri.parse(widget.videoUrl));
      await _controller!.initialize();

      if (!_isDisposed && mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    } catch (e) {
      if (!_isDisposed && mounted) {
        setState(() {
          _hasError = true;
        });
      }
    }
  }

  void _disposeController() {
    _controller?.dispose();
    _controller = null;
    _isInitialized = false;
    _hasError = false;
  }

  @override
  void dispose() {
    _isDisposed = true;
    _disposeController();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isTemporary) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 250,
          height: 200,
          color: Colors.black,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.7),
                ),
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.videocam,
                    color: Colors.white.withOpacity(0.7),
                    size: 50,
                  ),
                  SizedBox(height: 8),
                  CircularProgressIndicator(
                    color: AppColors.primaryColor,
                    strokeWidth: 2,
                  ),
                  SizedBox(height: 8),
                  Text(
                    StrConst.chatUploading.tr,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: widget.onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: 250,
          height: 200,
          color: Colors.black,
          child: _hasError
              ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error_outline, color: Colors.white, size: 40),
                SizedBox(height: 8),
                Text(
                  StrConst.chatVideoUnavailable.tr,
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ],
            ),
          )
              : Stack(
            alignment: Alignment.center,
            children: [
              if (_isInitialized && _controller != null)
                SizedBox(
                  width: 250,
                  height: 200,
                  child: FittedBox(
                    fit: BoxFit.cover,
                    child: SizedBox(
                      width: _controller!.value.size.width,
                      height: _controller!.value.size.height,
                      child: VideoPlayer(_controller!),
                    ),
                  ),
                )
              else
                Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primaryColor,
                    strokeWidth: 2,
                  ),
                ),
              if (_isInitialized && _controller != null)
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.3),
                      ],
                    ),
                  ),
                ),
              if (_isInitialized && _controller != null)
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.play_arrow,
                    color: Colors.white,
                    size: 36,
                  ),
                ),
              if (_isInitialized && _controller != null)
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: Container(
                    padding:
                    EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      _formatDuration(_controller!.value.duration),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }
}