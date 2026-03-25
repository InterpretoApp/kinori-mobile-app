import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/services/init_service.dart';
import 'package:flutter_kinori/presentation/profile_setup_flow/setup_profile/setup_profile_scr.dart';
import 'package:flutter_kinori/presentation/utils/app_switch.dart';
import 'package:flutter_kinori/presentation/utils/button_component.dart';
import 'package:flutter_kinori/presentation/utils/loader_view.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../core/constants/app_assets.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/string_constants.dart';
import '../../core/routes/app_routes.dart';
import '../utils/common_appbar.dart';
import '../utils/main_scaffold.dart';
import '../utils/common_chip.dart';
import '../utils/svg_icon_component.dart';
import 'profile_ctrl.dart';

class ProfileScr extends StatelessWidget {
  ProfileScr({super.key});

  final ProfileCtrl c = Get.find<ProfileCtrl>();

  @override
  Widget build(BuildContext context) {
    return MainScaffold(
      appBar: CommonPageAppBar(
        title: StrConst.profileTitle.tr,
        /*actionIcon: AppAssets.notificationBellIcon,
        onActionPressed: () {
          Get.toNamed(AppRoutes.notificationScr);
        },*/
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Profile Image
              ProfileAvatar(),

              12.h.verticalSpace,

              /// Name
              Center(
                child: Obx(() {
                  return Text(
                    app.userModel().fName,
                    style: context.textTheme.headlineLarge?.copyWith(
                      fontSize: 20.sp,
                    ),
                  );
                }),
              ),

              15.h.verticalSpace,

              /// Location Chips
              LocationChipRow(),

              const SizedBox(height: 20),

              /// Origin Section
              Obx(() {
                return OriginInfoCard(
                  bornIn: app.userModel().birthplaceCity,
                  grewUpIn: app.userModel().hometownCity,
                  movedTo: app.userModel().currentCity,
                  mutualCount: app.userModel().mutualConnections.length,
                  avatarImages: app
                      .userModel()
                      .mutualConnections
                      .take(3)
                      .map((conn) => conn.profileImageUrl)
                      .toList(),
                );
              }),
              15.h.verticalSpace,

              /// Menu Items
              Container(
                decoration: BoxDecoration(
                  color: AppColors.whiteColor.withValues(
                    alpha: Get.isDarkMode ? 0.1 : 0.3,
                  ),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  children: [
                    8.h.verticalSpace,
                    ProfileMenuItem(
                      icon: AppAssets.editProfileIcon,
                      title: StrConst.profileEditProfile.tr,
                      onTap: () {
                        Get.toNamed(AppRoutes.editProfileScr);
                      },
                    ),
                    ProfileDivider(),
                    ProfileMenuItem(
                      icon: AppAssets.editProfileLocationIcon,
                      title: StrConst.profileEditLocation.tr,
                      onTap: () {
                        Get.toNamed(AppRoutes.editLocationAndAddressScr);
                      },
                    ),
                    ProfileDivider(),
                    ProfileMenuItem(
                      icon: AppAssets.editLanguageIcon,
                      title: StrConst.profileEditLanguage.tr,
                      onTap: () {
                        Get.toNamed(AppRoutes.editLanguageScr);
                      },
                    ),
                    ProfileDivider(),
                    ProfileMenuItem(
                      icon: AppAssets.safetyModeIcon,
                      title: StrConst.profileSafetyMode.tr,
                      onTap: () {
                        Get.toNamed(AppRoutes.safetyModeScr);
                      },
                    ),
                    ProfileDivider(),
                    ProfileMenuItem(
                      icon: AppAssets.changePwLockIcon,
                      title: StrConst.profileChangePassword.tr,
                      onTap: () {
                        Get.toNamed(AppRoutes.changePasswordScr);
                      },
                    ),
                    ProfileDivider(),
                    ProfileMenuItem(
                      icon: AppAssets.notificationSettingIcon,
                      title: StrConst.profileNotificationSettings.tr,
                      onTap: () {
                        Get.toNamed(AppRoutes.notificationSettingsScr);
                      },
                    ),
                    ProfileDivider(),

                    /// Dark Mode
                    Obx(() {
                      return ProfileMenuSwitch(
                        icon: AppAssets.themeModeIcon,
                        title: StrConst.profileDarkMode.tr,
                        value: c.isDarkMode.value,
                        onChanged: c.toggleDarkMode,
                      );
                    }),
                    8.h.verticalSpace,
                  ],
                ),
              ),
              15.h.verticalSpace,
              Container(
                decoration: BoxDecoration(
                  color: AppColors.whiteColor.withValues(
                    alpha: Get.isDarkMode ? 0.1 : 0.3,
                  ),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Column(
                  children: [
                    8.h.verticalSpace,
                    ProfileMenuItem(
                      icon: AppAssets.privacyPolicyIcon,
                      title: StrConst.profilePrivacyPolicy.tr,
                      onTap: () {
                        Get.toNamed(
                          AppRoutes.privacyPolicyScr,
                          arguments: 'privacy-policy',
                        );
                      },
                    ),
                    ProfileDivider(),
                    ProfileMenuItem(
                      icon: AppAssets.termsAndConditionsIcon,
                      title: StrConst.profileTermsConditions.tr,
                      onTap: () {
                        Get.toNamed(
                          AppRoutes.termsOfServicesScr,
                          arguments: 'terms-conditions',
                        );
                      },
                    ),
                    8.h.verticalSpace,
                  ],
                ),
              ),

              15.h.verticalSpace,

              Container(
                decoration: BoxDecoration(
                  color: AppColors.whiteColor.withValues(
                    alpha: Get.isDarkMode ? 0.1 : 0.3,
                  ),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: ProfileMenuItem(
                  icon: AppAssets.logoutIcon,
                  title: StrConst.profileLogout.tr,
                  isLogout: true,

                  onTap: () async {
                    await LogoutDialog.show();
                  },
                ),
              ),
              15.h.verticalSpace,
              GestureDetector(
                onTap: (){
                  DeleteAccountDialog.show();
                },
                child: Align(
                  alignment: Alignment.center,
                  child: Text(
                    StrConst.profileDeleteAccount.tr,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: Colors.redAccent,
                    ),
                  ),
                ),
              ),

              20.h.verticalSpace,
            ],
          ),
        ),
      ),
    );
  }
}

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key});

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
            child: Obx(() {
              return CircleAvatar(
                radius: 60.r,
                backgroundColor: AppColors.subtitleColor,
                backgroundImage: app.userModel().profileImg.isNotEmpty
                    ? CachedNetworkImageProvider(
                        app.userModel().profileImageUrl,
                      )
                    : null,
              );
            }),
          ),
          if (app.userModel().isVerified == 1)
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

class LocationChipRow extends StatelessWidget {
  const LocationChipRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final locations = [
        app.userModel.value.birthplaceCity,
        app.userModel.value.currentCity,
        app.userModel.value.hometownCity,
      ].where((location) => location.isNotEmpty).toList();
      if (locations.isEmpty) {
        return const SizedBox.shrink();
      }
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
    });
  }
}

class OriginInfoCard extends StatelessWidget {
  final String bornIn;
  final String grewUpIn;
  final String movedTo;
  final int mutualCount;
  final List<String> avatarImages; // asset or network urls

  const OriginInfoCard({
    super.key,
    required this.bornIn,
    required this.grewUpIn,
    required this.movedTo,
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
          /// Origin Title
          Text(
            StrConst.profileOriginTitle.tr,
            style: context.textTheme.headlineSmall,
          ),

          5.h.verticalSpacingRadius,

          /// Origin Text
          RichText(
            text: TextSpan(
              style: context.textTheme.titleSmall?.copyWith(
                fontSize: ScreenUtil().deviceType(context) == DeviceType.tablet
                    ? 8.sp
                    : 12.sp,
              ),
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

          /// Mutual Connection Title
          if (mutualCount > 0)
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                10.h.verticalSpace,
                Text(
                  StrConst.profileMutualConnectionsTitle.tr,
                  style: context.textTheme.headlineSmall,
                ),
                5.h.verticalSpace,

                /// Mutual Avatars + Text
                GestureDetector(
                  onTap: () {
                    // TODO: Open bottom sheet to show user list
                  },
                  child: Row(
                    children: [
                      MutualAvatarStack(images: avatarImages),
                      5.w.horizontalSpace,
                      Expanded(
                        child: Text(
                          "$mutualCount ${StrConst.profileMutualConnectionsMore.tr}",
                          style: context.textTheme.titleSmall?.copyWith(
                            fontSize: 12.sp,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class MutualAvatarStack extends StatelessWidget {
  final List<String> images;

  const MutualAvatarStack({super.key, required this.images});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 30,
      width: images.length > 1 ? (images.length * 22).toDouble() : 35,
      child: Stack(
        children: List.generate(images.length, (index) {
          return Positioned(
            left: index * 14,
            child: CircleAvatar(
              radius: 15,
              backgroundColor: Colors.white,
              child: CircleAvatar(
                radius: 14,
                backgroundImage: images[index].startsWith('http')
                    ? CachedNetworkImageProvider(images[index])
                    : AssetImage(AppAssets.profilePlaceholderImg),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class ProfileMenuItem extends StatelessWidget {
  final String icon;
  final String title;
  final bool isLogout;
  final VoidCallback? onTap;

  const ProfileMenuItem({
    super.key,
    required this.icon,
    required this.title,
    this.isLogout = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsetsGeometry.symmetric(horizontal: 15),
      leading: SvgIconComponent(icon: icon, color: AppColors.svgIconColor),
      title: Text(title, style: context.textTheme.bodyMedium),
      trailing: isLogout
          ? SizedBox()
          : Icon(
              Icons.arrow_forward_ios,
              color: AppColors.svgIconColor,
              size: 18,
            ),
      onTap: onTap,
    );
  }
}

class ProfileMenuSwitch extends StatelessWidget {
  final String icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  const ProfileMenuSwitch({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.only(left: 15, right: 5),
      leading: SvgIconComponent(icon: icon, color: AppColors.svgIconColor),
      title: Text(title, style: context.textTheme.bodyMedium),
      trailing: AppSwitch(value: value, onChanged: onChanged),
    );
  }
}

class ProfileDivider extends StatelessWidget {
  const ProfileDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Divider(
      color: AppColors.secondaryColor.withValues(alpha: 0.2),
      thickness: 0.5,
    );
  }
}

class LogoutDialog extends StatelessWidget {
  const LogoutDialog({super.key});

  static Future<void> show() {
    return Get.dialog(const LogoutDialog());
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
          SvgIconComponent(
            icon: AppAssets.logoutIcon,
            color: AppColors.primaryColor,
            height: 45,
          ),
          10.h.verticalSpace,
          Text(
            StrConst.profileLogoutTitle.tr,
            textAlign: TextAlign.center,
            style: context.textTheme.headlineMedium,
          ),
          5.h.verticalSpace,
          Text(
            StrConst.profileLogoutSubtitle.tr,
            textAlign: TextAlign.center,
            style: context.textTheme.bodyMedium,
          ),
          20.h.verticalSpace,
          Row(
            children: [
              Expanded(
                child: OutlineButtonComponent(
                  btnText: StrConst.cancel.tr,
                  onBtnPressed: () {
                    Get.back();
                  },
                ),
              ),
              6.w.horizontalSpace,
              Expanded(
                child: ButtonComponent(
                  StrConst.profileLogout.tr,
                  onBtnPressed: () {
                    Get.showOverlay(
                      loadingWidget: LottieLoader(isPrimary: true),
                      asyncFunction: () async {
                        await app.logout();
                      },
                    );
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

class DeleteAccountDialog extends StatelessWidget {
  const DeleteAccountDialog({super.key});

  static Future<void> show() {
    return Get.dialog(const DeleteAccountDialog());
  }

  @override
  Widget build(BuildContext context) {
    final ProfileCtrl c = Get.find<ProfileCtrl>();

    return Dialog(
      backgroundColor: AppColors.dialogBgColor,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.delete_forever, color: Colors.red, size: 45),
          10.h.verticalSpace,

          Text(
            StrConst.profileDeleteAccountTitle.tr,
            textAlign: TextAlign.center,
            style: context.textTheme.headlineMedium,
          ),

          5.h.verticalSpace,

          Text(
            StrConst.profileDeleteAccountSubtitle.tr,
            textAlign: TextAlign.center,
            style: context.textTheme.bodyMedium,
          ),

          20.h.verticalSpace,

          Row(
            children: [
              Expanded(
                child: OutlineButtonComponent(
                  btnText: StrConst.cancel.tr,
                  borderColor: Colors.redAccent,
                  onBtnPressed: () {
                    Get.back();
                  },
                ),
              ),
              6.w.horizontalSpace,
              Expanded(
                child: ButtonComponent(
                  StrConst.delete.tr,
                  btnColor: Colors.redAccent,
                  onBtnPressed: () {
                    Get.showOverlay(
                      loadingWidget: LottieLoader(isPrimary: true),
                      asyncFunction: () async {
                        await app.deleteAccount();
                      },
                    );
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
