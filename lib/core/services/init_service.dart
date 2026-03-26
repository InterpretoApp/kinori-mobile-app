import 'dart:io';
import 'package:android_id/android_id.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_kinori/core/constants/url_const.dart';
import 'package:flutter_kinori/core/services/notification_service.dart';
import 'package:flutter_kinori/core/services/prefs_service.dart';
import 'package:flutter_kinori/core/services/remote_config_service.dart';
import 'package:flutter_kinori/core/services/socket_service.dart';
import 'package:flutter_kinori/core/theme/app_themes.dart';
import 'package:flutter_kinori/data/irepository/user_impl.dart';
import 'package:flutter_kinori/data/models/user_interests_model.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:flutter_kinori/core/routes/app_routes.dart';
import 'package:flutter_kinori/core/utils/logger.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';

import '../../data/irepository/country_state_city_impl.dart';
import '../../data/models/city_model.dart';
import '../../data/models/country_model.dart';
import '../../data/models/state_model.dart';
import '../../data/models/user_model.dart';
import '../../domain/repositories/country_state_city_repo.dart';
import '../../domain/repositories/user_repo.dart';
import '../../firebase_options.dart';
import '../../presentation/utils/custom_toast_and_loader_component.dart';
import '../../presentation/utils/toast_view.dart';
import '../constants/api_response_constants.dart';
import '../constants/app_assets.dart';
import '../constants/string_constants.dart';
import '../network/api_client.dart';
import '../translations/localization.dart';
import 'chat_event_service.dart';

final app = _InitService();

class _InitService {
  static final _InitService _instance = _InitService._internal();

  factory _InitService() => _instance;

  _InitService._internal();

  int? currentActiveRoomId;


  String? _versionName;
  String? _deviceId;
  int _androidVersion = 0;
  String? _lastRegisteredToken;
  DateTime? _lastRegistrationTime;
  String? get versionName => _versionName;

  String? get deviceId => _deviceId;

  int get androidVersion => _androidVersion;

  RxBool isDarkMode = false.obs;
  RxBool isNetworkAvailable = true.obs;
  bool _isShowingNoInternetScreen = false;

  String? mapStyle;
  String? mapStyleDark;
  Rx<UserModel> userModel = Rx<UserModel>(UserModel());

  set setUser(UserModel user) {
    userModel.value = user;
    prefs.saveUser(user);
  }

  bool isIosNtfVrnCnt = false;

  RxString currentSelectedLanguage = ''.obs;

  UserRepo userRepo = UserImpl();
  CountryStateCityRepo countryStateCityRepo = CountryStateCityImpl();

  RxBool isStateLoading = false.obs;
  RxBool isCityLoading = false.obs;

  RxList<CountryModel> countryList = <CountryModel>[].obs;
  RxList<StateModel> stateList = <StateModel>[].obs;
  RxList<CityModel> cityList = <CityModel>[].obs;
  RxList<UserInterestsModel> userInterestsList = <UserInterestsModel>[].obs;

  Future<void> initialize() async {
    WidgetsFlutterBinding.ensureInitialized();
    try {
      await prefs.initialize();
      isDarkMode.value = prefs.getThemeMode();

      await localizationService.initialize();

      initLogger();
      Get.put(ChatEventService(), permanent: true);
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      await Future.wait([
        _getPackageInfo(),
        _getDeviceInfo(),
      ]);
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
      mapStyle = await rootBundle.loadString(AppAssets.gMapsDefaultStyle);
      mapStyleDark = await rootBundle.loadString(AppAssets.gMapsDefaultStyleDark);
      await dotenv.load(fileName: ".env");
      await loadUserInterests();
      // await initNotification();

      _setupConnectivityMonitoring();
     // remoteConfigService.initialize();

      logger.i('InitService initialized successfully');
    } catch (e, stackTrace) {
      logger.e('Initialization failed: $e', stackTrace);
      rethrow;
    }
  }

  void setActiveRoom(int? roomId) {
    currentActiveRoomId = roomId;
    logger.i('Active room set to: $roomId');
  }

  void _setupConnectivityMonitoring() {
    Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> results) {
      _handleConnectivityChange(results);
    });

    InternetConnection().onStatusChange.listen((status) {
      if (status == InternetStatus.connected) {
        _onInternetConnected();
      } else {
        _onInternetDisconnected();
      }
    });
  }

  void _handleConnectivityChange(List<ConnectivityResult> results) {
    final hasConnection = results.any((result) => result != ConnectivityResult.none);

    if (!hasConnection) {
      _onInternetDisconnected();
    }
  }

  void _onInternetDisconnected() {
    isNetworkAvailable.value = false;
    logger.w('Internet connection lost');

    if (!_isShowingNoInternetScreen && Get.currentRoute != AppRoutes.noInternetConnectionScr) {
      _isShowingNoInternetScreen = true;
      Get.toNamed(AppRoutes.noInternetConnectionScr);
    }
  }

  void _onInternetConnected() {
    isNetworkAvailable.value = true;
    logger.i('Internet connection restored');

    if (_isShowingNoInternetScreen && Get.currentRoute == AppRoutes.noInternetConnectionScr) {
      _isShowingNoInternetScreen = false;
      Get.back();
    }
  }

  Future<bool> checkConnectivity({bool checkOnly = false}) async {
    try {
      final hasInternet = await InternetConnection().hasInternetAccess;

      if (hasInternet) {
        isNetworkAvailable.value = true;
        logger.i('Internet connection available');

        if (checkOnly && _isShowingNoInternetScreen) {
          _isShowingNoInternetScreen = false;
          Get.back();
        }
        return true;
      } else {
        isNetworkAvailable.value = false;
        logger.w('No internet connection');

        if (!checkOnly && !_isShowingNoInternetScreen) {
          _isShowingNoInternetScreen = true;
          Get.toNamed(AppRoutes.noInternetConnectionScr);
        }
        return false;
      }
    } catch (e) {
      logger.e('Error checking connectivity: $e');
      return false;
    }
  }

  Future<void> redirect() async {
    try {
      final hasInternet = await checkConnectivity();

      if (!hasInternet) {
        logger.w('No internet during redirect, showing no internet screen');
        return;
      }

      final isFirstStart = await prefs.isFirstStart();
      userModel.value = await prefs.fetchUser();

      if (userModel().langPreference != null && userModel().langPreference!.isNotEmpty) {
        final localeMapping = {
          'en-US': 'en_US', 'en-GB': 'en_GB', 'hi': 'hi_IN',
          'es': 'es_ES', 'fr': 'fr_FR', 'de': 'de_DE',
          'pt': 'pt_PT', 'ar': 'ar_SA', 'ru': 'ru_RU',
          'ja': 'ja_JP', 'zh': 'zh_CN', 'bn': 'bn_IN',
          'ur': 'ur_PK', 'it': 'it_IT',
        };
        final localeCode = localeMapping[userModel().langPreference] ?? 'en_US';
        await localizationService.changeLocaleByCode(localeCode);
      }

      if (isFirstStart) {
        Get.offAllNamed(AppRoutes.onBoardingScr);
      } else if (userModel().id == 0) {
        Get.offAllNamed(AppRoutes.loginScr);
      } else if (userModel().isOnboardingComplete == 0) {
        Get.offAllNamed(AppRoutes.profileSetupFlowScr);
      }else if (userModel().status ==2) {
        CustomToastMessage.showToast("Account Deleted or Blocked.", ToastType.error);
        await logout();
        return;
      } else {
        Get.offAllNamed(AppRoutes.bottomNavigationScr);
        connectSocket.initialize();
      }
    } catch (e, s) {
      logger.e("Redirect error", e, s);
    }
  }

  Future<void> getUserDetails() async {
    try {
      final response = await userRepo.getUserById(userId: userModel().id);

      if (response.isSuccess) {
        UserModel user = UserModel.fromJson(response.data);
        logger.i('User data loaded successfully: ${user.toJson()}');
        user.userAuth?.apikey = app.userModel().userAuth?.apikey ?? '';
        user.userAuth?.token = app.userModel().userAuth?.token ?? '';
        app.setUser = user;
      } else {
        throw response.message;
      }
    } catch (e, stackTrace) {
     // CustomToastMessage.showToast('Failed to load user data', ToastType.error);
      logger.e('Failed to load user data---${e.toString()}', stackTrace);
    }
  }

  Future<void> _getPackageInfo() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      _versionName = '${packageInfo.version}+${packageInfo.buildNumber}';
      logger.i(
        'Package Info - App: ${packageInfo.appName}, '
            'Package: ${packageInfo.packageName}, '
            'Version: $_versionName',
      );
    } catch (e, stackTrace) {
      logger.e('Failed to get package info: $e', stackTrace);
      _versionName = 'Unknown';
    }
  }

  Future<void> _getDeviceInfo() async {
    try {
      final deviceInfoPlugin = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfoPlugin.androidInfo;
        final androidId = await AndroidId().getId();
        _deviceId = androidId ?? 'Unknown';
        _androidVersion = androidInfo.version.sdkInt;
        logger.i('Android Device - ID: $_deviceId, SDK: $_androidVersion');
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfoPlugin.iosInfo;
        _deviceId = iosInfo.identifierForVendor ?? 'Unknown';
        isIosNtfVrnCnt = getDifference(
          versionValue: iosInfo.systemVersion.toString(),
        );
        logger.i('iOS Device - ID: $_deviceId');
      } else {
        _deviceId = 'Unsupported Platform';
        logger.w('Unsupported platform: ${Platform.operatingSystem}');
      }
    } catch (e, stackTrace) {
      logger.e('Failed to get device info: $e', stackTrace);
      _deviceId = 'Unknown';
    }
  }

  bool getDifference({required String versionValue}) {
    String v1 = versionValue;
    String v2 = '15.0.0';
    int version1Number = getExtendedVersionNumber(v1);
    int version2Number = getExtendedVersionNumber(v2);
    return version1Number < version2Number;
  }

  static int getExtendedVersionNumber(String version) {
    List<String> versionCells = version.split('.');

    while (versionCells.length < 3) {
      versionCells.add('0');
    }

    int major = int.tryParse(versionCells[0]) ?? 0;
    int minor = int.tryParse(versionCells[1]) ?? 0;
    int patch = int.tryParse(versionCells[2]) ?? 0;

    return major * 10000 + minor * 100 + patch;
  }

  Future<void> logout({bool isBlocked = false}) async {
    try {
      await addFcmTokenApi(isLogout: true);

      await prefs.removeUser();
      userModel.value = UserModel();

      await Future.delayed(const Duration(milliseconds: 100));

      Get.offAllNamed(AppRoutes.loginScr);

      if(isBlocked){
        CustomToastMessage.showToast(
          'Your account has been blocked. Please contact support',
          ToastType.error,
        );
      }else{
        CustomToastMessage.showToast(StrConst.successLogout.tr, ToastType.success);
      }

      logger.i('User logged out successfully');
    } catch (e, stackTrace) {
      logger.e('Logout failed: $e', stackTrace);
    }
  }

  Future<void> deleteAccount() async {
    try {
      /// CALL DELETE API
      final res = await userRepo.deleteAccount();

      if (res.isSuccess) {

        /// Clear local data
        await prefs.removeUser();
        userModel.value = UserModel();

        await Future.delayed(const Duration(milliseconds: 100));

        /// Navigate
        Get.offAllNamed(AppRoutes.loginScr);

        CustomToastMessage.showToast(
          StrConst.successDeleteAccount.tr,
          ToastType.success,
        );
      }else{
        CustomToastMessage.showToast(
          res.message,
          ToastType.error,
        );
        return;
      }
      logger.i('User account deleted successfully');
    } catch (e, stackTrace) {
      logger.e('Account delete failed: $e', stackTrace);

      CustomToastMessage.showToast(
        "Something went wrong",
        ToastType.error,
      );
    }
  }

  Future<void> addFcmTokenApi({bool isLogout = false}) async {
    try {
      String fcmToken = '0';
      if (!isLogout) {
        fcmToken = await FirebaseMessaging.instance.getToken() ?? '0';
      }

      if (!isLogout && (fcmToken.isEmpty || fcmToken == '0')) {
        logger.w('FCM token not available.');
        return;
      }

      if (!isLogout &&
          _lastRegisteredToken == fcmToken &&
          _lastRegistrationTime != null &&
          DateTime.now().difference(_lastRegistrationTime!) < const Duration(seconds: 10)) {
        return;
      }

      logger.i('🔑 ${isLogout ? "LOGOUT" : "LOGIN"} - Sending FCM token to backend: $fcmToken');

      try {
        await registerTokenWithBackend(fcmToken, isLogout: isLogout);
        logger.i('✅ registerTokenWithBackend completed');
      } catch (e, stackTrace) {
        logger.e('❌ registerTokenWithBackend failed: $e', stackTrace);
        rethrow;
      }

      if (!isLogout) {
        _lastRegisteredToken = fcmToken;
        _lastRegistrationTime = DateTime.now();
      }
    } catch (e, stackTrace) {
      if (e.toString().contains('SERVICE_NOT_AVAILABLE')) {
        logger.w('Google Play Services unavailable.');
      } else {
        logger.e('Failed to get FCM token: $e', stackTrace);
      }
    }
  }

  Future<void> registerTokenWithBackend(String fcmToken, {bool isLogout = false}) async {
    try {
      if (fcmToken.isEmpty) {
        logger.w('Empty FCM token. Skipping backend registration.');
        return;
      }

      logger.w('${isLogout ? 'Unregistering' : 'Registering'} FCM TOKEN ====> $fcmToken');

      String id = '';
      if (Platform.isAndroid) {
        final androidInfo = await DeviceInfoPlugin().androidInfo;
        id = androidInfo.id;
      } else {
        final iosDeviceInfo = await DeviceInfoPlugin().iosInfo;
        id = iosDeviceInfo.identifierForVendor ?? '';
        isIosNtfVrnCnt = getDifference(
          versionValue: iosDeviceInfo.systemVersion.toString(),
        );
      }

      Map<String, dynamic> body = {
        'device_type': Platform.operatingSystem,
        'fcm_token': fcmToken,
        'device_id': id,
      };

      logger.i('📤 Sending to backend: $body'); // ADD THIS LOG

      final response = await apiService.post(
        url: UrlConst.registerFcmToken,
        body: body,
      );

      logger.i('📥 Backend response: ${response.data}');

      ApiResponse res = ApiResponse.fromJson(response.data);

      if (!res.isSuccess) {
        throw res.message;
      }

      logger.i('FCM token ${isLogout ? 'unregistered' : 'registered'} successfully');
    } catch (e, stackTrace) {
      logger.e('Backend ${isLogout ? 'unregistration' : 'registration'} failed: $e', stackTrace);
    }
  }
  Future<void> loadUserInterests() async {
    try {
      final res = await userRepo.getUserInterests();

      if (res.isSuccess) {
        final List<UserInterestsModel> interests = List.from(
          res.data.map((e) => UserInterestsModel.fromJson(e)),
        );

        userInterestsList.value = interests;
        logger.i('Interests list loaded: ${userInterestsList.length}');
      }
    } catch (e, stackTrace) {
      logger.e('Error loading interests list: $e', stackTrace);
    }
  }

  Future<void> loadCountries() async {
    try {
      final res = await countryStateCityRepo.getCountryList();

      if (res.isSuccess) {
        final List<CountryModel> countries = List.from(
          res.data.map((e) => CountryModel.fromJson(e)),
        );

        countryList.value = countries;
        logger.i('Country list loaded: ${countryList.length}');
      }
    } catch (e, stackTrace) {
      logger.e('Error loading country list: $e', stackTrace);
    }
  }

  Future<void> loadStates(int countryId) async {
    try {
      isStateLoading.value = true;
      stateList.clear();

      final res = await countryStateCityRepo.getStateList(countryId: countryId);

      if (res.isSuccess) {
        final List<StateModel> states = List.from(
          res.data.map((e) => StateModel.fromJson(e)),
        );

        stateList.value = states;
      }
    } catch (e, stackTrace) {
      logger.e('Error loading state list: $e', stackTrace);
    } finally {
      isStateLoading.value = false;
    }
  }

  Future<void> loadCities(int stateId) async {
    try {
      isCityLoading.value = true;
      cityList.clear();

      final res = await countryStateCityRepo.getCityList(stateId: stateId);

      if (res.isSuccess) {
        final List<CityModel> cities = List.from(
          res.data.map((e) => CityModel.fromJson(e)),
        );

        cityList.value = cities;
      }
    } catch (e, stackTrace) {
      logger.e('Error loading city list: $e', stackTrace);
    } finally {
      isCityLoading.value = false;
    }
  }
}