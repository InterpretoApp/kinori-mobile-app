import 'package:get/get.dart';

class LanguagePreferencesCtrl extends GetxController {
  final languages = [
    'English (US)',
    'English (UK)',
    'Hindi',
    'Spanish',
    'French',
    'German',
    'Portuguese',
    'Arabic',
    'Russian',
    'Japanese',
  ];

  /// Single selection
  RxString selectedLanguage = 'English (US)'.obs;

  void selectLanguage(String language) {
    selectedLanguage.value = language;
  }
}
