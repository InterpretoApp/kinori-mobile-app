import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../core/constants/app_assets.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/string_constants.dart';
import '../../core/constants/url_const.dart';
import '../../core/routes/app_routes.dart';
import '../utils/common_appbar.dart';
import '../utils/common_list_card.dart';
import '../utils/main_scaffold.dart';
import '../utils/svg_icon_component.dart';
import 'groups_ctrl.dart';

class GroupsScr extends StatelessWidget {
  GroupsScr({super.key});

  final GroupsCtrl c = Get.find<GroupsCtrl>();

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      appBar: CommonPageAppBar(title: StrConst.groupsTitle.tr),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () {
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              onChanged: c.searchChat,
              decoration: InputDecoration(
                hintText: StrConst.groupsSearchHint.tr,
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
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            15.h.verticalSpace,
            Text(StrConst.allGroups.tr, style: context.textTheme.labelLarge),
            Expanded(
              child: Obx(() {
                if (c.isLoading.value) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryColor,
                    ),
                  );
                }

                if (c.filteredChatList.isEmpty) {
                  return Center(child: Text(StrConst.groupsNoGroupsFound.tr));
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

                      return CommonListCard(
                        verticalPadding: 5.h,
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          titleAlignment: ListTileTitleAlignment.top,
                          leading: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              CircleAvatar(
                                radius: 20,
                                backgroundColor: AppColors.greyColor.withValues(
                                  alpha: 0.2,
                                ),
                                child: chat.profileImage.isEmpty
                                    ? Icon(
                                        Icons.person,
                                        size: 30,
                                        color: AppColors.greyColor,
                                      )
                                    : null,
                                backgroundImage: chat.profileImage.isNotEmpty
                                    ? NetworkImage(imageUrl)
                                    : null,
                                onBackgroundImageError: (_, __) {},
                              ),
                              Positioned(
                                bottom: -15,
                                right: -15,
                                child: CircleAvatar(
                                  radius: 20,
                                  backgroundColor: AppColors.greyColor
                                      .withValues(alpha: 0.2),
                                  child: chat.profileImage.isEmpty
                                      ? Icon(
                                          Icons.person,
                                          size: 30,
                                          color: AppColors.greyColor,
                                        )
                                      : null,
                                  backgroundImage: chat.profileImage.isNotEmpty
                                      ? NetworkImage(imageUrl)
                                      : null,
                                  onBackgroundImageError: (_, __) {},
                                ),
                              ),
                            ],
                          ),
                          title: Text(
                            chat.displayName,
                            style: context.textTheme.headlineSmall?.copyWith(
                              fontSize: 16,
                            ),
                          ).paddingOnly(left: 8),
                          subtitle: Text(
                            chat.lastMessage,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.textTheme.titleSmall?.copyWith(
                              color: AppColors.subtitleColor,
                              fontSize: 12,
                            ),
                          ).paddingOnly(left: 8),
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
                                          fontSize: 10,
                                        ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          onTap: () {
                            FocusManager.instance.primaryFocus?.unfocus();
                            Get.toNamed(
                              AppRoutes.groupChatRoomScr,
                              arguments: chat,
                            )?.then((_) {
                              c.fetchChatLists();
                            });
                          },
                        ),
                      );
                    },
                  ),
                );
              }),
            ),
          ],
        ).paddingSymmetric(horizontal: 20),
      ),
      floatingActionButton: FloatingActionButton.small(
        onPressed: () {
          Get.toNamed(AppRoutes.createGroupScr)?.then((_) {
            c.fetchChatLists();
          });
        },
        child: Icon(Icons.add, color: AppColors.warmColor),
      ),
    );
  }
}
