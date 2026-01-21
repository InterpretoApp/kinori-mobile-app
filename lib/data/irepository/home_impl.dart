import 'package:flutter_kinori/core/constants/api_response_constants.dart';
import 'package:flutter_kinori/core/constants/url_const.dart';
import 'package:flutter_kinori/domain/repositories/home_repo.dart';

import '../../core/network/api_client.dart';
import '../../core/utils/logger.dart';

class HomeImpl extends HomeRepo {
  @override
  Future<ApiResponse> getFeedListApi({
    required Map<String, dynamic> queryParams,
  }) async {
    try {
      final res = await apiService.get(
        url: UrlConst.getFeedList,
        queryParameters: queryParams,
      );

      final ApiResponse apiResponse = ApiResponse.fromJson(res.data);
      if (apiResponse.isSuccess) {
        logger.i("Feed list success: ${apiResponse.data}");
        return apiResponse;
      }
      return apiResponse;
    } catch (e) {
      logger.e("Feed list Error: $e");
      rethrow;
    }
  }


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
  Future<ApiResponse<dynamic>> rejectUserApi({
    required int targetUserId,
  }) async {
    try {
      final res = await apiService.post(
        url: UrlConst.rejectUser,
        body: {
          'target_user_id': targetUserId,
        },
      );

      final ApiResponse apiResponse = ApiResponse.fromJson(res.data);
      if (apiResponse.isSuccess) {
        logger.i("User rejected successfully: ${apiResponse.message}");
        return apiResponse;
      }
      return apiResponse;

    } catch (e) {
      logger.e("Reject user Error: $e");
      rethrow;
    }
  }

  @override
  Future<ApiResponse<dynamic>> sendMessageApi({
    required Map<String, dynamic> data,
  }) async {
    try {
      final res = await apiService.post(
        url: UrlConst.sendMessage,
        body: data,
      );

      final ApiResponse apiResponse = ApiResponse.fromJson(res.data);
      if (apiResponse.isSuccess) {
        logger.i("Message sent successfully: ${apiResponse.message}");
        return apiResponse;
      }
      return apiResponse;

    } catch (e) {
      logger.e("Send message Error: $e");
      rethrow;
    }
  }
}