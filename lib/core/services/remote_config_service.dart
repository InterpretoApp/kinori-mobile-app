// lib/services/remote_config_service.dart




import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:package_info_plus/package_info_plus.dart';

final RemoteConfigService remoteConfigService = RemoteConfigService.instance;


class RemoteConfigService {
  // Singleton pattern
  static final RemoteConfigService instance = RemoteConfigService._internal();
  factory RemoteConfigService() => instance;
  RemoteConfigService._internal();

  final FirebaseRemoteConfig _remoteConfig = FirebaseRemoteConfig.instance;

  // Default values if remote config fails to fetch
  static const Map<String, dynamic> _defaultValues = {
    'latest_version': '1.0.0',
    'minimum_version': '1.0.0',
  };

  Future<void> initialize() async {
    try {
      print(':::::::::Remote Config Initialize::::::::::');

      // Set config settings
      await _remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          minimumFetchInterval: const Duration(minutes: 1), // Change to minutes: 1 for testing
        ),
      );

      // Set default values
      await _remoteConfig.setDefaults(_defaultValues);

      // Fetch and activate
      await _remoteConfig.fetchAndActivate();

      print('Remote Config initialized successfully');
      print('Latest Version: $latestVersion');
      print('Minimum Version: $minimumVersion');
    } catch (e) {
      print('Error initializing Remote Config: $e');
    }
  }

  // Get latest version
  String get latestVersion {
    return _remoteConfig.getString('latest_version');
  }

  // Get minimum supported version
  String get minimumVersion {
    return _remoteConfig.getString('minimum_version');
  }

  // Check if update is available
  Future<UpdateStatus> checkForUpdate() async {
    try {
      PackageInfo packageInfo = await PackageInfo.fromPlatform();
      String currentVersion = packageInfo.version;

      // Refresh remote config
      await _remoteConfig.fetchAndActivate();

      String latestVer = latestVersion;
      String minVer = minimumVersion;

      print('Checking update: Current=$currentVersion, Latest=$latestVer, Min=$minVer');

      // Compare versions
      if (_isVersionLower(currentVersion, minVer)) {
        return UpdateStatus.forceUpdate;
      } else if (_isVersionLower(currentVersion, latestVer)) {
        return UpdateStatus.updateAvailable;
      } else {
        return UpdateStatus.upToDate;
      }
    } catch (e) {
      print('Error checking for update: $e');
      return UpdateStatus.upToDate;
    }
  }

  // Compare version strings (simple comparison)
  bool _isVersionLower(String current, String compare) {
    try {
      List<int> currentParts = current.split('.').map(int.parse).toList();
      List<int> compareParts = compare.split('.').map(int.parse).toList();

      for (int i = 0; i < 3; i++) {
        if (i >= currentParts.length) currentParts.add(0);
        if (i >= compareParts.length) compareParts.add(0);

        if (currentParts[i] < compareParts[i]) return true;
        if (currentParts[i] > compareParts[i]) return false;
      }
      return false;
    } catch (e) {
      print('Version comparison error: $e');
      return false;
    }
  }
}

enum UpdateStatus {
  upToDate,
  updateAvailable,
  forceUpdate,
}