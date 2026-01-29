import 'package:flutter/material.dart';
import 'package:flutter_kinori/presentation/utils/loader_view.dart';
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
                      child: LottieLoader(isPrimary: true)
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
                      final profileImages = chat.groupProfileImages;

                      return CommonListCard(
                        verticalPadding: 5.h,
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          titleAlignment: ListTileTitleAlignment.top,
                          leading: SizedBox(
                            width: 50,
                            height: 50,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                if (profileImages.isEmpty)
                                  CircleAvatar(
                                    radius: 25,
                                    backgroundColor: AppColors.greyColor.withValues(alpha: 0.2),
                                    child: Icon(
                                      Icons.group,
                                      size: 30,
                                      color: AppColors.greyColor,
                                    ),
                                  )
                                else if (profileImages.length == 1)
                                  CircleAvatar(
                                    radius: 25,
                                    backgroundColor: AppColors.greyColor.withValues(alpha: 0.2),
                                    backgroundImage: NetworkImage(
                                      profileImages[0].startsWith('http')
                                          ? profileImages[0]
                                          : '${UrlConst.imageBaseUrl}${profileImages[0]}',
                                    ),
                                    onBackgroundImageError: (_, __) {},
                                  )
                                else ...[
                                    Positioned(
                                      left: 0,
                                      top: 0,
                                      child: CircleAvatar(
                                        radius: 20,
                                        backgroundColor: AppColors.greyColor.withValues(alpha: 0.2),
                                        backgroundImage: NetworkImage(
                                          profileImages[0].startsWith('http')
                                              ? profileImages[0]
                                              : '${UrlConst.imageBaseUrl}${profileImages[0]}',
                                        ),
                                        onBackgroundImageError: (_, __) {},
                                      ),
                                    ),
                                    Positioned(
                                      right: 0,
                                      bottom: 0,
                                      child: CircleAvatar(
                                        radius: 20,
                                        backgroundColor: AppColors.greyColor.withValues(alpha: 0.2),
                                        backgroundImage: NetworkImage(
                                          profileImages[1].startsWith('http')
                                              ? profileImages[1]
                                              : '${UrlConst.imageBaseUrl}${profileImages[1]}',
                                        ),
                                        onBackgroundImageError: (_, __) {},
                                      ),
                                    ),
                                  ],
                              ],
                            ),
                          ),
                          title: Text(
                            chat.displayName,
                            style: context.textTheme.headlineSmall?.copyWith(
                              fontSize: 16,
                            ),
                          ).paddingOnly(left: 8),
                          subtitle: Text(
                            chat.lastMessage ?? StrConst.groupsNoMessagesYet.tr,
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
                              if (chat.formattedTime.isNotEmpty)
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