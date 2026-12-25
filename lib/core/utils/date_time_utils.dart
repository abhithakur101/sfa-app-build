import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DateTimeUtils {
  /// Centralized IST DateTime helper (UTC + 5:30)
  static DateTime get currentIstDateTime {
    return DateTime.now().toUtc().add(const Duration(hours: 5, minutes: 30));
  }

  /// Formats user-facing display date string to dd-MM-yyyy (e.g. 25-12-2026)
  static String formatDisplayDate(dynamic dateInput) {
    if (dateInput == null) return '';
    if (dateInput is DateTime) {
      return DateFormat('dd-MM-yyyy').format(dateInput);
    }
    final str = dateInput.toString().trim();
    if (str.isEmpty || str == 'N/A') return '';

    try {
      DateTime dt = DateTime.parse(str);
      return DateFormat('dd-MM-yyyy').format(dt);
    } catch (_) {
      // If string is already dd-MM-yyyy
      if (RegExp(r'^\d{2}-\d{2}-\d{4}$').hasMatch(str)) {
        return str;
      }
      return str;
    }
  }

  /// Formats UTC ISO timestamp to IST display timestamp dd-MM-yyyy HH:mm
  static String formatDisplayDateTime(dynamic utcIsoString) {
    if (utcIsoString == null) return '';
    final str = utcIsoString.toString().trim();
    if (str.isEmpty || str == 'N/A') return '';

    try {
      DateTime dt = DateTime.parse(str);
      if (!dt.isUtc && !str.endsWith('Z')) {
        dt = DateTime.parse('${str}Z');
      }
      final istDt = dt.toUtc().add(const Duration(hours: 5, minutes: 30));
      return DateFormat('dd-MM-yyyy HH:mm').format(istDt);
    } catch (_) {
      return str;
    }
  }

  /// Formats UTC ISO timestamp to IST display time HH:mm or hh:mm a
  static String formatDisplayTime(dynamic utcIsoString, {bool is24Hour = false}) {
    if (utcIsoString == null) return '--:--';
    final str = utcIsoString.toString().trim();
    if (str.isEmpty || str == 'N/A') return '--:--';

    try {
      DateTime dt = DateTime.parse(str);
      if (!dt.isUtc && !str.endsWith('Z')) {
        dt = DateTime.parse('${str}Z');
      }
      final istDt = dt.toUtc().add(const Duration(hours: 5, minutes: 30));
      return DateFormat(is24Hour ? 'HH:mm' : 'hh:mm a').format(istDt);
    } catch (_) {
      return str;
    }
  }

  /// Formats API request date string to yyyy-MM-dd
  static String formatApiDate(DateTime dt) {
    return DateFormat('yyyy-MM-dd').format(dt);
  }

  /// Formats TimeOfDay to HH:mm (24-hr format)
  static String formatTimeOfDay(TimeOfDay? time) {
    if (time == null) return '';
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
