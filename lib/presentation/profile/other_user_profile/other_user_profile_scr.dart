import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_kinori/presentation/profile/other_user_profile/other_user_profile_ctrl.dart';
import 'package:flutter_kinori/presentation/utils/common_appbar.dart';
import 'package:flutter_kinori/presentation/utils/loader_view.dart';
import 'package:flutter_kinori/presentation/utils/main_scaffold.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/string_constants.dart';
import '../../../core/services/init_service.dart';
import '../../../data/models/user_model.dart';
import '../../utils/common_chip.dart';
import '../../utils/svg_icon_component.dart';

class OtherUserProfileScr extends StatelessWidget {
  OtherUserProfileScr({super.key});

  final OtherUserProfileCtrl c = Get.find<OtherUserProfileCtrl>();

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      appBar: CommonScreenAppBar(title: ''),
      body: SafeArea(
        child: Obx(() {
          if (c.isLoading()) {
            return LottieLoader(isPrimary: true);
          }

          final user = c.otherUser.value;
          if (user == null) {
            return Center(child: Text(StrConst.noDataFound.tr));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                UserProfileAvatar(user: user),
                12.h.verticalSpace,

                /// Name
                Align(
                  alignment: Alignment.center,
                  child: Text(
                    user.fName,
                    style: context.textTheme.headlineLarge?.copyWith(
                      fontSize: 20.sp,
                    ),
                  ),
                ),

                15.h.verticalSpace,

                UserLocationChipRow(user: user),
                15.h.verticalSpace,

                UserOriginInfoCard(
                  bornIn: user.birthplaceCity,
                  grewUpIn: user.hometownCity,
                  movedTo: user.currentCity,
                ),
                // 15.h.verticalSpace,
                // UserMutualInfoCard(
                //   mutualCount: 3,
                //   avatarImages: [
                //     AppAssets.tempProfileImg,
                //     AppAssets.tempProfileImg,
                //     AppAssets.tempProfileImg,
                //   ],
                // ),
                15.h.verticalSpace,
                UserAboutCard(user: user),
                15.h.verticalSpace,
                UserInterestsCard(user: user),
                20.h.verticalSpace,
              ],
            ),
          );
        }),
      ),
    );
  }
}

class UserProfileAvatar extends StatelessWidget {
  final UserModel user;

  const UserProfileAvatar({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.infoColor, width: 2.5),
            ),
            child: CircleAvatar(
              radius: 60,
              backgroundColor: AppColors.subtitleColor,
              backgroundImage: user.profileImg.isNotEmpty
                  ? CachedNetworkImageProvider(user.profileImageUrl)
                  : null,
            ),
          ),
          if(user.isVerified == 1)
          Positioned(
            bottom: 6,
            right: 8,
            child: SvgIconComponent(icon: AppAssets.profileVerifiedLogoIcon),
          ),
        ],
      ),
    );
  }
}

class UserLocationChipRow extends StatelessWidget {
  final UserModel user;

  const UserLocationChipRow({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final locations = [
      user.birthplaceCity,
      user.currentCity,
      user.hometownCity,
    ].where((e) => e.isNotEmpty).toList();

    if (locations.isEmpty) return const SizedBox.shrink();

    return Center(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: locations.map((location) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ProfileChip(
                title: location,
                isSelected: false,
                onTap: () {},
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class UserOriginInfoCard extends StatelessWidget {
  final String bornIn;
  final String grewUpIn;
  final String movedTo;

  const UserOriginInfoCard({
    super.key,
    required this.bornIn,
    required this.grewUpIn,
    required this.movedTo,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: Get.width,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.whiteColor.withValues(
          alpha: Get.isDarkMode ? 0.1 : 0.3,
        ),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Origin Title
          Text(
            StrConst.profileOriginTitle.tr,
            style: context.textTheme.headlineSmall,
          ),

          5.h.verticalSpacingRadius,

          /// Origin Text
          RichText(
            text: TextSpan(
              style: context.textTheme.titleSmall?.copyWith(fontSize: 12),
              children: [
                TextSpan(text: "${StrConst.profileBornIn.tr}: "),
                TextSpan(text: bornIn),
                const TextSpan(text: " → "),
                TextSpan(text: "${StrConst.profileGrewUpIn.tr}: "),
                TextSpan(text: grewUpIn),
                const TextSpan(text: " → "),
                TextSpan(text: "${StrConst.profileMovedTo.tr}: "),
                TextSpan(text: movedTo),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class UserMutualInfoCard extends StatelessWidget {
  final int mutualCount;
  final List<String> avatarImages;

  const UserMutualInfoCard({
    super.key,
    required this.mutualCount,
    required this.avatarImages,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.whiteColor.withValues(
          alpha: Get.isDarkMode ? 0.1 : 0.3,
        ),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Mutual Connection Title
          Text(
            StrConst.profileMutualConnectionsTitle.tr,
            style: context.textTheme.headlineSmall,
          ),

          5.h.verticalSpace,

          /// Mutual Avatars + Text
          Row(
            children: [
              UserMutualAvatarStack(images: avatarImages),
              5.w.horizontalSpace,
              Expanded(
                child: Text(
                  "$mutualCount ${StrConst.profileMutualConnectionsMore.tr}",
                  style: context.textTheme.titleSmall?.copyWith(fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class UserMutualAvatarStack extends StatelessWidget {
  final List<String> images;

  const UserMutualAvatarStack({super.key, required this.images});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 30,
      width: (images.length * 22).toDouble(),
      child: Stack(
        children: List.generate(images.length, (index) {
          return Positioned(
            left: index * 14,
            child: CircleAvatar(
              radius: 15,
              backgroundColor: Colors.white,
              child: CircleAvatar(
                radius: 14,
                backgroundImage: AssetImage(images[index]),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class UserAboutCard extends StatelessWidget {
  final UserModel user;

  const UserAboutCard({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: Get.width,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.whiteColor.withValues(
          alpha: Get.isDarkMode ? 0.1 : 0.3,
        ),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// About Title
          Text(
            StrConst.shortIntroLabel.tr,
            style: context.textTheme.labelLarge,
          ),
          5.h.verticalSpace,
          Text(user.shortIntro, style: context.textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class UserInterestsCard extends StatelessWidget {
  final UserModel user;

  const UserInterestsCard({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: Get.width,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.whiteColor.withValues(
          alpha: Get.isDarkMode ? 0.1 : 0.3,
        ),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// Interests Title
          Text(
            StrConst.profileInterestsLabel.tr,
            style: context.textTheme.labelLarge,
          ),
          10.h.verticalSpace,
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: user.interests.map((interest) {
              return ProfileChip(
                title: interest.interest,
                isSelected: false,
                onTap: () {},
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
