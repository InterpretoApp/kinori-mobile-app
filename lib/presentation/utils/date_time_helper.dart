import 'package:flutter_kinori/core/constants/string_constants.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class DateTimeHelper {
  static DateTime parseUtc(String utcDate) {
    return DateTime.parse(utcDate).toLocal();
  }

  static String formatTime(String utcDate) {
    final dt = parseUtc(utcDate);
    return DateFormat('hh:mm a').format(dt).toLowerCase();
  }

  static String formatGroupDate(String utcDate) {
    final dt = parseUtc(utcDate);
    final now = DateTime.now();

    if (_isSameDay(dt, now)) {
      return StrConst.notificationToday.tr;
    } else if (_isSameDay(dt, now.subtract(const Duration(days: 1)))) {
      return StrConst.notificationYesterday.tr;
    } else {
      return DateFormat('dd/MM/yyyy').format(dt);
    }
  }

  static bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
