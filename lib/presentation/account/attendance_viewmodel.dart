import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:flutter/foundation.dart';
import '../../data/datasource/remote/geocoding_service.dart';
import '../../data/models/attendance_response.dart';
import '../../domain/repositories/attendance_repository.dart';

// Attendance Record Data Model for New Design
class AttendanceRecord {
  final DateTime businessDateObj;
  final String status;
  final String? checkInTimeStr;
  final String? checkOutTimeStr;
  final String? checkInCapturedAtStr;
  final String? checkOutCapturedAtStr;
  final double? checkInLat;
  final double? checkInLon;
  final double? checkInAccuracy;
  final double? checkOutLat;
  final double? checkOutLon;
  final double? checkOutAccuracy;
  final bool carriedFromPrevious;
  final String? workedDurationStr;

  final String date;
  final String checkInTime;
  final String checkOutTime;
  final String duration;
  final bool isPresent;

  final RxString checkInLocation;
  final RxString checkOutLocation;
  final RxBool isExpanded;

  AttendanceRecord({
    required this.businessDateObj,
    required this.status,
    this.checkInTimeStr,
    this.checkOutTimeStr,
    this.checkInCapturedAtStr,
    this.checkOutCapturedAtStr,
    this.checkInLat,
    this.checkInLon,
    this.checkInAccuracy,
    this.checkOutLat,
    this.checkOutLon,
    this.checkOutAccuracy,
    this.carriedFromPrevious = false,
    this.workedDurationStr,
    required String checkInLocation,
    required String checkOutLocation,
    bool initiallyExpanded = false,
  })  : date = DateFormat('dd MMM yyyy').format(businessDateObj),
        checkInTime = checkInTimeStr ?? 'Not recorded',
        checkOutTime = checkOutTimeStr ?? 'Not recorded',
        duration = workedDurationStr ?? '',
        isPresent = (status.toUpperCase() == 'CHECKED_IN' ||
            status.toUpperCase() == 'CHECKED_OUT' ||
            status.toUpperCase() == 'PRESENT'),
        checkInLocation = checkInLocation.obs,
        checkOutLocation = checkOutLocation.obs,
        isExpanded = initiallyExpanded.obs;

  bool get hasLocationDetails =>
      (checkInLat != null && checkInLon != null) ||
      (checkOutLat != null && checkOutLon != null) ||
      (checkInLocation.value.isNotEmpty && checkInLocation.value != "Location not available") ||
      (checkOutLocation.value.isNotEmpty && checkOutLocation.value != "Location not available");
}

class AttendanceViewModel extends GetxController {
  final AttendanceRepository _repository;
  final GeocodingService _geocodingService = GeocodingService();

  AttendanceViewModel(this._repository);

  final attendanceRecords = <AttendanceRecord>[].obs;

  final isLoading = false.obs;
  final isPaginating = false.obs;
  final errorMessage = ''.obs;

  int _currentPage = 0;
  final int _pageSize = 20;

  final totalElements = 0.obs;
  int _totalPages = 1;

  bool get hasMoreData => _currentPage < _totalPages;

  @override
  void onInit() {
    super.onInit();
    fetchHistory();
  }

  Future<void> fetchHistory({bool isRefresh = false}) async {
    if (isRefresh) {
      _currentPage = 0;
      errorMessage.value = '';
      GeocodingService.clearCache();
    } else {
      if (!hasMoreData || isLoading.value || isPaginating.value) return;
    }

    try {
      if (_currentPage == 0) {
        isLoading.value = true;
      } else {
        isPaginating.value = true;
      }

      final response = await _repository.getHistory(_currentPage, _pageSize);

      if (response.data != null) {
        final data = response.data!;
        totalElements.value = data.totalElements;
        _totalPages = data.totalPages;

        final List<AttendanceRecord> newRecords = data.content.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          // Expand the first card initially like in the HTML design preview
          return _mapToRecord(item, initiallyExpanded: (_currentPage == 0 && index == 0));
        }).toList();

        if (_currentPage == 0) {
          attendanceRecords.assignAll(newRecords);
        } else {
          attendanceRecords.addAll(newRecords);
        }

        _currentPage++;
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint("Error fetching attendance history: $e");
      }
      if (_currentPage == 0) {
        errorMessage.value = e.toString().replaceAll('Exception: ', '');
      }
    } finally {
      isLoading.value = false;
      isPaginating.value = false;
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

  AttendanceRecord _mapToRecord(AttendanceData data, {bool initiallyExpanded = false}) {
    // 1. Business Date parsing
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

    // 2. Check-in and Check-out Times
    String? checkInTimeStr;
    DateTime? checkInDt;
    if (data.checkInLocal != null && data.checkInLocal!.trim().isNotEmpty) {
      checkInTimeStr = data.checkInLocal!.trim();
    } else if (data.checkInAt != null && data.checkInAt!.isNotEmpty) {
      try {
        checkInDt = DateTime.parse(data.checkInAt!).toLocal();
        checkInTimeStr = DateFormat('hh:mm a').format(checkInDt);
      } catch (_) {}
    }
    if (checkInDt == null && data.checkInAt != null && data.checkInAt!.isNotEmpty) {
      try {
        checkInDt = DateTime.parse(data.checkInAt!).toLocal();
      } catch (_) {}
    }

    String? checkOutTimeStr;
    DateTime? checkOutDt;
    if (data.checkOutLocal != null && data.checkOutLocal!.trim().isNotEmpty) {
      checkOutTimeStr = data.checkOutLocal!.trim();
    } else if (data.checkOutAt != null && data.checkOutAt!.isNotEmpty) {
      try {
        checkOutDt = DateTime.parse(data.checkOutAt!).toLocal();
        checkOutTimeStr = DateFormat('hh:mm a').format(checkOutDt);
      } catch (_) {}
    }
    if (checkOutDt == null && data.checkOutAt != null && data.checkOutAt!.isNotEmpty) {
      try {
        checkOutDt = DateTime.parse(data.checkOutAt!).toLocal();
      } catch (_) {}
    }

    // 3. Captured At Times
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

    // 4. Worked Duration calculation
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

    // 5. Check-In Location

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


    // 6. Check-Out Location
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
    // Fetch Check-In Address
    if (!hasCheckInAddr &&
        data.checkInLatitude != null &&
        data.checkInLongitude != null &&
        (data.checkInLatitude != 0 || data.checkInLongitude != 0)) {
      _geocodingService
          .getAddressFromCoordinates(
        data.checkInLatitude!,
        data.checkInLongitude!,
      )
          .then((address) {
        record.checkInLocation.value = address;
      }).catchError((error) {
        if (kDebugMode) {
          debugPrint("Check-in geocoding failed: $error");
        }
        record.checkInLocation.value = "Location details unavailable";
      });
    }

    // Fetch Check-In Address


// Fetch Check-Out Address
    if (!hasCheckOutAddr &&
        data.checkOutLatitude != null &&
        data.checkOutLongitude != null &&
        (data.checkOutLatitude != 0 || data.checkOutLongitude != 0)) {
      _geocodingService
          .getAddressFromCoordinates(
        data.checkOutLatitude!,
        data.checkOutLongitude!,
      )
          .then((address) {
        record.checkOutLocation.value = address;
      }).catchError((error) {
        if (kDebugMode) {
          debugPrint("Check-out geocoding failed: $error");
        }
        record.checkOutLocation.value = "Location details unavailable";
      });
    }

    return record;
  }
}
