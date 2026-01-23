import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/app_colors.dart';
import 'package:flutter_kinori/presentation/utils/button_component.dart';
import 'package:flutter_kinori/presentation/utils/main_scaffold.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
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
                      style: context.textTheme.titleMedium,
                    ),
                    Text(
                      "From Lagos • Now in Orlando",
                      style: context.textTheme.labelSmall?.copyWith(
                        color: AppColors.subtitleColor,
                      ),
                    ),
                  ],
                ),
                CircleAvatar(
                  radius: 18,
                  backgroundImage: NetworkImage(c.chat.image),
                ),

              ],
            ),
            20.h.verticalSpace,
            /// Date Separator
            Container(
              margin: const EdgeInsets.symmetric(vertical: 10),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.whiteColor,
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
                    );
                  },
                ),
              ),
            ),

            /// Input Field
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.whiteColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: "Type Message",
                        filled: true,
                        fillColor: AppColors.listCardColor,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  CircleAvatar(
                    backgroundColor: AppColors.primaryColor,
                    child: const Icon(Icons.send, color: Colors.white),
                  ),
                ],
              ),
            ),
          ],
        ).paddingSymmetric(horizontal: 20.w, vertical: 20.h),
      ),
    );
  }
}
