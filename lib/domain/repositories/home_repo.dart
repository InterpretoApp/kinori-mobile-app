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
}
