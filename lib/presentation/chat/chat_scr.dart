import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/app_assets.dart';
import 'package:flutter_kinori/core/constants/app_colors.dart';
import 'package:flutter_kinori/core/constants/string_constants.dart';
import 'package:flutter_kinori/core/routes/app_routes.dart';
import 'package:flutter_kinori/presentation/chat/chat_ctrl.dart';
import 'package:flutter_kinori/presentation/utils/common_appbar.dart';
import 'package:flutter_kinori/presentation/utils/common_list_card.dart';
import 'package:flutter_kinori/presentation/utils/svg_icon_component.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../utils/main_scaffold.dart';

class ChatScr extends StatelessWidget {
  ChatScr({super.key});

  final ChatCtrl c = Get.find<ChatCtrl>();

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      appBar: CommonPageAppBar(title: StrConst.chatTitle.tr),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Search Bar
            TextField(
              onChanged: c.searchChat,
              decoration: InputDecoration(
                hintText: StrConst.chatSearchHint.tr,
                hintStyle: context.textTheme.labelSmall?.copyWith(
                  color: Get.isDarkMode
                      ? AppColors.warmColor
                      : AppColors.secondaryColor.withValues(alpha: 0.6),
                ),
                prefixIconConstraints: BoxConstraints(minWidth: 30, minHeight: 0),
                prefixIcon: SvgIconComponent(
                  icon: AppAssets.searchIcon,
                  color: Get.isDarkMode
                      ? AppColors.warmColor
                      : AppColors.secondaryColor.withValues(alpha: 0.6),
                ).paddingOnly(left: 10),
                filled: true,
                fillColor: Get.isDarkMode
                    ? AppColors.whiteColor.withValues(alpha: 0.08)
                    : AppColors.whiteColor.withValues(alpha: 0.85),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            15.h.verticalSpace,
            Text(StrConst.allChat.tr, style: context.textTheme.labelLarge),

            /// Chat List
            Expanded(
              child: Obx(() {
                if (c.filteredChatList.isEmpty) {
                  return Center(child: Text(StrConst.noChatFound.tr));
                }

                return ListView.builder(
                  padding: EdgeInsets.symmetric(vertical: 15),
                  itemCount: c.filteredChatList.length,
                  itemBuilder: (context, index) {
                    final chat = c.filteredChatList[index];

                    return CommonListCard(
                      verticalPadding: 5.h,
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        titleAlignment: ListTileTitleAlignment.top,
                        leading: Stack(
                          children: [
                            CircleAvatar(
                              radius: 25,
                              backgroundImage: NetworkImage(chat.image),
                            ),
                            if (chat.isOnline)
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  width: 14,
                                  height: 14,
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
                        ),
                        title: Text(
                          chat.name,
                          style: context.textTheme.headlineSmall
                              ?.copyWith(
                                fontSize: 16
                              )
                        ),
                        subtitle: Text(
                          chat.lastMessage,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.textTheme.titleSmall?.copyWith(
                            color: AppColors.subtitleColor,
                            fontSize: 12
                          ),
                        ),
                        trailing: Text(
                          chat.time,
                          style: context.textTheme.labelSmall?.copyWith(
                            color: AppColors.subtitleColor,
                            fontWeight: FontWeight.w400
                          ),
                        ).paddingOnly(top: 12),
                        onTap: () {
                          FocusManager.instance.primaryFocus?.unfocus();
                          Get.toNamed(AppRoutes.chatRoomScr, arguments: chat,);
                        },
                      ),
                    );
                  },
                );
              }),
            ),
          ],
        ).paddingSymmetric(horizontal: 20),
      ),
    );
  }
}
