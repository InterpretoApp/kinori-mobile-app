import 'package:flutter_kinori/core/constants/api_response_constants.dart';

abstract class ProfileRepository {
  Future<ApiResponse> getSafetyPreferencesApi();
  Future<ApiResponse> updateSafetyPreferencesApi({required Map<String, dynamic> data});
  Future<ApiResponse> getNotificationPreferencesApi();
  Future<ApiResponse> updateNotificationPreferencesApi({required Map<String, dynamic> data});
}