import '../app_config/app_flavors.dart';

class UrlConst {

  static String baseUrl = flavors.isDev
      ? 'https://api.kinoriapp.com/'
      : 'https://api.kinoriapp.com/';

  //Auth
  static String login = '${baseUrl}auth/login';
  static String signUp = '${baseUrl}auth/signup';
  static String forgotPassword = '${baseUrl}auth/forgot-password';

  //user
  static String getUser = '${baseUrl}user/get-user';
  static String updateUser = '${baseUrl}user/update-user';

}