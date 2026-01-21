import '../../core/constants/api_response_constants.dart';

abstract class HomeRepo {
  Future<ApiResponse> getFeedListApi({
    required Map<String, dynamic> queryParams,
  });

  Future<ApiResponse> getNotifications({
    required Map<String, dynamic> queryParams,
  });

  Future<ApiResponse<dynamic>> rejectUserApi({
    required int targetUserId,
  });

  Future<ApiResponse<dynamic>> sendMessageApi({
    required Map<String, dynamic> data,
  });
}
