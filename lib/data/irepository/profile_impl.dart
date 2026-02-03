import 'package:flutter_kinori/core/constants/api_response_constants.dart';
import 'package:flutter_kinori/core/constants/url_const.dart';
import 'package:flutter_kinori/core/network/api_client.dart';
import 'package:flutter_kinori/core/utils/logger.dart';
import 'package:flutter_kinori/domain/repositories/profile_repo.dart';

class ProfileImpl extends ProfileRepository {
  @override
  Future<ApiResponse> getSafetyPreferencesApi() async {
    try {
      final res = await apiService.get(url: UrlConst.getSafetyPreferences);

      final ApiResponse apiResponse = ApiResponse.fromJson(res.data);
      if (apiResponse.isSuccess) {
        logger.i(
          "Safety preferences fetched successfully: ${apiResponse.data}",
        );
        return apiResponse;
      }
      return apiResponse;
    } catch (e) {
      logger.e("Get safety preferences Error: $e");
      rethrow;
    }
  }

  @override
  Future<ApiResponse> updateSafetyPreferencesApi({
    required Map<String, dynamic> data,
  }) async {
    try {
      final res = await apiService.put(
        url: UrlConst.updateSafetyPreferences,
        body: data,
      );

      final ApiResponse apiResponse = ApiResponse.fromJson(res.data);
      if (apiResponse.isSuccess) {
        logger.i(
          "Safety preferences updated successfully: ${apiResponse.message}",
        );
        return apiResponse;
      }
      return apiResponse;
    } catch (e) {
      logger.e("Update safety preferences Error: $e");
      rethrow;
    }
  }

  @override
  Future<ApiResponse> getNotificationPreferencesApi() async {
    try {


      final res = await apiService.get(
        url: UrlConst.getNotificationPreferences,

      );

      final ApiResponse apiResponse = ApiResponse.fromJson(res.data);
      if (apiResponse.isSuccess) {
        logger.i("Notification preferences fetched successfully: ${apiResponse.data}");
        return apiResponse;
      }
      return apiResponse;
    } catch (e) {
      logger.e("Get notification preferences Error: $e");
      rethrow;
    }
  }

  @override
  Future<ApiResponse> updateNotificationPreferencesApi({required Map<String, dynamic> data}) async {
    try {
      final res = await apiService.put(
        url: UrlConst.updateNotificationPreferences,
        body: data,
      );

      final ApiResponse apiResponse = ApiResponse.fromJson(res.data);
      if (apiResponse.isSuccess) {
        logger.i("Notification preferences updated successfully: ${apiResponse.message}");
        return apiResponse;
      }
      return apiResponse;
    } catch (e) {
      logger.e("Update notification preferences Error: $e");
      rethrow;
    }
  }
}

