import 'package:flutter/material.dart';
import 'package:flutter_kinori/presentation/utils/custom_toast_and_loader_component.dart';
import 'package:flutter_kinori/presentation/utils/toast_view.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../../core/constants/api_response_constants.dart';
import '../../../core/constants/string_constants.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/services/init_service.dart';
import '../../../core/services/prefs_service.dart';
import '../../../core/utils/logger.dart';
import '../../../data/models/user_model.dart';
import '../../../domain/repositories/auth_repo.dart';
import '../social_auth.dart';

class SignUpCtrl extends GetxController {
  final AuthRepo authRepo;

  SignUpCtrl(this.authRepo);

  final formKey = GlobalKey<FormState>();
  final SocialAuthService socialAuth = SocialAuthService();

  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final confirmPasswordCtrl = TextEditingController();

  final emailFocus = FocusNode();
  final passwordFocus = FocusNode();
  final confirmPasswordFocus = FocusNode();

  RxBool isTermsAccepted = false.obs;

  // final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  // RxBool isGoogleSignInInitialized = false.obs;

/*  /// Initialize Google Sign-In (required in v7+)
  Future<void> _initializeGoogleSignIn() async {
    try {
      await _googleSignIn.initialize(
        serverClientId: "643891502538-h0mqhpvfk4ifnlac9ihoh0u0segkqu6b.apps.googleusercontent.com"
      );
      isGoogleSignInInitialized(true);
    } catch (e) {
      logger.e('Failed to initialize Google Sign-In: $e');
      isGoogleSignInInitialized(false);
    }
  }

  /// Ensure Google Sign-In is initialized before use
  Future<void> _ensureGoogleSignInInitialized() async {
    if (!isGoogleSignInInitialized.value) {
      await _initializeGoogleSignIn();
    }
  }*/

  /// Email signup
  void signupApiCall() async {
    CustomLoaderMessage.showLoader(false);
    try {
      if (isTermsAccepted.isFalse) {
        CustomToastMessage.showToast(
          StrConst.errorAcceptTermsAndConditions.tr,
          ToastType.error,
        );
        CustomLoaderMessage.hideLoader();
        return;
      }

      Map<String, dynamic> data = {
        'email': emailCtrl.text.trim(),
        'password': passwordCtrl.text.trim(),
        'role': 1, // user role
        'login_type': 1, //email
      };

      var response = await authRepo.signupApi(data: data);

      if (response.isSuccess) {
        app.setUser = UserModel.fromJson(response.data ?? {});
        CustomToastMessage.showToast(StrConst.successSignUp.tr, ToastType.success);
        CustomLoaderMessage.hideLoader();
        app.addFcmTokenApi();
        app.redirect();
      } else {
        CustomLoaderMessage.hideLoader();
        CustomToastMessage.showToast(response.message, ToastType.error);
      }
    } catch (e) {
      logger.e('signup api call error $e');
      CustomToastMessage.showToast(e.toString(), ToastType.error);
      CustomLoaderMessage.hideLoader();
    }
  }

  /// Google signup
  Future<void> googleSignUp() async {
    CustomLoaderMessage.showLoader(false);
    try {
      final result = await socialAuth.googleSignIn();

      final data = {
        'f_name': result.fullName ?? '',
        'email': result.email,
        'login_type': 2,
        'role': 1,
        'token': result.token,
      };

      final response = await authRepo.signupApi(data: data);

      if (response.isSuccess) {
        app.setUser = UserModel.fromJson(response.data);
        CustomToastMessage.showToast(
          StrConst.successGoogleSignIn.tr,
          ToastType.success,
        );
        app.addFcmTokenApi();
        app.redirect();
        return;
      }

      CustomToastMessage.showToast(response.message, ToastType.error);
    } on SocialAuthException catch (e) {
      CustomToastMessage.showToast(e.message, ToastType.error);
    } catch (e) {
      CustomToastMessage.showToast(
        "Google sign-in failed. Please try again.",
        ToastType.error,
      );
    } finally {
      CustomLoaderMessage.hideLoader();
    }
  }

  Future<void> appleSignUp() async {
    CustomLoaderMessage.showLoader(false);
    try {
      final result = await socialAuth.appleSignIn();

      final data = {
        'f_name': result.fullName ?? '',
        'email': result.email,
        'login_type': 3,
        'role': 1,
        'token': result.token,
      };

      final response = await authRepo.signupApi(data: data);

      if (response.isSuccess) {
        app.setUser = UserModel.fromJson(response.data);
        CustomToastMessage.showToast(
          StrConst.successAppleSignIn.tr,
          ToastType.success,
        );
        app.addFcmTokenApi();
        app.redirect();
        return;
      }

      CustomToastMessage.showToast(response.message, ToastType.error);
    } on SocialAuthException catch (e) {
      CustomToastMessage.showToast(e.message, ToastType.error);
    } catch (e) {
      CustomToastMessage.showToast(
        "Apple sign-in failed. Please try again.",
        ToastType.error,
      );
    } finally {
      CustomLoaderMessage.hideLoader();
    }
  }


  /*void googleSignUp() async {
  CustomLoaderMessage.showLoader(false);
    try {
      // Ensure Google Sign-In is initialized
      await _ensureGoogleSignInInitialized();

      if (!isGoogleSignInInitialized.value) {
        CustomToastMessage.showToast("Google Sign-In is not available. Please try again.", ToastType.error);
        CustomLoaderMessage.hideLoader();
        return;
      }

      // Check if authenticate is supported on this platform
      if (!_googleSignIn.supportsAuthenticate()) {
        CustomToastMessage.showToast("Google Sign-In is not supported on this platform.", ToastType.error);
        CustomLoaderMessage.hideLoader();
        return;
      }

      // First sign out to ensure clean sign-in
      await _googleSignIn.signOut();

      // Use authenticate() instead of signIn() in v7+
      final GoogleSignInAccount googleUser = await _googleSignIn.authenticate(

        scopeHint: ['email', 'profile'],
      );

      // Get authentication tokens (now synchronous in v7+)
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      // Check if we have the required tokens
      if (googleAuth.idToken == null) {
        CustomToastMessage.showToast("Google sign-in failed. Please try again.", ToastType.error);
        CustomLoaderMessage.hideLoader();
        return;
      }

      final fullName = googleUser.displayName ?? "";
      final email = googleUser.email;
      final authToken = googleAuth.idToken;

      Map<String, dynamic> data = {
        'f_name': fullName,
        'email': email,
        'login_type': 2, // 2 for Google
        'role': 1, // 1 for user
        'token': authToken,
      };

      ApiResponse response = await authRepo.signupApi(data: data);

      if (response.isSuccess) {
        UserModel user = UserModel.fromJson(response.data);
        app.setUser = user;
        app.redirect();
        CustomToastMessage.showToast('Google sign in successfully', ToastType.success);
        CustomLoaderMessage.hideLoader();
      } else {
        CustomToastMessage.showToast(response.message, ToastType.error);
        CustomLoaderMessage.hideLoader();
      }
    } on GoogleSignInException catch (e) {
      logger.e("Google Sign-In error: ${e.code.name} - ${e.description}");
      String errorMessage = _getGoogleSignInErrorMessage(e);
      CustomToastMessage.showToast(errorMessage, ToastType.error);
      CustomLoaderMessage.hideLoader();
    } catch (e) {
      logger.e("Google sign-in error: $e");
      CustomToastMessage.showToast("Google sign-in failed. Please try again.", ToastType.error);
      CustomLoaderMessage.hideLoader();
    }
  }

  /// Convert GoogleSignInException to user-friendly message
  String _getGoogleSignInErrorMessage(GoogleSignInException exception) {
    switch (exception.code.name) {
      case 'canceled':
        return 'Sign-in was cancelled. Please try again if you want to continue.';
      case 'interrupted':
        return 'Sign-in was interrupted. Please try again.';
      case 'clientConfigurationError':
        return 'There is a configuration issue with Google Sign-In. Please contact support.';
      case 'providerConfigurationError':
        return 'Google Sign-In is currently unavailable. Please try again later.';
      case 'uiUnavailable':
        return 'Google Sign-In is currently unavailable. Please try again later.';
      case 'userMismatch':
        return 'There was an issue with your account. Please sign out and try again.';
      case 'unknownError':
      default:
        return 'An unexpected error occurred during Google Sign-In. Please try again.';
    }
  }*/

  /*void appleSignUp() async{
    CustomLoaderMessage.showLoader(false);
    try {
      final credential = await SignInWithApple.getAppleIDCredential(

        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      logger.d('apple credential: $credential');

      if (credential.identityToken == null) {
        CustomToastMessage.showToast("Apple sign-in failed. Please try again.", ToastType.error);
        CustomLoaderMessage.hideLoader();
        return;
      }

      final fullName =
      "${credential.givenName ?? ""} ${credential.familyName ?? ""}".trim();
      final email = credential.email ?? "";
      final authToken = credential.userIdentifier;

      Map<String, dynamic> data = {
        'f_name': fullName,
        'email': email,
        'login_type': 3, // 3 for apple
        'role': 1, // 1 for user
        'token': authToken,
      };

      ApiResponse response = await authRepo.signupApi(data: data);

      if (response.isSuccess) {
        UserModel user = UserModel.fromJson(response.data);
        app.setUser = user;
        CustomToastMessage.showToast('Apple sign in successfully', ToastType.success);
        app.redirect();
        CustomLoaderMessage.hideLoader();
      } else {
        CustomToastMessage.showToast(response.message, ToastType.error);
        CustomLoaderMessage.hideLoader();
      }
    } catch (e) {
      logger.e(e.toString());
      CustomLoaderMessage.hideLoader();
    }
  }*/

  @override
  void onClose() {
    emailCtrl.dispose();
    passwordCtrl.dispose();
    confirmPasswordCtrl.dispose();
    emailFocus.dispose();
    passwordFocus.dispose();
    confirmPasswordFocus.dispose();
    super.onClose();
  }
}
