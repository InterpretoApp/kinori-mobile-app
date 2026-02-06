import '../../core/constants/api_response_constants.dart';

abstract class NotificationRepo {
  Future<ApiResponse> getNotifications({
    required Map<String, dynamic> queryParams,
  });

  Future<ApiResponse> getNotificationCounts();

  Future<ApiResponse> markAllNotificationsAsRead();

  Future<ApiResponse> deleteNotification({
    required int notificationId,
  });
}