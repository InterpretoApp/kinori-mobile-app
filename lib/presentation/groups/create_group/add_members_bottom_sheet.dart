import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/string_constants.dart';
import '../../../core/constants/url_const.dart';
import '../../../data/models/available_friends_model.dart';
import '../../../domain/repositories/community_repo.dart';
import '../../utils/button_component.dart';
import '../../utils/loader_view.dart';

class AddMembersBottomSheet extends StatefulWidget {
  final CommunityRepo communityRepo;
  final Function(List<AvailableFriend> members) onMembersSelected;
  final List<AvailableFriend>? existingMembers;

  const AddMembersBottomSheet({
    super.key,
    required this.communityRepo,
    required this.onMembersSelected,
    this.existingMembers,
  });

  @override
  State<AddMembersBottomSheet> createState() => _AddMembersBottomSheetState();
}

class _AddMembersBottomSheetState extends State<AddMembersBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  final RxList<AvailableFriend> _allFriends = <AvailableFriend>[].obs;
  final RxList<AvailableFriend> _filteredFriends = <AvailableFriend>[].obs;
  final RxList<AvailableFriend> _selectedMembers = <AvailableFriend>[].obs;
  final RxBool _isLoading = false.obs;
  final RxBool _isLoadingMore = false.obs;
  final RxBool _hasMore = true.obs;
  final RxInt _skip = 0.obs;
  final int _limit = 20;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    if (widget.existingMembers != null) {
      _selectedMembers.addAll(widget.existingMembers!);
    }
    _fetchAvailableFriends();
    _setupScrollListener();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _setupScrollListener() {
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
        if (!_isLoadingMore.value && _hasMore.value) {
          _fetchAvailableFriends(isLoadMore: true);
        }
      }
    });
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase().trim();
    if (query.isEmpty) {
      _filteredFriends.value = List.from(_allFriends);
    } else {
      _filteredFriends.value = _allFriends.where((friend) {
        final fullName = '${friend.fName} ${friend.lName ?? ''}'.toLowerCase();
        return fullName.contains(query);
      }).toList();
    }
  }

  Future<void> _fetchAvailableFriends({bool isLoadMore = false}) async {
    if (isLoadMore) {
      _isLoadingMore.value = true;
    } else {
      _isLoading.value = true;
      _skip.value = 0;
      _allFriends.clear();
    }

    try {
      final queryParams = {
        'skip': _skip.value,
        'limit': _limit,
      };

      final response = await widget.communityRepo.getAvailableFriends(queryParams: queryParams);

      if (response.isSuccess && response.data != null) {
        final List<AvailableFriend> newFriends =
        (response.data as List).map((json) => AvailableFriend.fromJson(json)).toList();

        if (newFriends.isEmpty) {
          _hasMore.value = false;
        } else {
          _allFriends.addAll(newFriends);
          _skip.value += newFriends.length;

          if (newFriends.length < _limit) {
            _hasMore.value = false;
          }
        }
        _onSearchChanged();
      } else {
        _showErrorSnackbar(response.message);
      }
    } catch (e) {
      // _showErrorSnackbar(StrConst.somethingWentWrong.tr);
    } finally {
      if (isLoadMore) {
        _isLoadingMore.value = false;
      } else {
        _isLoading.value = false;
      }
    }
  }

  void _showErrorSnackbar(String message) {
    Get.snackbar(
      StrConst.error.tr,
      message,
      backgroundColor: Colors.red.withOpacity(0.8),
      colorText: Colors.white,
    );
  }

  void _toggleMemberSelection(AvailableFriend friend) {
    setState(() {
      final index = _selectedMembers.indexWhere((m) => m.id == friend.id);
      if (index != -1) {
        _selectedMembers.removeAt(index);
      } else {
        _selectedMembers.add(friend);
      }
    });
  }

  void _onConfirm() {
    widget.onMembersSelected(_selectedMembers.toList());
    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: Get.isDarkMode ? AppColors.secondaryColor : AppColors.whiteColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          _buildDragHandle(),
          _buildHeader(),
          _buildSearchBar(),
          _buildSelectedCount(),
          SizedBox(height: 6.h),
          _buildFriendsList(),
          _buildConfirmButton(),
        ],
      ),
    );
  }

  Widget _buildDragHandle() {
    return Container(
      margin: EdgeInsets.only(top: 8.h, bottom: 4.h),
      width: 40.w,
      height: 4.h,
      decoration: BoxDecoration(
        color: AppColors.dividerColor.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: AppColors.dividerColor.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              StrConst.communityAddMembers.tr,
              style: Get.context!.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 16.sp,
              ),
            ),
          ),
          GestureDetector(
            onTap: () => Get.back(),
            child: Container(
              padding: EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.dividerColor.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.close, size: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: TextField(
        controller: _searchController,
        style: TextStyle(fontSize: 13.sp),
        decoration: InputDecoration(
          hintText: StrConst.communitySearchMembers.tr,
          hintStyle: TextStyle(
            fontSize: 13.sp,
            color: AppColors.subtitleColor,
          ),
          prefixIcon: Icon(Icons.search, color: AppColors.subtitleColor, size: 18),
          filled: true,
          fillColor: AppColors.listCardColor,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: AppColors.primaryColor, width: 1),
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          isDense: true,
        ),
      ),
    );
  }

  Widget _buildSelectedCount() {
    return Obx(() {
      if (_selectedMembers.isEmpty) return SizedBox.shrink();
      return Container(
        margin: EdgeInsets.symmetric(horizontal: 16.w),
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: AppColors.primaryColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.people, size: 14, color: AppColors.primaryColor),
            SizedBox(width: 6.w),
            Text(
              '${_selectedMembers.length} ${StrConst.communityMembersSelected.tr}',
              style: TextStyle(
                fontSize: 12.sp,
                color: AppColors.primaryColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildFriendsList() {
    return Expanded(
      child: Obx(() {
        if (_isLoading.value && _allFriends.isEmpty) {
          return Center(child: LottieLoader(isPrimary: true));
        }

        if (_filteredFriends.isEmpty) {
          return _buildEmptyState();
        }

        return ListView.separated(
          controller: _scrollController,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
          itemCount: _filteredFriends.length + (_isLoadingMore.value ? 1 : 0),
          separatorBuilder: (context, index) => SizedBox(height: 6.h),
          itemBuilder: (context, index) {
            if (index == _filteredFriends.length) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(12.h),
                  child: LottieLoader(isPrimary: true),
                ),
              );
            }

            final friend = _filteredFriends[index];

            return Obx(() {
              final isSelected = _selectedMembers.any((m) => m.id == friend.id);
              return _FriendTile(
                friend: friend,
                isSelected: isSelected,
                onTap: () => _toggleMemberSelection(friend),
              );
            });
          },
        );
      }),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline, size: 48, color: AppColors.subtitleColor),
          SizedBox(height: 12.h),
          Text(
            StrConst.communityNoFriendsFound.tr,
            style: TextStyle(
              fontSize: 13.sp,
              color: AppColors.subtitleColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConfirmButton() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: Get.isDarkMode ? AppColors.secondaryColor : AppColors.whiteColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Obx(() {
        return ButtonComponent(
          _selectedMembers.isEmpty
              ? '${StrConst.communityAddSelected.tr} (0)'
              : '${StrConst.communityAddSelected.tr} (${_selectedMembers.length})',
          onBtnPressed: _onConfirm,
        );
      }),
    );
  }
}

class _FriendTile extends StatelessWidget {
  final AvailableFriend friend;
  final bool isSelected;
  final VoidCallback onTap;

  const _FriendTile({
    required this.friend,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.primaryColor.withValues(alpha: 0.1)
              : AppColors.listCardColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColors.primaryColor : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.greyColor.withValues(alpha: 0.2),
              backgroundImage: friend.profileImg.isNotEmpty
                  ? CachedNetworkImageProvider(
                friend.profileImg.startsWith('http')
                    ? friend.profileImg
                    : '${UrlConst.imageBaseUrl}${friend.profileImg}',
              )
                  : null,
              child: friend.profileImg.isEmpty
                  ? Icon(Icons.person, size: 20, color: AppColors.greyColor)
                  : null,
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${friend.fName} ${friend.lName ?? ''}'.trim(),
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (friend.shortIntro != null && friend.shortIntro!.isNotEmpty) ...[
                    SizedBox(height: 1.h),
                    Text(
                      friend.shortIntro!,
                      style: TextStyle(
                        fontSize: 11.sp,
                        color: AppColors.subtitleColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primaryColor : Colors.transparent,
                border: Border.all(
                  color: isSelected ? AppColors.primaryColor : AppColors.subtitleColor,
                  width: 2,
                ),
                shape: BoxShape.circle,
              ),
              child: isSelected
                  ? Icon(Icons.check, size: 12, color: AppColors.whiteColor)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}