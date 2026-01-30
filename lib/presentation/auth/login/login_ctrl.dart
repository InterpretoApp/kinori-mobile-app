import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_kinori/core/constants/string_constants.dart';
import 'package:flutter_kinori/core/routes/app_routes.dart';
import 'package:flutter_kinori/core/services/init_service.dart';
import 'package:flutter_kinori/domain/repositories/auth_repo.dart';
import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../../../core/constants/api_response_constants.dart';
import '../../../core/utils/logger.dart';
import '../../../core/utils/merge_account_handler.dart';
import '../../../data/models/merge_account_model.dart';
import '../../../data/models/user_model.dart';
import '../../utils/custom_toast_and_loader_component.dart';
import '../../utils/toast_view.dart';
import '../social_auth.dart';

class LoginCtrl extends GetxController {
  final AuthRepo authRepo;

  LoginCtrl(this.authRepo);

  late final MergeAccountHandler mergeHandler;
  final SocialAuthService socialAuth = SocialAuthService();

  final formKey = GlobalKey<FormState>();

  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();

  final emailFocus = FocusNode();
  final passwordFocus = FocusNode();

  // final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  // RxBool isGoogleSignInInitialized = false.obs;

  @override
  void onInit() {
    if (kDebugMode) {
      emailCtrl.text = 'namrata.kacha@equitysoft.in';
      passwordCtrl.text = 'Qwerty@123';
    }
    mergeHandler = MergeAccountHandler(
      authRepo,
      passwordCtrl: passwordCtrl,
      passwordFocus: passwordFocus,
    );
    super.onInit();
  }

  @override
  void onClose() {
    emailCtrl.dispose();
    passwordCtrl.dispose();
    emailFocus.dispose();
    passwordFocus.dispose();
    super.onClose();
  }

  /*  /// Initialize Google Sign-In (required in v7+)
  Future<void> _initializeGoogleSignIn() async {
    try {
      await _googleSignIn.initialize(
        serverClientId:
            "643891502538-h0mqhpvfk4ifnlac9ihoh0u0segkqu6b.apps.googleusercontent.com",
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

  /// Email login
  Future<void> loginWithEmailPassword() async {
    CustomLoaderMessage.showLoader(false);
    try {
      Map<String, dynamic> data = {
        "email": emailCtrl.text.trim(),
        "password": passwordCtrl.text.trim(),
        "login_type": 1,
        "role": 1,
      };
      ApiResponse response = await authRepo.loginApi(data: data);

      if (response.isSuccess) {
        UserModel user = UserModel.fromJson(response.data);
        app.setUser = user;
        await app.getUserDetails();

        if (user.role == 2) {
          logger.i('This is admin login');
          CustomLoaderMessage.hideLoader();
          CustomToastMessage.showToast('Unauthorized access', ToastType.error);
        } else {
          CustomLoaderMessage.hideLoader();
          CustomToastMessage.showToast(StrConst.successLogin.tr, ToastType.success);
          app.addFcmTokenApi();
          app.redirect();
        }
        return;
      } else if (response.data != null && response.data['canMerge'] == true) {
        final mergeInfo = MergeAccountInfo.fromJson(response.data);

        mergeHandler.handle(
          message: response.message,
          mergeInfo: mergeInfo,
          email: emailCtrl.text.trim(),
          currentLoginType: 1,
          onSuccess: loginWithEmailPassword,
        );
        CustomLoaderMessage.hideLoader();
        return;
      } else {
        CustomLoaderMessage.hideLoader();
        CustomToastMessage.showToast(response.message, ToastType.error);
      }
    } catch (e) {
      logger.i('login api call error $e');
      CustomToastMessage.showToast(e.toString(), ToastType.error);
      CustomLoaderMessage.hideLoader();
    }
  }

  /// Google login
  Future<void> loginWithGoogle() async {
    CustomLoaderMessage.showLoader(false);
    try {
      final result = await socialAuth.googleSignIn();

      final data = {
        'email': result.email,
        'login_type': 2,
        'role': 1,
        'token': result.token,
      };

      final response = await authRepo.googleLoginApi(data: data);

      if (response.isSuccess) {
        app.setUser = UserModel.fromJson(response.data);
        await app.getUserDetails();
        CustomToastMessage.showToast(
          StrConst.successGoogleSignIn.tr,
          ToastType.success,
        );
        app.addFcmTokenApi();
        app.redirect();
        return;
      } else if (response.data['canMerge'] == true) {
        mergeHandler.handle(
          message: response.message,
          mergeInfo: MergeAccountInfo.fromJson(response.data),
          email: result.email,
          token: result.token,
          currentLoginType: 2,
          onSuccess: loginWithGoogle,
        );
        return;
      } else {
        CustomToastMessage.showToast(response.message, ToastType.error);
      }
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

  /// Apple login
  Future<void> loginWithApple() async {
    CustomLoaderMessage.showLoader(false);
    try {
      final result = await socialAuth.appleSignIn();

      final data = {
        'email': result.email,
        'login_type': 3,
        'role': 1,
        'token': result.token,
      };

      final response = await authRepo.appleLoginApi(data: data);

      if (response.isSuccess) {
        app.setUser = UserModel.fromJson(response.data);
        await app.getUserDetails();
        CustomToastMessage.showToast(
          StrConst.successAppleSignIn.tr,
          ToastType.success,
        );
        app.addFcmTokenApi();
        app.redirect();
        return;
      } else if (response.data?['canMerge'] == true) {
        mergeHandler.handle(
          message: response.message,
          mergeInfo: MergeAccountInfo.fromJson(response.data),
          email: result.email,
          token: result.token,
          currentLoginType: 3,
          onSuccess: loginWithApple,
        );
        return;
      } else {
        CustomToastMessage.showToast(response.message, ToastType.error);
      }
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

  /*  void loginWithGoogle() async {
    CustomLoaderMessage.showLoader(false);
    try {
      // Ensure Google Sign-In is initialized
      await _ensureGoogleSignInInitialized();

      if (!isGoogleSignInInitialized.value) {
        CustomToastMessage.showToast(
          "Google Sign-In is not available. Please try again.",
          ToastType.error,
        );
        CustomLoaderMessage.hideLoader();
        return;
      }

      // Check if authenticate is supported on this platform
      if (!_googleSignIn.supportsAuthenticate()) {
        CustomToastMessage.showToast(
          "Google Sign-In is not supported on this platform.",
          ToastType.error,
        );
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
        CustomToastMessage.showToast(
          "Google sign-in failed. Please try again.",
          ToastType.error,
        );
        CustomLoaderMessage.hideLoader();
        return;
      }

      final email = googleUser.email;
      final authToken = googleAuth.idToken;

      Map<String, dynamic> data = {
        'email': email,
        'login_type': 2, // 2 for Google
        'role': 1, // 1 for user
        'token': authToken,
      };

      ApiResponse response = await authRepo.googleLoginApi(data: data);

      if (response.isSuccess) {
        UserModel user = UserModel.fromJson(response.data);
        app.setUser = user;
        CustomToastMessage.showToast('Google sign in successfully', ToastType.success);
        app.redirect();
        CustomLoaderMessage.hideLoader();
      } else if (response.data != null && response.data['canMerge'] == true) {
        final mergeInfo = MergeAccountInfo.fromJson(response.data);

        mergeHandler.handle(
          message: response.message,
          mergeInfo: mergeInfo,
          email: googleUser.email,
          token: googleAuth.idToken,
          currentLoginType: 2,
          onSuccess: loginWithGoogle,
        );
        CustomLoaderMessage.hideLoader();
        return;
      } else {
        CustomLoaderMessage.hideLoader();
        CustomToastMessage.showToast(response.message, ToastType.error);
      }
    } on GoogleSignInException catch (e) {
      logger.e("Google Sign-In error: ${e.code.name} - ${e.description}");
      String errorMessage = _getGoogleSignInErrorMessage(e);
      CustomToastMessage.showToast(errorMessage, ToastType.error);
      CustomLoaderMessage.hideLoader();
    } catch (e) {
      logger.e("Google sign-in error: $e");
      CustomToastMessage.showToast(
        "Google sign-in failed. Please try again.",
        ToastType.error,
      );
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

  /* void loginWithApple() async {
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
        CustomToastMessage.showToast(
          "Apple sign-in failed. Please try again.",
          ToastType.error,
        );
        CustomLoaderMessage.hideLoader();
        return;
      }

      final email = credential.email ?? "";
      final authToken = credential.userIdentifier;

      Map<String, dynamic> data = {
        'email': email,
        'login_type': 3, // 3 for apple
        'role': 1, // 1 for user
        'token': authToken,
      };

      ApiResponse response = await authRepo.appleLoginApi(data: data);

      if (response.isSuccess) {
        UserModel user = UserModel.fromJson(response.data);
        app.setUser = user;
        CustomToastMessage.showToast('Apple sign in successfully', ToastType.success);
        app.redirect();
        CustomLoaderMessage.hideLoader();
      } else if (response.data != null && response.data['canMerge'] == true) {
        final mergeInfo = MergeAccountInfo.fromJson(response.data);

        mergeHandler.handle(
          message: response.message,
          mergeInfo: mergeInfo,
          email: credential.email ?? "",
          token: credential.userIdentifier,
          currentLoginType: 3,
          onSuccess: loginWithApple,
        );
        CustomLoaderMessage.hideLoader();
        return;
      } else {
        CustomLoaderMessage.hideLoader();
        CustomToastMessage.showToast(response.message, ToastType.error);
      }
    } catch (e) {
      logger.e(e.toString());
      CustomLoaderMessage.hideLoader();
    }
  }*/
}
