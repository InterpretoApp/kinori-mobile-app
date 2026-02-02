import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_kinori/core/services/prefs_service.dart';
import 'package:flutter_kinori/core/translations/english_translations.dart';

import '../utils/logger.dart';
import 'hindi_translation.dart';

final localizationService = _LocalizationService();

class _LocalizationService extends Translations {
  static final _LocalizationService _instance = _LocalizationService._internal();
  factory _LocalizationService() => _instance;

  _LocalizationService._internal();

  Locale defaultLocale = Locale('en', 'US');
  Locale fallbackLocale = Locale('es', 'US');

  static const List<Locale> supportedLocales = [
    Locale('en', 'US'),
    Locale('hi', 'IN'),
    Locale('es', 'ES'),
    Locale('de', 'DE'),
    Locale('it', 'CH'),
  ];

  /// Translation map for supported languages
  @override
  Map<String, Map<String, String>> get keys => {
    'en_US': English.data,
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