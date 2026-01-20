import 'package:flutter_kinori/core/constants/api_response_constants.dart';
import 'package:flutter_kinori/core/constants/url_const.dart';
import 'package:flutter_kinori/data/models/user_model.dart';
import 'package:flutter_kinori/domain/repositories/auth_repo.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';

import '../../core/network/api_client.dart';
import '../../core/utils/logger.dart';
import '../../presentation/utils/custom_toast_and_loader_component.dart';
import '../../presentation/utils/toast_view.dart';

class AuthImpl extends AuthRepo {
  @override
  Future<ApiResponse> signupApi({required Map<String, dynamic> data}) async {
    try {
      final res = await apiService.post(url: UrlConst.signUp, body: data);

      final ApiResponse response = ApiResponse.fromJson(res.data);
      if (response.isSuccess) {
        logger.i("Backend signup/login success: ${response.data}");
        if (response.data['role'] == 2) {
          CustomToastMessage.showToast(response.message, ToastType.error);
          return ApiResponse(message: response.message);
        }
        return response;
      }
      return response;
    } catch (e) {
      logger.e("Signup Error: $e");
      rethrow;
    }
  }

  @override
  Future<ApiResponse> loginApi({required Map<String, dynamic> data}) async {
    try {
      final res = await apiService.post(url: UrlConst.login, body: data);

      final ApiResponse apiResponse = ApiResponse.fromJson(res.data);
      if (apiResponse.isSuccess) {
        logger.i("login success: ${apiResponse.data}");
        if (apiResponse.data['role'] == 2) {
          CustomToastMessage.showToast(apiResponse.message, ToastType.error);
          return ApiResponse(message: apiResponse.message);
        }
        return apiResponse;
      }
      return apiResponse;
    } catch (e) {
      logger.e("Login Error: $e");
      rethrow;
    }
  }

  @override
  Future<ApiResponse<dynamic>> googleLoginApi({
    required Map<String, dynamic> data,
  }) async {
    try {
      final res = await apiService.post(url: UrlConst.login, body: data);


        final ApiResponse apiResponse = ApiResponse.fromJson(res.data);
        if (apiResponse.isSuccess) {
          logger.i("Google login success: ${apiResponse.data}");
          return apiResponse;
        }
        return apiResponse;

    } catch (e) {
      logger.e("Google login Error: $e");
      rethrow;
    }
  }

  @override
  Future<ApiResponse<dynamic>> appleLoginApi({
    required Map<String, dynamic> data,
  }) async {
    try {
      final res = await apiService.post(url: UrlConst.login, body: data);

        final ApiResponse apiResponse = ApiResponse.fromJson(res.data);
        if (apiResponse.isSuccess) {
          logger.i("Apple login success: ${apiResponse.data}");
          return apiResponse;
        }
        return apiResponse;

    } catch (e) {
      logger.e("Apple login Error: $e");
      rethrow;
    }
  }

  @override
  Future<ApiResponse> forgotPasswordApi({required String email}) async {
    try {
      final res =  await apiService.post(
        url: UrlConst.forgotPassword,
        body: {'email': email},
      );

        final ApiResponse apiResponse = ApiResponse.fromJson(res.data);
        if (apiResponse.isSuccess) {
          logger.i("Forgot password success: ${apiResponse.message}");
          return apiResponse;
        }
        return apiResponse;

    } catch (e) {
      logger.e("Forgot password Error: $e");
      rethrow;
    }
  }

  @override
  Future<ApiResponse> mergeAccountApi({
    required Map<String, dynamic> data,
  }) async {
    try {
      final res = await apiService.post(url: UrlConst.mergeAccount, body: data);

      final ApiResponse apiResponse = ApiResponse.fromJson(res.data);

      if (apiResponse.isSuccess) {
        logger.i("Account merge success: ${apiResponse.data}");
        return apiResponse;
      }

      return apiResponse;
    } catch (e) {
      logger.e("Merge account error: $e");
      rethrow;
    }
  }

  @override
  Future<ApiResponse> changePasswordApi({
    required Map<String, dynamic> data,
  }) async {
    try {
      final res = await apiService.post(url: UrlConst.changePassword, body: data);

      final ApiResponse apiResponse = ApiResponse.fromJson(res.data);

      if (apiResponse.isSuccess) {
        logger.i("Change password success: ${apiResponse.data}");
        return apiResponse;
      }

      return apiResponse;
    } catch (e) {
      logger.e("Change password error: $e");
      rethrow;
    }
  }
}
