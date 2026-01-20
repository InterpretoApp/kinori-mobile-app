import '../../core/constants/api_response_constants.dart';
import '../../data/models/user_model.dart';

abstract class AuthRepo {
  Future<ApiResponse> loginApi({required Map<String, dynamic> data});

  Future<ApiResponse> signupApi({required Map<String, dynamic> data});

  Future<ApiResponse> googleLoginApi({required Map<String, dynamic> data});

  Future<ApiResponse> appleLoginApi({required Map<String, dynamic> data});

  Future<ApiResponse> forgotPasswordApi({required String email});

  Future<ApiResponse> mergeAccountApi({required Map<String, dynamic> data});

  Future<ApiResponse> changePasswordApi({required Map<String, dynamic> data});
}