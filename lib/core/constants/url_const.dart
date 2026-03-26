import '../app_config/app_flavors.dart';

class UrlConst {
  static String baseUrl = flavors.isDev
      ? 'https://api.kinoriapp.com/api'
      : 'https://api.kinoriapp.com/api';

  static String imageBaseUrl = flavors.isDev
      ? 'https://api.kinoriapp.com'
      : 'https://api.kinoriapp.com';

  //country,state,city
  static String getCountries = '$baseUrl/common-lists/get-all-countries';
  static String getStates = '$baseUrl/common-lists/get-all-states';
  static String getCities = '$baseUrl/common-lists/get-all-cities';

  //Auth
  static String login = '$baseUrl/auth/login';
  static String signUp = '$baseUrl/auth/signup';
  static String forgotPassword = '$baseUrl/auth/forgot-password';
  static String mergeAccount = '$baseUrl/auth/merge-account';
  static String changePassword = '$baseUrl/auth/change-password';

  //user
  static String getUser = '$baseUrl/user/get-user';
  static String updateUser = '$baseUrl/user/update-user';
  static String getUserInterests = '$baseUrl/interests/get-all-interests';
  static String getDocumentBySlug = '$baseUrl/general-docs/document';
  static String deleteAccountUrl = '$baseUrl/user/delete-account';

  //notification
  static String registerFcmToken = '$baseUrl/notification/register-token';
  static String getNotifications = '$baseUrl/notification';
  static String getNotificationCounts = '$baseUrl/notification/counts';
  static String markAllNotificationsAsRead = '$baseUrl/notification/read-all';
  static String deleteNotification = '$baseUrl/notification';

  //home
  static String getFeedList = '$baseUrl/feed/user-lists';
  static String rejectUser = '$baseUrl/feed/reject-user';
  static String sendMessage = '$baseUrl/chat/send-message';

  // chat
  static String getChatList = '$baseUrl/chat/lists';
  static String getChatMessages = '$baseUrl/chat/messages';
  static String markRoomAsRead = '$baseUrl/chat/mark-read';
  static  String deleteMessage = '$baseUrl/chat/delete-message';
  static  String clearChatHistory = '$baseUrl/chat/clear-chat';
  static  String editMessage = '$baseUrl/chat/edit-message';
  static  String submitVerification = '$baseUrl/verification/submit';
  static  String deleteDirectChat = '$baseUrl/chat/delete-direct-chat';
  static  String blockUnblockUser = '$baseUrl/chat/block-unblock';
  static  String getAllReportReasons = '$baseUrl/common-lists/get-all-report-reasons';
  static  String reportUser = '$baseUrl/user/report-user';
  static  String reportMessage = '$baseUrl/chat/report-message';

  // community
  static  String getRecommendedCommunities = '$baseUrl/communities/recommended';
  static  String joinCommunity = '$baseUrl/group/join-request';
  static  String getChatRoomMembers = '$baseUrl/chat/members';
  static  String leaveCommunity = '$baseUrl/group/leave';

  // group chat
  static String getAvailableFriends = '$baseUrl/user/get-available-friends';
  static String createGroup = '$baseUrl/group/create';
  static String respondToChatRequest = '$baseUrl/chat/respond-request';

  // safety mode
  static String getSafetyPreferences = '$baseUrl/user/safety';
  static String updateSafetyPreferences = '$baseUrl/user/safety';

  // notification
  static String getNotificationPreferences = '$baseUrl/user/notification-preferences';
  static String updateNotificationPreferences = '$baseUrl/user/notification-preferences';



}
