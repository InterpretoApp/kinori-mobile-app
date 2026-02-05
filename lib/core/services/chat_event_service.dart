import 'package:get/get.dart';
import 'dart:async';

class ChatEventService extends GetxService {
  Timer? _refreshTimer;
  final Set<String> _processedEvents = {};

  static ChatEventService get instance => Get.find<ChatEventService>();

  bool shouldProcessEvent(String eventKey) {
    if (_processedEvents.contains(eventKey)) {
      return false;
    }

    _processedEvents.add(eventKey);

    Future.delayed(const Duration(seconds: 5), () {
      _processedEvents.remove(eventKey);
    });

    return true;
  }

  void clearEvent(String eventKey) {
    _processedEvents.remove(eventKey);
  }

  void clearMessageEvents(int roomId, int messageId) {
    _processedEvents.removeWhere((key) =>
        key.contains('$roomId-$messageId')
    );
  }

  void scheduleRefresh(Function refreshCallback) {
    _refreshTimer?.cancel();
    _refreshTimer = Timer(const Duration(milliseconds: 200), () {
      refreshCallback();
    });
  }

  @override
  void onClose() {
    _refreshTimer?.cancel();
    _processedEvents.clear();
    super.onClose();
  }
}