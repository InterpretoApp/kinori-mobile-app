import 'dart:convert';

import 'package:get_storage/get_storage.dart';
import 'package:flutter_kinori/core/utils/logger.dart';

import '../../data/models/user_model.dart';

final prefs = _PrefService();

class _PrefService {
  static final _PrefService _instance = _PrefService._internal();
  factory _PrefService() => _instance;

  _PrefService._internal();

  late final GetStorage _storage;

  /// Initializes the storage
  Future<void> initialize() async {
    try {
      await GetStorage.init();
      _storage = GetStorage();
      logger.i('PrefService initialized successfully');
    } catch (e, stackTrace) {
      logger.e('Failed to initialize PrefService: $e',  stackTrace);
      rethrow;
    }
  }

  /// Retrieves a value from storage with type casting
  T? getValue<T>({required String key, T? defaultValue}) {
    try {
      final value = _storage.read(key);
      if (value == null) {
        logger.d('No value found for key: $key, returning default: $defaultValue');
        return defaultValue;
      }
      if (value is T) {
        return value;
      }
      logger.w('Type mismatch for key: $key, expected $T, got ${value.runtimeType}');
      return defaultValue;
    } catch (e, stackTrace) {
      logger.e('Error reading value for key: $key, error: $e',  stackTrace);
      return defaultValue;
    }
  }

  /// Stores a value in storage
  Future<void> setValue<T>({required String key, required T value}) async {
    try {
      await _storage.write(key, value);
      await _storage.save();
      logger.d('Stored value for key: $key, value: $value');
    } catch (e, stackTrace) {
      logger.e('Error storing value for key: $key, error: $e',  stackTrace);
      rethrow;
    }
  }

  /// Removes a value from storage
  Future<void> removeValue(String key) async {
    try {
      await _storage.remove(key);
      logger.d('Removed value for key: $key');
    } catch (e, stackTrace) {
      logger.e('Error removing value for key: $key, error: $e',  stackTrace);
      rethrow;
    }
  }

  /// Clears all stored values
  Future<void> clearAll() async {
    try {
      await _storage.erase();
      logger.i('All preferences cleared');
    } catch (e, stackTrace) {
      logger.e('Error clearing preferences: $e',  stackTrace);
      rethrow;
    }
  }

  /// Checks if a key exists in storage
  bool hasKey(String key) {
    try {
      final hasValue = _storage.hasData(key);
      logger.d('Checked key: $key, exists: $hasValue');
      return hasValue;
    } catch (e, stackTrace) {
      logger.e('Error checking key: $key, error: $e',  stackTrace);
      return false;
    }
  }

  /// Retrieves all stored keys
  List<String> getAllKeys() {
    try {
      final keys = _storage.getKeys().toList();
      logger.d('Retrieved all keys: $keys');
      return keys.cast<String>();
    } catch (e, stackTrace) {
      logger.e('Error retrieving keys: $e',  stackTrace);
      return [];
    }
  }

  /// Listens to changes for a specific key
  void listenToKey(String key, Function(dynamic) callback) {
    try {
      _storage.listenKey(key, callback);
      logger.d('Started listening to key: $key');
    } catch (e, stackTrace) {
      logger.e('Error setting up listener for key: $key, error: $e',  stackTrace);
    }
  }

  /// Removes user data
  Future<void> removeUser() async {
    await removeValue(PrefKeys.user);
  }

  /// Saves user data
  Future<void> saveUser(UserModel user) async {
    await setValue(key: PrefKeys.user, value: jsonEncode(user.toJson()));
  }

  /// Fetches user data
  Future<UserModel> fetchUser() async {
    final foo = getValue<String>(key: PrefKeys.user);
    logger.f('USER -> $foo');
    if (foo != null) {
      final user = jsonDecode(foo);
      return UserModel.fromJson(user);
    }
    return UserModel();
  }

  /// Checks or sets first start status
  Future<bool> isFirstStart([bool? value]) async {
    if (value != null) {
      await setValue(key: PrefKeys.isFirstStart, value: value);
      return true;
    }
    return getValue(key: PrefKeys.isFirstStart)?? true;
  }

  ///set theme mode
  Future<void> setThemeMode(bool isDarkMode) async {
    await setValue<bool>(key: PrefKeys.isDarkMode, value: isDarkMode);
    logger.w('set theme mode to dark: $isDarkMode');
  }

  ///get theme mode
  bool getThemeMode() {
    logger.w('get theme mode: ');
    return getValue<bool>(key: PrefKeys.isDarkMode, defaultValue: false) ?? false;
  }

}

class PrefKeys {
  static const String isFirstStart = 'is_first_start';
  static const String profileSetupCompleted = 'profile_setup_completed';
  static const String isDarkMode = 'is_dark_mode';
  static const String user = 'user';

}

