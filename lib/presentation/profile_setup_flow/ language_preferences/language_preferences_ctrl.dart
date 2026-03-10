import 'package:get/get.dart';

import '../../../core/services/init_service.dart';
import '../../../core/translations/localization.dart';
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

  late RxString selectedLanguage;

  LanguagePreferencesCtrl() {
    final storedPreference = app.userModel().langPreference;
    String initialLanguage = 'English (US)';
    if (storedPreference != null && storedPreference.isNotEmpty) {
      initialLanguage = languageCodeMap.entries
          .firstWhere(
            (entry) => entry.value == storedPreference,
        orElse: () => const MapEntry('English (US)', 'en-US'),
      )
          .key;
    }
    selectedLanguage = initialLanguage.obs;
  }

  void selectLanguage(String language) {
    selectedLanguage.value = language;
  }

  Future<void> submitLanguagePreference() async {
    CustomLoaderMessage.showLoader(true);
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

      await app.getUserDetails();

      final backendLanguageCode = languageCodeMap[selectedLanguage.value] ?? 'en-US';
      final localeMapping = {
        'en-US': 'en_US', 'en-GB': 'en_GB', 'hi': 'hi_IN',
        'es': 'es_ES', 'fr': 'fr_FR', 'de': 'de_DE',
        'pt': 'pt_PT', 'ar': 'ar_SA', 'ru': 'ru_RU',
        'ja': 'ja_JP', 'zh': 'zh_CN', 'bn': 'bn_IN',
        'ur': 'ur_PK', 'it': 'it_IT',
      };
      final localeCode = localeMapping[backendLanguageCode] ?? 'en_US';
      await localizationService.changeLocaleByCode(localeCode);

      CustomLoaderMessage.hideLoader();
      logger.i('Language preference updated successfully');
    } catch (e, stackTrace) {
      CustomLoaderMessage.hideLoader();
      logger.e('Submit language error: $e', stackTrace);
      rethrow;
    }
  }
}