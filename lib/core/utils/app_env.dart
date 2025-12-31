
import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppEnv {
  static String get googleMapsKeyAndroid =>
      dotenv.env['GOOGLE_MAPS_API_KEY_ANDROID'] ?? '';
  static String get googleMapsKeyIos =>
      dotenv.env['GOOGLE_MAPS_API_KEY_IOS'] ?? '';
}
