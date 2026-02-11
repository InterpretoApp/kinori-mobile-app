import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class PendingMessage {
  final String id;
  final int tempMessageId;
  final Map<String, dynamic> data;
  final String? filePath;
  final int retryCount;
  final DateTime timestamp;

  PendingMessage({
    required this.id,
    required this.tempMessageId,
    required this.data,
    this.filePath,
    this.retryCount = 0,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'tempMessageId': tempMessageId,
    'data': data,
    'filePath': filePath,
    'retryCount': retryCount,
    'timestamp': timestamp.toIso8601String(),
  };

  factory PendingMessage.fromJson(Map<String, dynamic> json) => PendingMessage(
    id: json['id'],
    tempMessageId: json['tempMessageId'],
    data: Map<String, dynamic>.from(json['data']),
    filePath: json['filePath'],
    retryCount: json['retryCount'] ?? 0,
    timestamp: DateTime.parse(json['timestamp']),
  );

  PendingMessage copyWith({int? retryCount}) => PendingMessage(
    id: id,
    tempMessageId: tempMessageId,
    data: data,
    filePath: filePath,
    retryCount: retryCount ?? this.retryCount,
    timestamp: timestamp,
  );
}

class MessageQueueService {
  static MessageQueueService? _instance;
  static MessageQueueService get instance {
    _instance ??= MessageQueueService._();
    return _instance!;
  }

  MessageQueueService._();

  final List<PendingMessage> _queue = [];
  bool _isProcessing = false;
  Timer? _retryTimer;
  Function(PendingMessage)? _sendCallback;

  static const String _storageKey = 'pending_messages_queue';
  static const int _maxRetries = 5;
  static const Duration _retryInterval = Duration(seconds: 3);

  List<PendingMessage> get pendingMessages => List.from(_queue);
  bool get hasMessages => _queue.isNotEmpty;

  void initialize({required Function(PendingMessage) sendCallback}) {
    _sendCallback = sendCallback;
    _loadFromStorage();
    _startRetryTimer();
  }

  void dispose() {
    _retryTimer?.cancel();
    _retryTimer = null;
  }

  void _startRetryTimer() {
    _retryTimer?.cancel();
    _retryTimer = Timer.periodic(_retryInterval, (_) {
      if (!_isProcessing && _queue.isNotEmpty && _sendCallback != null) {
        processQueue();
      }
    });
  }

  Future<void> _loadFromStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getString(_storageKey);
      if (stored != null) {
        final List<dynamic> decoded = jsonDecode(stored);
        _queue.clear();
        _queue.addAll(decoded.map((e) => PendingMessage.fromJson(e)));
      }
    } catch (_) {}
  }

  Future<void> _saveToStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(_queue.map((e) => e.toJson()).toList());
      await prefs.setString(_storageKey, encoded);
    } catch (_) {}
  }

  String addMessage(Map<String, dynamic> data, {required int tempMessageId, String? filePath}) {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final message = PendingMessage(
      id: id,
      tempMessageId: tempMessageId,
      data: data,
      filePath: filePath,
      timestamp: DateTime.now(),
    );

    _queue.add(message);
    _saveToStorage();

    return id;
  }

  void removeMessage(String id) {
    _queue.removeWhere((msg) => msg.id == id);
    _saveToStorage();
  }

  Future<void> processQueue() async {
    if (_isProcessing || _queue.isEmpty || _sendCallback == null) return;

    _isProcessing = true;

    try {
      final messagesToProcess = List<PendingMessage>.from(_queue);

      for (final message in messagesToProcess) {
        if (message.retryCount >= _maxRetries) {
          removeMessage(message.id);
          continue;
        }

        try {
          _sendCallback!(message);
          removeMessage(message.id);
        } catch (_) {
          final index = _queue.indexWhere((m) => m.id == message.id);
          if (index != -1) {
            _queue[index] = message.copyWith(retryCount: message.retryCount + 1);
            _saveToStorage();
          }
        }

        await Future.delayed(const Duration(milliseconds: 500));
      }
    } finally {
      _isProcessing = false;
    }
  }

  void clearAll() {
    _queue.clear();
    _saveToStorage();
  }
}