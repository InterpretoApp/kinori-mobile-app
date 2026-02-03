import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_kinori/core/services/prefs_service.dart';
import 'package:flutter_kinori/core/translations/languages_string/english_translations.dart';

import '../utils/logger.dart';
import 'languages_string/arabic_translations.dart';
import 'languages_string/bengali_translations.dart';
import 'languages_string/chinese_translations.dart';
import 'languages_string/englishUk_translations.dart';
import 'languages_string/french_translations.dart';
import 'languages_string/german_translations.dart';
import 'languages_string/hindi_translation.dart';
import 'languages_string/italian_translations.dart';
import 'languages_string/japanese_translations.dart';
import 'languages_string/portuguese_translations.dart';
import 'languages_string/russian_translations.dart';
import 'languages_string/spanish_translations.dart';
import 'languages_string/urdu_translations.dart';

final localizationService = _LocalizationService();

class _LocalizationService extends Translations {
  static final _LocalizationService _instance = _LocalizationService._internal();
  factory _LocalizationService() => _instance;

  _LocalizationService._internal();

  Locale defaultLocale = Locale('en', 'US');
  Locale fallbackLocale = Locale('es', 'US');

  static const List<Locale> supportedLocales = [
    Locale('en', 'US'), // English (US)
    Locale('en', 'GB'), // English (UK)
    Locale('es', 'ES'), // Spanish
    Locale('fr', 'FR'), // French
    Locale('de', 'DE'), // German
    Locale('pt', 'PT'), // Portuguese
    Locale('ru', 'RU'), // Russian
    Locale('ja', 'JP'), // Japanese
    Locale('zh', 'CN'), // Mandarin (Chinese Simplified)
    Locale('bn', 'IN'), // Bengali
    Locale('ur', 'PK'), // Urdu
    Locale('it', 'IT'), // Italian
    Locale('ar', 'SA'), // Arabic
    Locale('hi', 'IN'), // Hindi
  ];


  /// Translation map for supported languages
  @override
  @override
  Map<String, Map<String, String>> get keys => {
    'en_US': English.data,
    'en_GB': EnglishUK.data,
    'es_ES': Spanish.data,
    'fr_FR': French.data,
    'de_DE': German.data,
    'pt_PT': Portuguese.data,
    'ru_RU': Russian.data,
    'ja_JP': Japanese.data,
    'zh_CN': Chinese.data,
    'bn_IN': Bengali.data,
    'ur_PK': Urdu.data,
    'it_IT': Italian.data,
    'ar_SA': Arabic.data,
    'hi_IN': Hindi.data,
  };


  /// Initializes the localization service with the stored or default locale
  Future<void> initialize() async {
    try {
      final storedLocale = await getStoredLocale();
      Get.updateLocale(storedLocale);
      logger.i('Localization initialized with locale: ${storedLocale.toString()}');
    } catch (e, stackTrace) {
      logger.e('Failed to initialize localization: $e', stackTrace);
      Get.updateLocale(defaultLocale);
    }
  }

  /// Changes the locale by index
  Future<void> changeLocaleByIndex(int index) async {
    try {
      if (index < 0 || index >= supportedLocales.length) {
        logger.w('Invalid locale index: $index, falling back to default');
        await _setLocale(defaultLocale);
        return;
      }
      final locale = supportedLocales[index];
      await _setLocale(locale);
      logger.i('Locale changed to: ${locale.toString()}');
    } catch (e, stackTrace) {
      logger.e('Failed to change locale by index: $e', stackTrace);
      await _setLocale(defaultLocale);
    }
  }

  /// Changes the locale by language code (e.g., 'en_US')
  Future<void> changeLocaleByCode(String langCode) async {
    try {
      final locale = _parseLocale(langCode);
      if (!supportedLocales.contains(locale)) {
        logger.w('Unsupported locale code: $langCode, falling back to default');
        await _setLocale(defaultLocale);
        return;
      }
      await _setLocale(locale);
      logger.i('Locale changed to: ${locale.toString()}');
    } catch (e, stackTrace) {
      logger.e('Failed to change locale by code: $e', stackTrace);
      await _setLocale(defaultLocale);
    }
  }

  /// Retrieves the current or stored locale
  Future<Locale> getStoredLocale() async {
    try {
      final langCode = await prefs.getValue<String>(key: 'languageCode', defaultValue: null);
      if (langCode == null) {
        logger.d('No stored locale found, returning default: ${defaultLocale.toString()}');
        return defaultLocale;
      }
      final locale = _parseLocale(langCode);
      return supportedLocales.contains(locale) ? locale : defaultLocale;
    } catch (e, stackTrace) {
      logger.e('Failed to get stored locale: $e', stackTrace);
      return defaultLocale;
    }
  }

  /// Gets the current active locale
  Locale getCurrentLocale() {
    final locale = Get.locale ?? defaultLocale;
    logger.d('Current locale: ${locale.toString()}');
    return locale;
  }

  /// Checks if a locale is supported
  bool isLocaleSupported(Locale locale) {
    final isSupported = supportedLocales.contains(locale);
    logger.d('Checking if locale is supported: ${locale.toString()} -> $isSupported');
    return isSupported;
  }

  /// Internal method to set and persist locale
  Future<void> _setLocale(Locale locale) async {
    try {
      Get.updateLocale(locale);
      await prefs.setValue(key: 'languageCode', value: locale.toString());
    } catch (e, stackTrace) {
      logger.e('Failed to set locale: $e', stackTrace);
      rethrow;
    }
  }

  /// Parses a locale string (e.g., 'en_US') into a Locale object
  Locale _parseLocale(String langCode) {
    final parts = langCode.split('_');
    if (parts.length != 2) {
      logger.w('Invalid locale code format: $langCode, using default');
      return defaultLocale;
    }
    return Locale(parts[0], parts[1]);
  }
}