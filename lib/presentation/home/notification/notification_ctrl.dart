import 'package:get/get.dart';

import '../../utils/date_time_helper.dart';

class NotificationCtrl extends GetxController {
  final notifications = [
    {
      'title': 'Origin Match Found',
      'body': 'Someone from your hometown is nearby. Say hi and start your Kin-connection.',
      'created_at': '2026-01-13 18:55:55',
    },
    {
      'title': 'New Group Suggestion',
      'body': 'We found a community that matches your origin. Join and meet people from your roots.',
      'created_at': '2026-01-12 04:00:00',
    },
    {
      'title': 'Nearby Kin Detected',
      'body': 'A user from your origin is within your selected radius.',
      'created_at': '2025-11-05 07:55:55',
    },
  ];

  Map<String, List<Map<String, dynamic>>> groupedNotifications() {
    final Map<String, List<Map<String, dynamic>>> grouped = {};

    for (final n in notifications) {
      final group =
      DateTimeHelper.formatGroupDate(n['created_at'] as String);

      grouped.putIfAbsent(group, () => []);
      grouped[group]!.add(n);
    }
    return grouped;
  }
}
