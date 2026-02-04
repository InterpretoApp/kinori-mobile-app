import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/app_assets.dart';
import 'package:flutter_kinori/core/constants/app_colors.dart';
import 'package:flutter_kinori/core/constants/string_constants.dart';
import 'package:flutter_kinori/core/constants/url_const.dart';
import 'package:flutter_kinori/core/routes/app_routes.dart';
import 'package:flutter_kinori/presentation/chat/chat_ctrl.dart';
import 'package:flutter_kinori/presentation/utils/common_appbar.dart';
import 'package:flutter_kinori/presentation/utils/common_list_card.dart';
import 'package:flutter_kinori/presentation/utils/loader_view.dart';
import 'package:flutter_kinori/presentation/utils/svg_icon_component.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:html_unescape/html_unescape.dart';
import '../utils/main_scaffold.dart';

class ChatScr extends StatelessWidget {
  ChatScr({super.key});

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
            Expanded(
              child: Obx(() {
                if (c.isLoading.value) {
                  return Center(
                      child: LottieLoader(isPrimary: true)
                  );
                }

                if (c.filteredChatList.isEmpty) {
                  return Center(child: Text(StrConst.noChatFound.tr));
                }

                return RefreshIndicator(
                  onRefresh: c.refreshChatLists,
                  color: AppColors.primaryColor,
                  child:ListView.builder(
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
                          return await Get.dialog<bool>(
                            AlertDialog(
                              title: Text(StrConst.deleteChat.tr),
                              content: Text(StrConst.deleteChatConfirmation.tr),
                              actions: [
                                TextButton(
                                  onPressed: () => Get.back(result: false),
                                  child: Text(StrConst.cancel.tr),
                                ),
                                TextButton(
                                  onPressed: () => Get.back(result: true),
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.primaryColor,
                                  ),
                                  child: Text(StrConst.delete.tr),
                                ),
                              ],
                            ),
                          ) ?? false;
                        },
                        onDismissed: (direction) {
                          c.deleteDirectChat(chat.roomId!);
                        },
                        background: Container(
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
                                  radius: 25,
                                  backgroundColor: AppColors.greyColor.withValues(alpha: 0.2),
                                  backgroundImage: chat.profileImage.isNotEmpty
                                      ? NetworkImage(imageUrl)
                                      : null,
                                  onBackgroundImageError: chat.profileImage.isNotEmpty
                                      ? (_, __) {}
                                      : null,
                                  child: chat.profileImage.isEmpty
                                      ? Icon(Icons.person, size: 30, color: AppColors.greyColor)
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
                                fontSize: 16,
                              ),
                            ),
                            subtitle: Text(
                              _htmlUnescape.convert(chat.lastMessage),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.textTheme.titleSmall?.copyWith(
                                color: AppColors.subtitleColor,
                                fontSize: 12,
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
                                      style: context.textTheme.labelSmall?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            onTap: () {
                              FocusManager.instance.primaryFocus?.unfocus();
                              Get.toNamed(AppRoutes.chatRoomScr, arguments: chat)?.then((_) {
                                c.fetchChatLists();
                              });
                            },
                          ),
                        ),
                      );
                    },
                  )
                );
              }),
            ),
          ],
        ).paddingSymmetric(horizontal: 20),
      ),
    );
  }
}