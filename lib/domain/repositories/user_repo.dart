import 'dart:typed_data';

import '../../core/constants/api_response_constants.dart';

abstract class UserRepo {
  Future<ApiResponse> getUserById({required int userId});
  Future<ApiResponse> updateUser({required int userId, Map<String, dynamic>? data});
  Future<ApiResponse> getUserInterests();
  Future<ApiResponse> getDocumentBySlug({required String slug});
  Future<ApiResponse> deleteAccount();

}