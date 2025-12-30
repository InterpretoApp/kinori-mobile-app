import 'dart:io';
import 'package:android_id/android_id.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_kinori/core/services/prefs_service.dart';
import 'package:flutter_kinori/core/theme/app_themes.dart';
import 'package:flutter_kinori/data/irepository/user_impl.dart';
import 'package:flutter_kinori/data/models/user_interests_model.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:flutter_kinori/core/routes/app_routes.dart';
import 'package:flutter_kinori/core/utils/logger.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';

import '../../data/irepository/country_state_city_impl.dart';
import '../../data/models/city_model.dart';
import '../../data/models/country_model.dart';
import '../../data/models/state_model.dart';
import '../../data/models/user_model.dart';
import '../../domain/repositories/country_state_city_repo.dart';
import '../../domain/repositories/user_repo.dart';
import '../../presentation/utils/custom_toast_and_loader_component.dart';
import '../../presentation/utils/toast_view.dart';

final app = _InitService();

class _InitService {
  static final _InitService _instance = _InitService._internal();
  factory _InitService() => _instance;

  _InitService._internal();

  String? _versionName;
  String? _deviceId;
  int _androidVersion = 0;

  String? get versionName => _versionName;
  String? get deviceId => _deviceId;
  int get androidVersion => _androidVersion;

  RxBool isDarkMode = false.obs;

  String? mapStyle;
  Rx<UserModel> userModel = Rx<UserModel>(UserModel());

  set setUser(UserModel user) {
    userModel.value = user;
    prefs.saveUser(user);
  }

  RxString currentSelectedLanguage = ''.obs;

  UserRepo userRepo = UserImpl();
  CountryStateCityRepo countryStateCityRepo = CountryStateCityImpl();

  RxBool isStateLoading = false.obs;
  RxBool isCityLoading = false.obs;

  /// Country / State / City Data
  RxList<CountryModel> countryList = <CountryModel>[].obs;
  RxList<StateModel> stateList = <StateModel>[].obs;
  RxList<CityModel> cityList = <CityModel>[].obs;
  RxList<UserInterestsModel> userInterestsList = <UserInterestsModel>[].obs;



  /// Initializes the service and required dependencies
  Future<void> initialize() async {
    WidgetsFlutterBinding.ensureInitialized();
    try {
      await prefs.initialize();
      isDarkMode.value = prefs.getThemeMode();
      initLogger();

      await Future.wait([
        _getPackageInfo(),
        _getDeviceInfo(),
        // Uncomment if Bluetooth initialization is needed
        // bluetoothService.initialize(),
      ]);
     // await dotenv.load(fileName: ".env");
      await loadUserInterests();
      await loadCountries();
      logger.i('InitService initialized successfully');
    } catch (e, stackTrace) {
      logger.e('Initialization failed: $e',stackTrace);
      rethrow;
    }
  }


  // void redirect(){
  //   // final isSetupCompleted = prefs.getValue<bool>(
  //   //   key: PrefKeys.profileSetupCompleted,
  //   //   defaultValue: false,
  //   // );
  //   //
  //   // if (isSetupCompleted == true) {
  //   //   Get.offAllNamed(AppRoutes.navigationScr);
  //   // } else {
  //   //   Get.offAllNamed(AppRoutes.onBoardingScr);
  //   //   // OR directly:
  //   //   // Get.offAllNamed(AppRoutes.profileSetupScr);
  //   // }
  //   Get.offNamed(AppRoutes.onBoardingScr);
  //   // final isCompleted = prefs.getValue<bool>(
  //   //   key: PrefKeys.profileSetupCompleted,
  //   //   defaultValue: false,
  //   // );
  //   //
  //   // if (isCompleted == true) {
  //   //   Get.offAllNamed(AppRoutes.navigationScr);
  //   // } else {
  //   //   Get.offAllNamed(AppRoutes.profileSetupFlowScr);
  //   // }
  //
  // }

  Future<void> redirect() async {
    try {
      userModel.value = await prefs.fetchUser();
      if (userModel().id > 0) {
        final isFirstStart = await prefs.isFirstStart();
       // initNotification();
        if (isFirstStart) {
          await Get.offAllNamed(AppRoutes.onBoardingScr);
        }else if(!(userModel().isOnboardingComplete==0)) {
          await Get.offAllNamed(AppRoutes.profileSetupFlowScr);
        }else {
            await Get.offAllNamed(AppRoutes.bottomNavigationScr);
        }
      } else {
        await Get.offAllNamed(AppRoutes.loginScr);
      }
    } on Exception catch (e) {
      logger.e("", e, StackTrace.current);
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
        // prefs.getNotificationPerf();
      } else {
        throw response.message;
      }
    } catch (e) {
      CustomToastMessage.showToast('Failed to load user data', ToastType.error);
      logger.e('Failed to load user data---${e.toString()}');
    }
  }

  /// Retrieves package information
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

  /// Retrieves device information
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

  Future<void> loadUserInterests() async {
    try {
      final res = await userRepo.getUserInterests();

      if (res.isSuccess) {

        final List<UserInterestsModel> interests = List.from(
          res.data.map((e) => UserInterestsModel.fromJson(e)),
        );

        userInterestsList.value = interests;
        // loadStates(countries.first.id);

        logger.i('Interests list loaded: ${countryList.length}');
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
        // loadStates(countries.first.id);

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

      final res = await countryStateCityRepo.getStateList(
        countryId: countryId,
      );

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

      final res = await countryStateCityRepo.getCityList(
        stateId: stateId,
      );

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