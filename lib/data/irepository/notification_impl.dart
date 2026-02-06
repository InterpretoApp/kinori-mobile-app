import '../../core/constants/api_response_constants.dart';
import '../../core/constants/url_const.dart';
import '../../core/network/api_client.dart';
import '../../core/utils/logger.dart';
import '../../domain/repositories/notification_repo.dart';

class NotificationImpl implements NotificationRepo {
  @override
  Future<ApiResponse> getNotifications({
    required Map<String, dynamic> queryParams,
  }) async {
    try {
      final res = await apiService.get(
        url: UrlConst.getNotifications,
        queryParameters: queryParams,
      );

      final ApiResponse apiResponse = ApiResponse.fromJson(res.data);
      if (apiResponse.isSuccess) {
        logger.i("Notification list success: ${apiResponse.data}");
        return apiResponse;
      }
      return apiResponse;
    } catch (e) {
      logger.e("Notification list Error: $e");
      rethrow;
    }
  }

  @override
  Future<ApiResponse> getNotificationCounts() async {
    try {
      final res = await apiService.get(
        url: UrlConst.getNotificationCounts,
      );

      final ApiResponse apiResponse = ApiResponse.fromJson(res.data);
      if (apiResponse.isSuccess) {
        logger.i("Notification counts success: ${apiResponse.data}");
        return apiResponse;
      }
      return apiResponse;
    } catch (e) {
      logger.e("Notification counts Error: $e");
      rethrow;
    }
  }

  @override
  Future<ApiResponse> markAllNotificationsAsRead() async {
    try {
      final res = await apiService.post(
        url: UrlConst.markAllNotificationsAsRead,
        body: {},
      );

      final ApiResponse apiResponse = ApiResponse.fromJson(res.data);
      if (apiResponse.isSuccess) {
        logger.i("Mark all notifications as read success");
        return apiResponse;
      }
      return apiResponse;
    } catch (e) {
      logger.e("Mark all notifications as read Error: $e");
      rethrow;
    }
  }

  @override
  Future<ApiResponse> deleteNotification({
    required int notificationId,
  }) async {
    try {
      final res = await apiService.delete(
        url: '${UrlConst.deleteNotification}/$notificationId',
      );

      final ApiResponse apiResponse = ApiResponse.fromJson(res.data);
      if (apiResponse.isSuccess) {
        logger.i("Delete notification success");
        return apiResponse;
      }
      return apiResponse;
    } catch (e) {
      logger.e("Delete notification Error: $e");
      rethrow;
    }
  }
}