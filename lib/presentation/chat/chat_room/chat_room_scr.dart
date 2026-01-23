import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/app_assets.dart';
import 'package:flutter_kinori/core/constants/app_colors.dart';
import 'package:flutter_kinori/core/constants/string_constants.dart';
import 'package:flutter_kinori/presentation/utils/button_component.dart';
import 'package:flutter_kinori/presentation/utils/common_chip.dart';
import 'package:flutter_kinori/presentation/utils/main_scaffold.dart';
import 'package:flutter_kinori/presentation/utils/svg_icon_component.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../utils/enums.dart';
import 'chat_room_ctrl.dart';
import 'chat_bubble.dart';

class ChatRoomScr extends StatelessWidget {
  ChatRoomScr({super.key});

  final ChatRoomCtrl c = Get.find<ChatRoomCtrl>();

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      body: SafeArea(
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CommonBackButton(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      c.chat.name,
                      style: context.textTheme.headlineMedium?.copyWith(
                        fontSize: 18,
                      ),
                    ),
                    Text(
                      "${StrConst.homeFromLocation.tr} Lagos → ${StrConst.homeNowInLocation.tr} Orlando",
                      style: context.textTheme.labelMedium?.copyWith(
                        color: AppColors.subtitleColor,
                      ),
                    ),
                  ],
                ),
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundImage: NetworkImage(c.chat.image),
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
                )
              ],
            ),
            SvgIconComponent(icon: AppAssets.dividerFullIcon, color: AppColors.dividerColor,),

            /// Date Separator
            Container(
              margin: const EdgeInsets.symmetric(vertical: 10),
              padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.whiteColor.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text("Today"),
            ),

            /// Messages
            Expanded(
              child: Obx(
                () => ListView.builder(
                  itemCount: c.messages.length,
                  itemBuilder: (context, index) {
                    final msg = c.messages[index];
                    return ChatBubble(
                      message: msg.message,
                      time: msg.time,
                      isMe: msg.isMe,
                      status: MessageStatus.read, // sent / delivered / read
                    );
                  },
                ),
              ),
            ),

            /// Bottom Input Area
            Column(
              children: [
                /// Suggestions
                ChatSuggestionChips(
                  suggestions: const [
                    "Hi!",
                    "Where are you from exactly?",
                    "Let’s connect!",
                  ],
                  onTap: (text) {
                    c.messageController.text = text;
                  },
                ),

                10.h.verticalSpace,

                /// Input + Send
                Row(
                  children: [
                    Expanded(
                      child: ChatInputBar(
                        controller: c.messageController,
                        onAdd: () {
                          // Attachments / actions
                        },
                        onSend: () {},
                      ),
                    ),
                    8.w.horizontalSpace,
                    SendButton(
                      onTap: () {
                        c.sendMessage();
                      },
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
           title: suggestions[index], isSelected: false, onTap: () {  },
            ),
          );
        },
      ),
    );
  }
}

class ChatInputBar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final VoidCallback onAdd;

  const ChatInputBar({
    super.key,
    required this.controller,
    required this.onSend,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
      decoration: BoxDecoration(
        color: AppColors.primaryColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          isDense: true,
          hintText: StrConst.chatTypeMessage.tr,
          hintStyle: context.textTheme.labelMedium?.copyWith(
            color: AppColors.subtitleColor,
          ),

          /// ➕ Prefix Icon (fixed height)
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
              decoration: const BoxDecoration(
                color: AppColors.primaryColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.add,
                size: 14,
                color: AppColors.whiteColor.withValues(alpha: 0.7),
              ),
            ),
          ),

          /// 🙂 Suffix Icon
          suffixIconConstraints: const BoxConstraints(
            minWidth: 30,
            minHeight: 30,
          ),
          suffixIcon: GestureDetector(
            onTap: () {},
            child: Icon(
              Icons.emoji_emotions,
              color: AppColors.primaryColor,
              size: 22,
            ),
          ),

          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          filled: false,
          contentPadding: EdgeInsets.symmetric(
            vertical: 10.h, // 👈 reduced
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
        width: 48,
        height: 48,
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.primaryColor.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        child: SvgIconComponent(
          icon: AppAssets.messageSendIcon,
          color: AppColors.primaryColor,
          height: 20,
          width: 20,
        ),
      ),
    );
  }
}


