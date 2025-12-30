import 'package:flutter_kinori/core/services/prefs_service.dart';
import 'package:flutter_kinori/core/utils/logger.dart';

enum Flavour { dev, prod }

final flavors = _AppFlavour();

class _AppFlavour {
  static final _AppFlavour _instance = _AppFlavour._internal();
  factory _AppFlavour() => _instance;

  _AppFlavour._internal();

  static Flavour _flavour = Flavour.dev;

  /// Configuration for each flavor
  static const Map<Flavour, Map<String, dynamic>> _flavourConfig = {
    Flavour.dev: {
      'title': 'Kinori Dev',
      'apiBaseUrl': 'https://dev.api.megalopolist.com',
      'isDebug': true,
      'logLevel': 'verbose',
    },
    Flavour.prod: {
      'title': 'Kinori',
      'apiBaseUrl': 'https://api.megalopolist.com',
      'isDebug': false,
      'logLevel': 'error',
    },
  };

  /// Initializes the flavor from stored preferences or default
  Future<void> initialize() async {
    try {
      final storedFlavour = await prefs.getValue<String>(key: 'flavor');
      if (storedFlavour != null) {
        _flavour = Flavour.values.firstWhere(
              (f) => f.name == storedFlavour,
          orElse: () => Flavour.dev,
        );
      }
      logger.i('AppFlavour initialized with flavour: ${_flavour.name}');
    } catch (e, stackTrace) {
      logger.e('Failed to initialize AppFlavour: $e', stackTrace);
      _flavour = Flavour.dev;
    }
  }

  /// Sets the app flavor and persists it
  Future<void> setFlavour(Flavour newFlavour) async {
    try {
      _flavour = newFlavour;
      await prefs.setValue(key: 'app_flavour', value: newFlavour.name);
      logger.i('Flavour changed to: ${newFlavour.name}');
    } catch (e, stackTrace) {
      logger.e('Failed to set flavour: $e', stackTrace);
      rethrow;
    }
  }

  /// Gets the current flavor
  Flavour get flavour => _flavour;

  /// Checks if the current flavor is development
  bool get isDev => _flavour == Flavour.dev;

  /// Checks if the current flavor is production
  bool get isProd => _flavour == Flavour.prod;

  /// Gets the app title for the current flavor
  String get title => _flavourConfig[_flavour]!['title'] as String;

  /// Gets the API base URL for the current flavor
  String get apiBaseUrl => _flavourConfig[_flavour]!['apiBaseUrl'] as String;

  /// Checks if debug mode is enabled for the current flavor
  bool get isDebug => _flavourConfig[_flavour]!['isDebug'] as bool;

  /// Gets the log level for the current flavor
  String get logLevel => _flavourConfig[_flavour]!['logLevel'] as String;

  /// Gets all configuration for the current flavor
  Map<String, dynamic> get config => _flavourConfig[_flavour]!;

  /// Resets to default flavor
  Future<void> resetToDefault() async {
    try {
      await setFlavour(Flavour.dev);
      logger.i('Flavour reset to default: ${Flavour.dev.name}');
    } catch (e, stackTrace) {
      logger.e('Failed to reset flavour: $e', stackTrace);
      rethrow;
    }
  }

  /// Checks if a flavor is supported
  bool isFlavourSupported(Flavour flavour) {
    final isSupported = _flavourConfig.containsKey(flavour);
    logger.d('Checking if flavour is supported: ${flavour.name} -> $isSupported');
    return isSupported;
  }
}