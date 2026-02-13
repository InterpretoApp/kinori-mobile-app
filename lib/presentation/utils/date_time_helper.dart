import 'package:flutter_kinori/core/constants/string_constants.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class DateTimeHelper {
  static DateTime parseUtc(dynamic value) {
    if (value is DateTime) {
      return value.isUtc ? value.toLocal() : value;
    }
    if (value is String) {
      DateTime dt = DateTime.parse(value);
      if (!value.endsWith('Z') && !value.contains('+') && !value.contains('-', 10)) {
        dt = DateTime.parse(value + 'Z');
      }
      return dt.toLocal();
    }
    throw ArgumentError('Invalid date type');
  }

  static String formatTime(dynamic value) {
    final dt = value is DateTime ? value : parseUtc(value);
    final hour = dt.hour;
    final minute = dt.minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$displayHour:$minute $period';
  }

  static String formatGroupDate(dynamic value) {
    final dt = value is DateTime ? value : parseUtc(value);
    final now = DateTime.now();

    if (_isSameDay(dt, now)) {
      return StrConst.notificationToday.tr;
    } else if (_isSameDay(dt, now.subtract(const Duration(days: 1)))) {
      return StrConst.notificationYesterday.tr;
    } else {
      return DateFormat('dd/MM/yyyy').format(dt);
    }
  }

  static String getDateSection(DateTime messageDate) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final messageDay = DateTime(messageDate.year, messageDate.month, messageDate.day);

    if (messageDay == today) {
      return StrConst.notificationToday.tr;
    } else if (messageDay == yesterday) {
      return StrConst.notificationYesterday.tr;
    } else if (now.difference(messageDay).inDays < 7) {
      return DateFormat('EEEE').format(messageDate);
    } else if (messageDay.year == now.year) {
      return DateFormat('MMM d').format(messageDate);
    } else {
      return DateFormat('MMM d, yyyy').format(messageDate);
    }
  }

  static bool shouldShowDateDivider(DateTime? previousMessageDate, DateTime currentMessageDate) {
    if (previousMessageDate == null) return true;

    final prevDay = DateTime(
      previousMessageDate.year,
      previousMessageDate.month,
      previousMessageDate.day,
    );
    final currDay = DateTime(
      currentMessageDate.year,
      currentMessageDate.month,
      currentMessageDate.day,
    );

    return prevDay != currDay;
  }

  static bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}