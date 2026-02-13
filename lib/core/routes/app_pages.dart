import 'package:flutter_kinori/presentation/auth/forgot_password/forgot_password_binding.dart';
import 'package:flutter_kinori/presentation/auth/forgot_password/forgot_password_scr.dart';
import 'package:flutter_kinori/presentation/chat/chat_room/chat_room_binding.dart';
import 'package:flutter_kinori/presentation/chat/chat_room/chat_room_scr.dart';
import 'package:flutter_kinori/presentation/bottom_navigation/bottom_navigation_binding.dart';
import 'package:flutter_kinori/presentation/bottom_navigation/bottom_navigation_scr.dart';
import 'package:flutter_kinori/presentation/chat/chat_binding.dart';
import 'package:flutter_kinori/presentation/chat/chat_scr.dart';
import 'package:flutter_kinori/presentation/community/community_binding.dart';
import 'package:flutter_kinori/presentation/community/community_detail/community_detail_scr.dart';
import 'package:flutter_kinori/presentation/groups/create_group/create_group_binding.dart';
import 'package:flutter_kinori/presentation/groups/create_group/create_group_scr.dart';
import 'package:flutter_kinori/presentation/groups/group_chat_room/group_chat_room_binding.dart';
import 'package:flutter_kinori/presentation/groups/group_chat_room/group_chat_room_scr.dart';
import 'package:flutter_kinori/presentation/groups/groups_binding.dart';
import 'package:flutter_kinori/presentation/home/home_binding.dart';
import 'package:flutter_kinori/presentation/home/home_scr.dart';
import 'package:flutter_kinori/presentation/home/notification/notification_scr.dart';
import 'package:flutter_kinori/presentation/profile/other_user_profile/other_user_profile_binding.dart';
import 'package:flutter_kinori/presentation/profile/other_user_profile/other_user_profile_scr.dart';
import 'package:flutter_kinori/presentation/profile/pages/change_password/change_password_binding.dart';
import 'package:flutter_kinori/presentation/profile/pages/change_password/change_password_scr.dart';
import 'package:flutter_kinori/presentation/profile/pages/edit_profile/edit_profile_binding.dart';
import 'package:flutter_kinori/presentation/profile/pages/edit_profile/edit_profile_scr.dart';
import 'package:flutter_kinori/presentation/profile/pages/language_preferences/edit_language_binding.dart';
import 'package:flutter_kinori/presentation/profile/pages/language_preferences/edit_language_scr.dart';
import 'package:flutter_kinori/presentation/profile/pages/location_and_address/edit_location_and_address_binding.dart';
import 'package:flutter_kinori/presentation/profile/pages/location_and_address/edit_location_and_address_scr.dart';
import 'package:flutter_kinori/presentation/profile/pages/terms_and_privacy/privacy_policy_scr.dart';
import 'package:flutter_kinori/presentation/profile/profile_binding.dart';
import 'package:flutter_kinori/presentation/profile_setup_flow/profile_setup_flow_binding.dart';
import 'package:flutter_kinori/presentation/profile_setup_flow/profile_setup_flow_scr.dart';
import 'package:flutter_kinori/presentation/utils/no_internet_screen.dart';
import 'package:get/get.dart';
import 'package:flutter_kinori/core/routes/app_routes.dart';
import 'package:flutter_kinori/presentation/on_boarding_scr/on_boarding_binding.dart';
import 'package:flutter_kinori/presentation/on_boarding_scr/on_boarding_scr.dart';
import 'package:flutter_kinori/presentation/splash_scr/splash_binding.dart';
import 'package:flutter_kinori/presentation/splash_scr/splash_scr.dart';

import '../../presentation/auth/login/login_binding.dart';
import '../../presentation/auth/login/login_scr.dart';
import '../../presentation/auth/signup/signup_binding.dart';
import '../../presentation/auth/signup/signup_scr.dart';
import '../../presentation/profile/pages/notification_settings/notification_settings_binding.dart';
import '../../presentation/profile/pages/notification_settings/notification_settings_scr.dart';
import '../../presentation/profile/pages/safety_mode/safety_mode_binding.dart';
import '../../presentation/profile/pages/safety_mode/safety_mode_scr.dart';
import '../../presentation/profile/pages/terms_and_privacy/terms_and_peivacy_bindings.dart';
import '../../presentation/profile/pages/terms_and_privacy/terms_of_services_scr.dart';

class AppPages {
  static Transition downUp = Transition.downToUp;
  static Transition rightLeft = Transition.rightToLeft;
  static Transition cupertino = Transition.cupertino;

  static List<GetPage> pages = <GetPage>[
    GetPage(
      name: AppRoutes.splashScr,
      page: () => SplashScr(),
      binding: SplashBinding(),
      transition: downUp,
    ),
    GetPage(
      name: AppRoutes.onBoardingScr,
      page: () => OnBoardingScr(),
      binding: OnBoardingBinding(),
      transition: downUp,
    ),
    GetPage(
      name: AppRoutes.loginScr,
      page: () => LoginScr(),
      binding: LoginBinding(),
      transition: downUp,
    ),
    GetPage(
      name: AppRoutes.signUpScr,
      page: () => SignUpScr(),
      binding: SignUpBinding(),
      transition: downUp,
    ),
    /*GetPage(
      name: AppRoutes.termsOfServiceScr,
      page: () => TermsOfService(),
      binding: SignUpBinding(),
      transition: downUp,
    ),
    GetPage(
      name: AppRoutes.privacyPolicyScr,
      page: () => PrivacyPolicyScreen(),
      binding: SignUpBinding(),
      transition: downUp,
    ),*/
    GetPage(
      name: AppRoutes.forgotPasswordScr,
      page: () => ForgotPasswordScr(),
      binding: ForgotPasswordBinding(),
      transition: rightLeft,
    ),
    GetPage(
      name: AppRoutes.profileSetupFlowScr,
      page: () => ProfileSetupScr(),
      binding: ProfileSetupFlowBinding(),
      transition: rightLeft,
    ),
    GetPage(
      name: AppRoutes.bottomNavigationScr,
      page: () => BottomNavigationScr(),
      bindings: [
        BottomNavigationBinding(),
        HomeBinding(),
        ChatBinding(),
        CommunityBinding(),
        GroupsBinding(),
        ProfileBinding(),
      ],
      transition: rightLeft,
    ),
    GetPage(
      name: AppRoutes.notificationScr,
      page: () => NotificationScr(),
      transition: rightLeft,
    ),
    GetPage(
      name: AppRoutes.chatRoomScr,
      page: () => ChatRoomScr(),
      binding: ChatRoomBinding(),
      transition: rightLeft,
    ),
    GetPage(
      name: AppRoutes.communityDetailScr,
      page: () => CommunityDetailScr(),
      binding: CommunityBinding(),
      transition: rightLeft,
    ),
    GetPage(
      name: AppRoutes.groupChatRoomScr,
      page: () => GroupChatRoomScr(),
      binding: GroupChatRoomBinding(),
      transition: rightLeft,
    ),
    GetPage(
      name: AppRoutes.createGroupScr,
      page: () => CreateGroupScr(),
      binding: CreateGroupBinding(),
      transition: downUp,
    ),
    GetPage(
      name: AppRoutes.editProfileScr,
      page: () => EditProfileScr(),
      binding: EditProfileBinding(),
      transition: rightLeft,
    ),
    GetPage(
      name: AppRoutes.editLocationAndAddressScr,
      page: () => EditLocationAndAddressScr(),
      binding: EditLocationAndAddressBinding(),
      transition: rightLeft,
    ),
    GetPage(
      name: AppRoutes.editLanguageScr,
      page: () => EditLanguageScr(),
      binding: EditLanguageBinding(),
      transition: rightLeft,
    ),
    GetPage(
      name: AppRoutes.changePasswordScr,
      page: () => ChangePasswordScr(),
      binding: ChangePasswordBinding(),
      transition: rightLeft,
    ),
    GetPage(
      name: AppRoutes.safetyModeScr,
      page: () => SafetyModeScr(),
      binding: SafetyModeBinding(),
      transition: rightLeft,
    ),
    GetPage(
      name: AppRoutes.notificationSettingsScr,
      page: () => NotificationSettingsScr(),
      binding: NotificationSettingsBinding(),
      transition: rightLeft,
    ),
    GetPage(
      name: AppRoutes.otherUserProfileScr,
      page: () => OtherUserProfileScr(),
      binding: OtherUserProfileBinding(),
      transition: rightLeft,
    ),

    GetPage(
      name: AppRoutes.noInternetConnectionScr,
      page: () => NoInternetScreen(),
      transition: rightLeft,
    ),


    GetPage(
      name: AppRoutes.termsOfServicesScr,
      page: () => TermsOfServicesScr(),
      binding: TermsAndPolicyBindings(),
      transition: Transition.cupertino,
    ),
    GetPage(
      name: AppRoutes.privacyPolicyScr,
      page: () => PrivacyPolicyScr(),
      binding: TermsAndPolicyBindings(),
      transition: Transition.cupertino,
    ),
  ];
}
