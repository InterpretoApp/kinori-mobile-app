import 'dart:async';
import 'dart:developer' as developer;
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import 'package:stack_trace/stack_trace.dart';

// Global logger instance
final logger = _AdvancedLogger();

/// Advanced logger with file storage, colors, icons, and line numbers
class _AdvancedLogger {
  static final _AdvancedLogger _instance = _AdvancedLogger._internal();
  static const int _maxLogFileSize = 1024 * 1024 * 5; // 5MB
  static const int _maxLogFiles = 3;
  static const String _logFileName = 'app_logs.log';

  late Logger _logger;
  late File _logFile;
  bool _initialized = false;
  final _logQueue = <String>[];
  bool _isWriting = false;
  String? _logFilePath;

  factory _AdvancedLogger() => _instance;

  _AdvancedLogger._internal();

  Future<void> init() async {
    if (_initialized) return;

    try {
      _logger = Logger(
        printer: _CustomLogPrinter(
          colors: true,
          printEmojis: true,
          printTime: true,
        ),
        output: MultiOutput([ConsoleOutput(), FileOutput()]),
        filter: ProductionFilter(),
      );

      final directory = await getApplicationDocumentsDirectory();
      _logFile = File('${directory.path}/$_logFileName');
      _logFilePath = _logFile.path;

      debugPrint('Logger initialized. Log file path: $_logFilePath');

      if (!await _logFile.exists()) {
        await _logFile.create(recursive: true);
        debugPrint('Created new log file at $_logFilePath');
      } else if (await _logFile.length() > _maxLogFileSize) {
        await _rotateLogs(directory);
      }

      _initialized = true;
    } catch (e, s) {
      developer.log('Logger initialization failed', error: e, stackTrace: s);
      rethrow;
    }
  }

  Future<void> _rotateLogs(Directory directory) async {
    try {
      // Delete oldest log if exists
      final oldestLog = File('${directory.path}/$_logFileName.${_maxLogFiles - 1}');
      if (await oldestLog.exists()) {
        await oldestLog.delete();
      }

      // Shift existing logs
      for (var i = _maxLogFiles - 2; i >= 0; i--) {
        final oldName = i == 0 ? _logFileName : '$_logFileName.$i';
        final oldFile = File('${directory.path}/$oldName');
        if (await oldFile.exists()) {
          await oldFile.rename('${directory.path}/$_logFileName.${i + 1}');
        }
      }

      // Create new log file
      await _logFile.rename('${directory.path}/$_logFileName.1');
      _logFile = File('${directory.path}/$_logFileName');
      await _logFile.create();
      debugPrint('Rotated log files. New log file created at ${_logFile.path}');
    } catch (e, s) {
      developer.log('Log rotation failed', error: e, stackTrace: s);
    }
  }

  Future<void> _writeToFile(String message) async {
    if (!_initialized || message.isEmpty) return;

    _logQueue.add(message);

    if (_isWriting) return;
    _isWriting = true;

    try {
      while (_logQueue.isNotEmpty) {
        final msg = _logQueue.removeAt(0);
        try {
          if (!await _logFile.exists()) {
            await _logFile.create(recursive: true);
          }
          await _logFile.writeAsString('$msg\n', mode: FileMode.append, flush: true);
        } catch (e, s) {
          developer.log('Failed to write log', error: e, stackTrace: s);
          break;
        }
      }
    } finally {
      _isWriting = false;
    }
  }

  String _formatMessage(LogEvent event, [StackTrace? stackTrace]) {
    final time = DateFormat('yyyy-MM-dd HH:mm:ss.SSS').format(DateTime.now());
    final level = event.level.name.toUpperCase();
    final message = event.message.toString();

    String sourceInfo = '';
    if (stackTrace != null) {
      try {
        final trace = Trace.from(stackTrace);
        final frame = trace.frames.firstWhere(
              (f) => !f.uri.toString().contains('logger.dart') &&
              f.uri.pathSegments.last.contains('.dart'),
          orElse: () => trace.frames.first,
        );
        sourceInfo = ' [${frame.uri.pathSegments.last}:${frame.line}]';
      } catch (e) {
        sourceInfo = ' [source:unknown]';
      }
    }

    String errorInfo = '';
    if (event.error != null) {
      errorInfo = ' | Error: ${event.error}';
      if (kDebugMode && event.error is Error) {
        errorInfo += '\n${(event.error as Error).stackTrace}';
      }
    }

    return '[$time] [$level]$sourceInfo $message$errorInfo';
  }

  // Log methods with improved stack trace handling
  void t(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    _log(Level.trace, message, error, stackTrace ?? StackTrace.current);
  }

  void d(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    _log(Level.debug, message, error, stackTrace ?? StackTrace.current);
  }

  void i(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    _log(Level.info, message, error, stackTrace ?? StackTrace.current);
  }

  void w(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    _log(Level.warning, message, error, stackTrace ?? StackTrace.current);
  }

  void e(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    _log(Level.error, message, error, stackTrace ?? StackTrace.current);
  }

  void f(dynamic message, [dynamic error, StackTrace? stackTrace]) {
    _log(Level.fatal, message, error, stackTrace ?? StackTrace.current);
  }

  void _log(Level level, dynamic message, dynamic error, StackTrace stackTrace) {
    if (!_initialized) return;

    final event = LogEvent(level, message, error: error, stackTrace: stackTrace);
    final formatted = _formatMessage(event, stackTrace);

    switch (level) {
      case Level.trace: _logger.t(formatted); break;
      case Level.debug: _logger.d(formatted); break;
      case Level.info: _logger.i(formatted); break;
      case Level.warning: _logger.w(formatted); break;
      case Level.error: _logger.e(formatted); break;
      case Level.fatal: _logger.f(formatted); break;
      default:
    }

    _writeToFile(formatted);
  }

  Future<List<String>> getLogs() async {
    if (!_initialized) return [];

    try {
      if (await _logFile.exists()) {
        final content = await _logFile.readAsString();
        return content.split('\n').where((line) => line.isNotEmpty).toList();
      }
    } catch (e, s) {
      developer.log('Failed to read logs', error: e, stackTrace: s);
    }
    return [];
  }

  Future<void> clearLogs() async {
    if (!_initialized) return;

    try {
      if (await _logFile.exists()) {
        await _logFile.writeAsString('');
        debugPrint('Cleared all logs at $_logFilePath');
      }
    } catch (e, s) {
      developer.log('Failed to clear logs', error: e, stackTrace: s);
    }
  }

  String? get logFilePath => _logFilePath;
}

/// Custom log printer with emojis and colors
class _CustomLogPrinter extends LogPrinter {
  final bool colors;
  final bool printEmojis;
  final bool printTime;

  static final levelColors = {
    Level.trace: AnsiColor.fg(240),
    Level.debug: AnsiColor.fg(36),
    Level.info: AnsiColor.fg(34),
    Level.warning: AnsiColor.fg(226),
    Level.error: AnsiColor.fg(196),
    Level.fatal: AnsiColor.fg(201),
  };

  static const levelEmojis = {
    Level.trace: '🔍',
    Level.debug: '🐛',
    Level.info: '💡',
    Level.warning: '⚠️',
    Level.error: '❌',
    Level.fatal: '💀',
  };

  _CustomLogPrinter({
    this.colors = true,
    this.printEmojis = true,
    this.printTime = true,
  });

  @override
  List<String> log(LogEvent event) {
    final color = colors ? levelColors[event.level] : null;
    final emoji = printEmojis ? levelEmojis[event.level] : '';
    final time = printTime ? DateFormat('HH:mm:ss.SSS').format(DateTime.now()) : '';

    var message = event.message.toString();
    if (event.error != null) {
      message += ' Error: ${event.error}';
    }

    final buffer = StringBuffer();
    if (time.isNotEmpty) buffer.write('[$time] ');
    if (emoji!.isNotEmpty) buffer.write('$emoji ');
    buffer.write('${event.level.name.toUpperCase()}: $message');

    if (event.stackTrace != null) {
      buffer.write('\n${event.stackTrace}');
    }

    final formatted = buffer.toString();
    return [color != null ? color(formatted) : formatted];
  }
}

/// File output for logger
class FileOutput extends LogOutput {
  @override
  void output(OutputEvent event) {
    _AdvancedLogger()._writeToFile(event.lines.join('\n'));
  }
}

/// Initialize logger at app startup
Future<void> initLogger() async {
  await logger.init();
}