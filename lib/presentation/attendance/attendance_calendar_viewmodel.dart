import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../../data/models/attendance_calendar_response.dart';
import '../../data/models/day_status_response.dart';
import '../../data/models/attendance_response.dart';
import '../../data/datasource/remote/geocoding_service.dart';
import '../account/attendance_viewmodel.dart';

class AttendanceCalendarViewModel extends GetxController {
  final AttendanceRepository _repository;
  final GeocodingService _geocodingService = GeocodingService();

  AttendanceCalendarViewModel(this._repository);

  final isLoading = false.obs;
  final isHistoryLoading = false.obs;
  final isDayStatusLoading = false.obs;
  final errorMessage = ''.obs;
  final dayStatusError = ''.obs;
  final currentMonth = DateTime.now().obs;
  final selectedDate = DateTime.now().obs;

  final totals = AttendanceCalendarTotals().obs;
  final Map<String, AttendanceCalendarDay> calendarRecords = {};
  
  // Selected Date Day Status
  final selectedDayStatus = Rxn<DayStatusData>();

  // Recent History mapped to new AttendanceRecord model
  final RxList<AttendanceRecord> recentHistoryList = <AttendanceRecord>[].obs;
  final recentHistoryCount = 0.obs;

  String get attendancePercentage {
    final t = totals.value;
    if (t.attendancePercentage != null && t.attendancePercentage!.isNotEmpty) {
      return t.attendancePercentage!;
    }
    final totalDays = t.present + t.absent + t.approvedLeaves + t.late + t.halfDay;
    if (totalDays == 0) return '0%';
    final pct = ((t.present + t.late) / totalDays * 100).round();
    return '$pct%';
  }

  @override
  void onInit() {
    super.onInit();
    fetchMonthlyAttendance();
    fetchRecentHistory();
    fetchDayStatus(DateFormat('yyyy-MM-dd').format(selectedDate.value));
  }

  void previousMonth() {
    if (isLoading.value) return;
    currentMonth.value = DateTime(currentMonth.value.year, currentMonth.value.month - 1);
    fetchMonthlyAttendance();
  }

  void nextMonth() {
    if (isLoading.value) return;
    currentMonth.value = DateTime(currentMonth.value.year, currentMonth.value.month + 1);
    fetchMonthlyAttendance();
  }

  void selectDate(DateTime date) {
    selectedDate.value = date;
    fetchDayStatus(DateFormat('yyyy-MM-dd').format(date));
  }

  Future<void> fetchMonthlyAttendance() async {
    isLoading.value = true;
    errorMessage.value = '';

    final monthStr = DateFormat('yyyy-MM').format(currentMonth.value);
    try {
      final response = await _repository.getAttendanceCalendar(monthStr);
      if (response.success && response.data != null) {
        totals.value = response.data!.totals;
        calendarRecords.clear();

        for (var day in response.data!.days) {
          if (day.date.isNotEmpty) {
            try {
              final parsedDate = DateTime.parse(day.date);
              final dateKey = DateFormat('yyyy-MM-dd').format(parsedDate);
              calendarRecords[dateKey] = day;
            } catch (_) {
              calendarRecords[day.date] = day;
            }
          }
        }
      } else {
        errorMessage.value = response.message.isNotEmpty
            ? response.message
            : 'Failed to fetch attendance calendar';
      }
    } catch (e) {
      errorMessage.value = e.toString().replaceAll('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchDayStatus(String dateStr) async {
    isDayStatusLoading.value = true;
    dayStatusError.value = '';
    try {
      final response = await _repository.getDayStatus(dateStr);
      if (response.success && response.data != null) {
        selectedDayStatus.value = response.data;
      } else {
        selectedDayStatus.value = null;
        dayStatusError.value = response.message.isNotEmpty
            ? response.message
            : 'No attendance records found for $dateStr';
      }
    } catch (e) {
      selectedDayStatus.value = null;
      dayStatusError.value = e.toString().replaceAll('Exception: ', '');
    } finally {
      isDayStatusLoading.value = false;
    }
  }

  Future<void> fetchRecentHistory() async {
    isHistoryLoading.value = true;
    try {
      final response = await _repository.getHistory(0, 100);
      debugPrint("=== RECENT HISTORY VIEWMODEL DATA ===");
      debugPrint("Success: ${response.success}");
      debugPrint("Total Elements: ${response.data?.totalElements}");

      if (response.success && response.data != null) {
        final mappedList = response.data!.content.asMap().entries.map((entry) {
          final idx = entry.key;
          final item = entry.value;
          return _mapAttendanceDataToRecord(item, initiallyExpanded: (idx == 0));
        }).toList();

        recentHistoryList.assignAll(mappedList);
        recentHistoryCount.value = mappedList.length;
      }
    } catch (e, s) {
      debugPrint("=== RECENT HISTORY FETCH ERROR ===");
      debugPrint("Error: $e");
      debugPrint("Stack: $s");
    } finally {
      isHistoryLoading.value = false;
    }
  }

  bool _isCoordinateString(String input) {
    final trimmed = input.trim().toLowerCase();
    if (trimmed.contains('lat') || trimmed.contains('lng') || trimmed.contains('gps')) {
      return true;
    }
    final coordRegex = RegExp(
        r'^[-+]?([1-8]?\d(\.\d+)?|90(\.0+)?),\s*[-+]?(180(\.0+)?|((1[0-7]\d)|([1-9]?\d))(\.\d+)?)$');
    return coordRegex.hasMatch(input.trim());
  }

  AttendanceRecord _mapAttendanceDataToRecord(AttendanceData data, {bool initiallyExpanded = false}) {
    DateTime bDate = DateTime.now();
    if (data.businessDate.isNotEmpty) {
      try {
        bDate = DateTime.parse(data.businessDate);
      } catch (_) {}
    } else if (data.checkInAt != null) {
      try {
        bDate = DateTime.parse(data.checkInAt!).toLocal();
      } catch (_) {}
    }

    String? checkInTimeStr;
    DateTime? checkInDt;
    if (data.checkInAt != null && data.checkInAt!.isNotEmpty) {
      try {
        checkInDt = DateTime.parse(data.checkInAt!).toLocal();
        checkInTimeStr = DateFormat('hh:mm a').format(checkInDt);
      } catch (_) {}
    }

    String? checkOutTimeStr;
    DateTime? checkOutDt;
    if (data.checkOutAt != null && data.checkOutAt!.isNotEmpty) {
      try {
        checkOutDt = DateTime.parse(data.checkOutAt!).toLocal();
        checkOutTimeStr = DateFormat('hh:mm a').format(checkOutDt);
      } catch (_) {}
    }

    String? checkInCapturedAtStr;
    if (data.checkInLocationCapturedAt != null && data.checkInLocationCapturedAt!.isNotEmpty) {
      try {
        final dt = DateTime.parse(data.checkInLocationCapturedAt!).toLocal();
        checkInCapturedAtStr = DateFormat('hh:mm a').format(dt);
      } catch (_) {}
    }
    checkInCapturedAtStr ??= checkInTimeStr;

    String? checkOutCapturedAtStr;
    if (data.checkOutLocationCapturedAt != null && data.checkOutLocationCapturedAt!.isNotEmpty) {
      try {
        final dt = DateTime.parse(data.checkOutLocationCapturedAt!).toLocal();
        checkOutCapturedAtStr = DateFormat('hh:mm a').format(dt);
      } catch (_) {}
    }
    checkOutCapturedAtStr ??= checkOutTimeStr;

    String? workedDurationStr;
    if (checkInDt != null && checkOutDt != null) {
      final diffMinutes = checkOutDt.difference(checkInDt).inMinutes;
      if (diffMinutes >= 0 && diffMinutes < 1440) {
        if (diffMinutes < 1) {
          workedDurationStr = '<1m';
        } else {
          final hours = diffMinutes ~/ 60;
          final mins = diffMinutes % 60;
          if (hours > 0 && mins > 0) {
            workedDurationStr = '${hours}h ${mins}m';
          } else if (hours > 0) {
            workedDurationStr = '${hours}h';
          } else {
            workedDurationStr = '${mins}m';
          }
        }
      }
    }

    // Check-In Location
    final bool hasCheckInAddr = data.checkInAddress != null &&
        data.checkInAddress!.trim().isNotEmpty &&
        !_isCoordinateString(data.checkInAddress!);

    String checkInLoc;
    if (hasCheckInAddr) {
      checkInLoc = data.checkInAddress!.trim();
    } else if (data.checkInLatitude != null &&
        data.checkInLongitude != null &&
        (data.checkInLatitude != 0 || data.checkInLongitude != 0)) {
      checkInLoc = "Fetching address...";
    } else {
      checkInLoc = "Location not available";
    }

    // Check-Out Location
    final bool hasCheckOutAddr = data.checkOutAddress != null &&
        data.checkOutAddress!.trim().isNotEmpty &&
        !_isCoordinateString(data.checkOutAddress!);

    String checkOutLoc;
    if (hasCheckOutAddr) {
      checkOutLoc = data.checkOutAddress!.trim();
    } else if (data.checkOutLatitude != null &&
        data.checkOutLongitude != null &&
        (data.checkOutLatitude != 0 || data.checkOutLongitude != 0)) {
      checkOutLoc = "Fetching address...";
    } else {
      checkOutLoc = "Location not available";
    }

    final record = AttendanceRecord(
      businessDateObj: bDate,
      status: data.status,
      checkInTimeStr: checkInTimeStr,
      checkOutTimeStr: checkOutTimeStr,
      checkInCapturedAtStr: checkInCapturedAtStr,
      checkOutCapturedAtStr: checkOutCapturedAtStr,
      checkInLat: data.checkInLatitude,
      checkInLon: data.checkInLongitude,
      checkInAccuracy: data.checkInAccuracyMeters,
      checkOutLat: data.checkOutLatitude,
      checkOutLon: data.checkOutLongitude,
      checkOutAccuracy: data.checkOutAccuracyMeters,
      carriedFromPrevious: data.carriedFromPreviousBusinessDate,
      workedDurationStr: workedDurationStr,
      checkInLocation: checkInLoc,
      checkOutLocation: checkOutLoc,
      initiallyExpanded: initiallyExpanded,
    );

    // Perform background reverse geocoding if readable address is missing
    if (!hasCheckInAddr &&
        data.checkInLatitude != null &&
        data.checkInLongitude != null &&
        (data.checkInLatitude != 0 || data.checkInLongitude != 0) &&
        record.checkInLocation.value == "Fetching address...") {
      _geocodingService.getAddressFromCoordinates(
        data.checkInLatitude!,
        data.checkInLongitude!,
      ).then((address) {
        record.checkInLocation.value = address.isNotEmpty
            ? address
            : "Location details unavailable";
      }).catchError((error) {
        if (kDebugMode) {
          debugPrint("Check-in reverse geocoding failed: $error");
        }
        record.checkInLocation.value = "Location details unavailable";
      });
    }

    if (!hasCheckOutAddr &&
        data.checkOutLatitude != null &&
        data.checkOutLongitude != null &&
        (data.checkOutLatitude != 0 || data.checkOutLongitude != 0) &&
        record.checkOutLocation.value == "Fetching address...") {
      _geocodingService
          .getAddressFromCoordinates(
        data.checkOutLatitude!,
        data.checkOutLongitude!,
      )
          .then((address) {
        record.checkOutLocation.value = address.isNotEmpty
            ? address
            : "Location details unavailable";
      }).catchError((error) {
        if (kDebugMode) {
          debugPrint("Check-out reverse geocoding failed: $error");
        }
        record.checkOutLocation.value = "Location details unavailable";
      });
    }

    return record;
  }

  AttendanceCalendarDay? getCalendarDayForDate(DateTime date) {
    final dateKey = DateFormat('yyyy-MM-dd').format(date);
    return calendarRecords[dateKey];
  }
}
