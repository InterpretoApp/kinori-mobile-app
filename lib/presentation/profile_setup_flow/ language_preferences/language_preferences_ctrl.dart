import 'package:get/get.dart';

import '../../../core/services/init_service.dart';
import '../../../core/utils/logger.dart';
import '../../utils/custom_toast_and_loader_component.dart';

class LanguagePreferencesCtrl extends GetxController {
  final Map<String, String> languageCodeMap = {
    'English (US)': 'en-US',
    'English (UK)': 'en-GB',
    'Hindi': 'hi',
    'Spanish': 'es',
    'French': 'fr',
    'German': 'de',
    'Portuguese': 'pt',
    'Arabic': 'ar',
    'Russian': 'ru',
    'Japanese': 'ja',
    'Mandarin': 'zh',
    'Bengali': 'bn',
    'Urdu': 'ur',
    'Italian': 'it',
  };

  List<String> get languages => languageCodeMap.keys.toList();

  /// Single selection
  RxString selectedLanguage = 'English (US)'.obs;

  void selectLanguage(String language) {
    selectedLanguage.value = language;
  }

  Future<void> submitLanguagePreference() async {
    CustomLoaderMessage.showLoader(false);
    try {
      final payload = {
        'lang_preference': languageCodeMap[selectedLanguage.value] ?? 'en-US',
        'is_onboarding_complete': 1,
      };

      logger.i('Update language payload: $payload');

      final res = await app.userRepo.updateUser(
        userId: app.userModel().id,
        data: payload,
      );

      if (!res.isSuccess) {
        CustomLoaderMessage.hideLoader();
        throw res.message;
      }

      /// Refresh user data
      await app.getUserDetails();

      CustomLoaderMessage.hideLoader();
      logger.i('Language preference updated successfully');
    } catch (e, stackTrace) {
      CustomLoaderMessage.hideLoader();
      logger.e('Submit language error: $e', stackTrace);
      rethrow;
    }
  }

}
