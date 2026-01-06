import 'package:get/get.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import '../../../core/utils/logger.dart';

class SocialAuthException implements Exception {
  final String message;

  SocialAuthException(this.message);

  @override
  String toString() => message;
}

class SocialAuthResult {
  final String email;
  final String token;
  final String? fullName;

  SocialAuthResult({
    required this.email,
    required this.token,
    this.fullName,
  });
}

class SocialAuthService {
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  final RxBool _isGoogleInitialized = false.obs;

  /// ---------------- GOOGLE ----------------

  Future<void> _initGoogle() async {
    if (_isGoogleInitialized.value) return;

    try {
      await _googleSignIn.initialize(
        serverClientId:
        "643891502538-h0mqhpvfk4ifnlac9ihoh0u0segkqu6b.apps.googleusercontent.com",
      );
      _isGoogleInitialized(true);
    } catch (e) {
      logger.e("Google init failed: $e");
      throw SocialAuthException(
        "Google Sign-In configuration error. Please contact support.",
      );
    }
  }

  Future<SocialAuthResult> googleSignIn() async {
    try {
      await _initGoogle();

      if (!_googleSignIn.supportsAuthenticate()) {
        throw SocialAuthException(
          "Google Sign-In is not supported on this device.",
        );
      }

      await _googleSignIn.signOut();

      final GoogleSignInAccount account =
      await _googleSignIn.authenticate(
        scopeHint: ['email', 'profile'],
      );

      final auth = account.authentication;

      if (auth.idToken == null) {
        throw SocialAuthException(
          "Unable to authenticate with Google. Please try again.",
        );
      }

      return SocialAuthResult(
        email: account.email,
        token: auth.idToken!,
        fullName: account.displayName,
      );
    } on GoogleSignInException catch (e) {
      logger.e("GoogleSignInException: ${e.code.name} - ${e.description}");
      throw SocialAuthException(_mapGoogleError(e));
    } catch (e) {
      logger.e("Unknown Google sign-in error: $e");
      throw SocialAuthException(
        "Google sign-in failed. Please try again.",
      );
    }
  }

  String _mapGoogleError(GoogleSignInException e) {
    switch (e.code.name) {
      case 'canceled':
        return 'Sign-in was cancelled.';
      case 'interrupted':
        return 'Sign-in was interrupted. Please try again.';
      case 'clientConfigurationError':
        return 'Google Sign-In configuration issue.';
      case 'providerConfigurationError':
        return 'Google Sign-In is temporarily unavailable.';
      case 'uiUnavailable':
        return 'Google Sign-In UI unavailable.';
      case 'userMismatch':
        return 'Account mismatch detected. Please try again.';
      default:
        return 'Unexpected Google Sign-In error.';
    }
  }

  /// ---------------- APPLE ----------------

  Future<SocialAuthResult> appleSignIn() async {
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      if (credential.identityToken == null) {
        throw SocialAuthException(
          "Unable to authenticate with Apple. Please try again.",
        );
      }

      final fullName =
      "${credential.givenName ?? ""} ${credential.familyName ?? ""}".trim();

      return SocialAuthResult(
        email: credential.email ?? "",
        token: credential.userIdentifier!,
        fullName: fullName.isEmpty ? null : fullName,
      );
    } catch (e) {
      logger.e("Apple sign-in error: $e");
      throw SocialAuthException(
        "Apple sign-in failed. Please try again.",
      );
    }
  }
}
