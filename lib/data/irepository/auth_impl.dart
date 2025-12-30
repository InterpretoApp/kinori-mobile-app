import 'package:flutter_kinori/core/constants/api_response_constants.dart';
import 'package:flutter_kinori/core/constants/url_const.dart';
import 'package:flutter_kinori/data/models/user_model.dart';
import 'package:flutter_kinori/domain/repositories/auth_repo.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';

import '../../core/network/api_client.dart';
import '../../core/utils/logger.dart';
import '../../presentation/utils/custom_toast_and_loader_component.dart';
import '../../presentation/utils/toast_view.dart';

class AuthImpl extends AuthRepo{
  @override
  Future<ApiResponse> signupApi({required Map<String, dynamic> data}) async {
    try {
      final res = await apiService.post(
        url: UrlConst.signUp,
        body: data,
      );

      final ApiResponse response = ApiResponse.fromJson(res.data);
      if (response.isSuccess) {
        logger.i("Backend signup/login success: ${response.data}");
        if(response.data['role']==2){
          CustomToastMessage.showToast(response.message, ToastType.error);
          return ApiResponse(message: response.message);
        }
        return response;
      }
      return ApiResponse(message: response.message);
    } catch (e) {
      logger.e("AuthImpl Error: $e");
      rethrow;
    }
  }

  @override
  Future<ApiResponse> loginApi({required Map<String, dynamic> data}) {
    // TODO: implement loginApi
    throw UnimplementedError();
  }

  @override
  Future<ApiResponse> forgotPasswordApi({required String email}) {
    // TODO: implement forgotPasswordApi
    throw UnimplementedError();
  }




  }

