import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_kinori/core/constants/api_response_constants.dart';
import 'package:flutter_kinori/core/constants/url_const.dart';
import 'package:flutter_kinori/domain/repositories/user_repo.dart';

import '../../core/network/api_client.dart';
import '../../core/utils/logger.dart';

class UserImpl extends UserRepo{
  @override
  Future<ApiResponse> getUserById({required int userId}) async {
    try {
      final res = await apiService.get(
        url: UrlConst.getUser,
        queryParameters: {'user_id': userId},
      );
      ApiResponse response = ApiResponse.fromJson(res.data);
      if (response.isSuccess) {
        return response;
      }
      return response;
    } catch (e) {
      logger.e('Error get user by id: ${e.toString()}');
      rethrow;
    }
  }

  @override
  Future<ApiResponse> updateUser({required int userId, Map<String, dynamic>? data}) async {
    try {
      final res = await apiService.put(
        url: UrlConst.updateUser,
        body: {'user_id': userId, if (data != null) ...data},
        options: Options(
          contentType: 'multipart/form-data',
        ),
      );
      ApiResponse response = ApiResponse.fromJson(res.data);
      if (response.isSuccess) {
        return response;
      }

      return response;
    } catch (e) {

      logger.e('Error get update user: ${e.toString()}');
      rethrow;
    }
  }

  @override
  Future<ApiResponse<dynamic>> getUserInterests() async {
    try {
      final res = await apiService.get(
        url: UrlConst.getUserInterests,
      );

      ApiResponse response = ApiResponse.fromJson(res.data);

      if (response.isSuccess) {
        return response;
      }
      return response;
    } catch (e) {
      logger.e('Error get interests list: ${e.toString()}');
      rethrow;
    }
  }

  @override
  Future<ApiResponse> getDocumentBySlug({required String slug}) async {
    try {
      final res = await apiService.get(
        url: UrlConst.getDocumentBySlug,
        queryParameters: {'slug': slug},
      );

      ApiResponse response = ApiResponse.fromJson(res.data);

      if (response.isSuccess) {
        return response;
      }
      return response;
    } catch (e) {
      logger.e('Error get document by slug: ${e.toString()}');
      rethrow;
    }
  }

  @override
  Future<ApiResponse> deleteAccount() async {
    try {
      final res = await apiService.delete(
        url: UrlConst.deleteAccountUrl,
      );

      ApiResponse response = ApiResponse.fromJson(res.data);

      if (response.isSuccess) {
        return response;
      }

      return response;
    } catch (e) {
      logger.e('Error delete account: ${e.toString()}');
      rethrow;
    }
  }

}