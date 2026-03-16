import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/app_assets.dart';
import 'package:flutter_kinori/core/constants/app_colors.dart';
import 'package:flutter_kinori/core/constants/string_constants.dart';
import 'package:flutter_kinori/core/constants/url_const.dart';
import 'package:flutter_kinori/core/routes/app_routes.dart';
import 'package:flutter_kinori/core/utils/logger.dart';
import 'package:flutter_kinori/presentation/chat/chat_ctrl.dart';
import 'package:flutter_kinori/presentation/utils/common_appbar.dart';
import 'package:flutter_kinori/presentation/utils/common_list_card.dart';
import 'package:flutter_kinori/presentation/utils/loader_view.dart';
import 'package:flutter_kinori/presentation/utils/svg_icon_component.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:html_unescape/html_unescape.dart';
import '../utils/button_component.dart';
import '../utils/main_scaffold.dart';

class ChatScr extends StatelessWidget {
  ChatScr({super.key});

  // final ChatCtrl c = Get.find<ChatCtrl>();
  final ChatCtrl c = Get.find<ChatCtrl>();
  final _htmlUnescape = HtmlUnescape();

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
            TextField(
              controller: c.searchController,
              onChanged: (value) {
                if (value.startsWith(' ')) {
                  c.searchController.text = value.trimLeft();
                  c.searchController.selection = TextSelection.fromPosition(
                    TextPosition(offset: c.searchController.text.length),
                  );
                  return;
                }
                c.searchChat(value);
              },
              decoration: InputDecoration(
                hintText: StrConst.chatSearchHint.tr,
                hintStyle: context.textTheme.labelSmall?.copyWith(
                  color: Get.isDarkMode
                      ? AppColors.warmColor
                      : AppColors.secondaryColor.withValues(alpha: 0.6),
                ),
                prefixIconConstraints: BoxConstraints(
                  minWidth: 30,
                  minHeight: 0,
                ),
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
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(width: 1, color: AppColors.primaryColor)
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            15.h.verticalSpace,
            Text(StrConst.allChat.tr, style: context.textTheme.labelLarge),
            Expanded(
              child: Obx(() {
                if (c.isLoading.value) {
                  return Center(child: LottieLoader(isPrimary: true));
                }

                if (c.filteredChatList.isEmpty) {
                  return Center(
                    child: Text(
                      StrConst.noChatFound.tr,
                      style: context.textTheme.bodyMedium!.copyWith(
                        color: AppColors.subtitleColor,
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: c.refreshChatLists,
                  color: AppColors.primaryColor,
                  child: ListView.builder(
                    padding: EdgeInsets.symmetric(vertical: 15),
                    itemCount: c.filteredChatList.length,
                    itemBuilder: (context, index) {
                      final chat = c.filteredChatList[index];
                      final imageUrl = chat.profileImage.startsWith('http')
                          ? chat.profileImage
                          : '${UrlConst.imageBaseUrl}${chat.profileImage}';

                      return Dismissible(
                        key: Key('chat_${chat.roomId}'),
                        direction: DismissDirection.endToStart,
                        confirmDismiss: (direction) async {
                          return await DeleteChatDialog.confirm();
                        },
                        onDismissed: (direction) {
                          final deleteId = chat.roomId ?? chat.requestId!;

                          logger.w(
                            "Deleting chat with ID: ${chat.requestId}, Room ID: ${chat.roomId}",
                          );
                          c.deleteDirectChat(
                            roomId: chat.roomId,
                            requestId: chat.roomId == null
                                ? chat.requestId
                                : null,
                          );
                        },
                        background: Container(
                          margin: EdgeInsets.only(bottom: 15),
                          alignment: Alignment.centerRight,
                          padding: EdgeInsets.only(right: 20),
                          decoration: BoxDecoration(
                            color: AppColors.primaryColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.delete,
                            color: AppColors.whiteColor,
                            size: 28,
                          ),
                        ),
                        child: CommonListCard(
                          verticalPadding: 5.h,
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            titleAlignment: ListTileTitleAlignment.top,
                            leading: Stack(
                              children: [
                                CircleAvatar(
                                  radius: 25.r,
                                  backgroundColor: AppColors.greyColor
                                      .withValues(alpha: 0.2),
                                  backgroundImage: chat.profileImage.isNotEmpty
                                      ? NetworkImage(imageUrl)
                                      : null,
                                  onBackgroundImageError:
                                      chat.profileImage.isNotEmpty
                                      ? (_, __) {}
                                      : null,
                                  child: chat.profileImage.isEmpty
                                      ? Icon(
                                          Icons.person,
                                          size: 30,
                                          color: AppColors.greyColor,
                                        )
                                      : null,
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
                                          color: AppColors.whiteColor,
                                          width: 2,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            title: Text(
                              chat.displayName,
                              style: context.textTheme.headlineSmall?.copyWith(
                                fontSize: 16.sp,
                              ),
                            ),
                            subtitle: Text(
                              _htmlUnescape.convert(chat.lastMessage),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.textTheme.titleSmall?.copyWith(
                                color: AppColors.subtitleColor,
                                fontSize: 12.sp,
                              ),
                            ),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  chat.formattedTime,
                                  style: context.textTheme.labelSmall?.copyWith(
                                    color: AppColors.subtitleColor,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                                if (chat.unreadCount > 0) ...[
                                  4.h.verticalSpace,
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryColor,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      chat.unreadCount > 99
                                          ? '99+'
                                          : chat.unreadCount.toString(),
                                      style: context.textTheme.labelSmall
                                          ?.copyWith(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 10.sp,
                                          ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            onTap: () {
                              FocusManager.instance.primaryFocus?.unfocus();
                              Get.toNamed(
                                AppRoutes.chatRoomScr,
                                arguments: chat,
                              )?.then((result) {
                                if (result is Map) {
                                  final returnedStatus = result['requestStatus'];
                                  if (returnedStatus != null) {
                                    final idx = c.chatList.indexWhere(
                                          (ch) =>
                                      ch.roomId == chat.roomId ||
                                          ch.requestId == chat.requestId,
                                    );
                                    if (idx != -1) {
                                      c.chatList[idx] = c.chatList[idx].copyWith(
                                        requestStatus: returnedStatus as int,
                                      );
                                      c.chatList.refresh();
                                      c.onSearchChanged(c.searchController.text);
                                    }
                                  }
                                }
                                c.fetchChatLists();
                              });
                            },
                          ),
                        ),
                      );
                    },
                  ),
                );
              }),
            ),
          ],
        ).paddingSymmetric(horizontal: 20, vertical: 10),
      ),
    );
  }
}

class DeleteChatDialog extends StatelessWidget {
  const DeleteChatDialog({super.key});

  /// ✅ Used by Dismissible (returns true / false)
  static Future<bool> confirm() async {
    final result = await Get.dialog<bool>(const DeleteChatDialog());
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.dialogBgColor,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          /// Icon (same style as LogoutDialog)
          Icon(Icons.delete, color: AppColors.primaryColor, size: 45),

          10.h.verticalSpace,

          /// Title
          Text(
            StrConst.deleteChat.tr,
            textAlign: TextAlign.center,
            style: context.textTheme.headlineMedium,
          ),

          5.h.verticalSpace,

          /// Subtitle
          Text(
            StrConst.deleteChatConfirmation.tr,
            textAlign: TextAlign.center,
            style: context.textTheme.bodyMedium,
          ),

          20.h.verticalSpace,

          /// Buttons
          Row(
            children: [
              Expanded(
                child: OutlineButtonComponent(
                  btnText: StrConst.cancel.tr,
                  onBtnPressed: () {
                    Get.back(result: false);
                  },
                ),
              ),

              6.w.horizontalSpace,

              Expanded(
                child: ButtonComponent(
                  StrConst.delete.tr,
                  onBtnPressed: () {
                    Get.back(result: true);
                  },
                ),
              ),
            ],
          ),
        ],
      ).paddingAll(20),
    );
  }
}
