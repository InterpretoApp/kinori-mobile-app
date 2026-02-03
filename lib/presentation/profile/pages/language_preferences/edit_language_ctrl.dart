import 'package:get/get.dart';

import '../../../../core/services/init_service.dart';
import '../../../../core/translations/localization.dart';
import '../../../../core/utils/logger.dart';
import '../../../utils/custom_toast_and_loader_component.dart';

class EditLanguageCtrl extends GetxController {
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

  RxString selectedLanguage = 'English (US)'.obs;

  @override
  void onInit() {
    super.onInit();
    _loadCurrentLanguage();
  }

  void _loadCurrentLanguage() {
    final storedPreference = app.userModel().langPreference;

    logger.i('Loading current language preference: $storedPreference');

    if (storedPreference != null && storedPreference.isNotEmpty) {
      final languageName = languageCodeMap.entries
          .firstWhere(
            (entry) => entry.value == storedPreference,
            orElse: () => MapEntry('English (US)', 'en-US'),
          )
          .key;

      selectedLanguage.value = languageName;
      logger.i('Current language set to: $languageName ($storedPreference)');
    } else {
      logger.i(
        'No stored language preference found, defaulting to English (US)',
      );
    }
  }

  void selectLanguage(String language) {
    logger.i('Language selected: $language');
    selectedLanguage.value = language;
  }

  String _convertToLocaleFormat(String backendCode) {
    final mapping = {
      'en-US': 'en_US',
      'en-GB': 'en_GB',
      'hi': 'hi_IN',
      'es': 'es_ES',
      'fr': 'fr_FR',
      'de': 'de_DE',
      'pt': 'pt_PT',
      'ar': 'ar_SA',
      'ru': 'ru_RU',
      'ja': 'ja_JP',
      'zh': 'zh_CN',
      'bn': 'bn_IN',
      'ur': 'ur_PK',
      'it': 'it_IT',
    };

    final localeCode = mapping[backendCode] ?? 'en_US';
    logger.i(
      'Converting backend code "$backendCode" to locale format "$localeCode"',
    );
    return localeCode;
  }

  Future<void> submitLanguagePreference() async {
    CustomLoaderMessage.showLoader(false);
    try {
      final backendLanguageCode =
          languageCodeMap[selectedLanguage.value] ?? 'en-US';

      logger.i(
        'Submitting language preference: ${selectedLanguage.value} (backend code: $backendLanguageCode)',
      );

      final payload = {'lang_preference': backendLanguageCode};

      logger.i('Update language payload: $payload');

      final res = await app.userRepo.updateUser(
        userId: app.userModel().id,
        data: payload,
      );

      if (!res.isSuccess) {
        CustomLoaderMessage.hideLoader();
        logger.e('Failed to update language preference: ${res.message}');
        throw res.message;
      }

      logger.i('Language preference updated on backend successfully');

      final localeCode = _convertToLocaleFormat(backendLanguageCode);
      logger.i('Changing app locale to: $localeCode');

      await localizationService.changeLocaleByCode(localeCode);

      final currentLocale = localizationService.getCurrentLocale();
      logger.i(
        'App locale changed successfully. Current locale: ${currentLocale.toString()}',
      );

      logger.i('Refreshing user details...');
      await app.getUserDetails();

      Get.back();
      CustomLoaderMessage.hideLoader();
      logger.i('Language preference flow completed successfully');
    } catch (e, stackTrace) {
      CustomLoaderMessage.hideLoader();
      logger.e('Submit language error: $e', stackTrace);
      rethrow;
    }
  }
}
