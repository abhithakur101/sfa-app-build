import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../../data/models/attendance_correction_models.dart';
import '../../routes/route_names.dart';

class ApplyRegularizationViewModel extends GetxController {
  final AttendanceRepository _repository;

  ApplyRegularizationViewModel(this._repository);

  final selectedBusinessDate = DateTime.now().obs;
  final date = ''.obs;
  final attendanceUuid = RxnString();

  final reason = 'Forgot to check out'.obs;
  final reasonsList = [
    'Forgot to check out',
    'Forgot to check in',
    'Missed checkout',
    'Missed check-in',
    'System error',
    'Other'
  ];

  final correctLogin = ''.obs;
  final correctLogout = ''.obs;
  final note = ''.obs;

  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    selectedBusinessDate.value = DateTime.now();
    date.value = DateFormat('dd MMM yyyy').format(selectedBusinessDate.value);

    final args = Get.arguments;
    if (args != null) {
      if (args is Map<String, dynamic> || args is Map) {
        final rawDate = args['date']?.toString();
        if (rawDate != null && rawDate.isNotEmpty) {
          try {
            selectedBusinessDate.value = DateTime.parse(rawDate);
            date.value = DateFormat('dd MMM yyyy').format(selectedBusinessDate.value);
          } catch (_) {
            date.value = rawDate;
          }
        }
        if (args['attendanceUuid'] != null) {
          attendanceUuid.value = args['attendanceUuid'].toString();
        }
        if (args['checkInAt'] != null && args['checkInAt'].toString().isNotEmpty) {
          try {
            final dt = DateTime.parse(args['checkInAt'].toString()).toLocal();
            correctLogin.value = DateFormat('hh:mm a').format(dt);
          } catch (_) {}
        }
        if (args['checkOutAt'] != null && args['checkOutAt'].toString().isNotEmpty) {
          try {
            final dt = DateTime.parse(args['checkOutAt'].toString()).toLocal();
            correctLogout.value = DateFormat('hh:mm a').format(dt);
          } catch (_) {}
        }
      } else if (args is String) {
        try {
          selectedBusinessDate.value = DateTime.parse(args);
          date.value = DateFormat('dd MMM yyyy').format(selectedBusinessDate.value);
        } catch (_) {
          date.value = args;
        }
      }
    }
  }

  Future<void> selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedBusinessDate.value,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      selectedBusinessDate.value = picked;
      date.value = DateFormat('dd MMM yyyy').format(picked);
    }
  }

  Future<void> selectLoginTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null && context.mounted) {
      correctLogin.value = picked.format(context);
    }
  }

  Future<void> selectLogoutTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null && context.mounted) {
      correctLogout.value = picked.format(context);
    }
  }

  String? _formatIsoDateTimeWithOffset(DateTime dateObj, String timeStr) {
    if (timeStr.trim().isEmpty || timeStr == 'Select time') return null;

    try {
      int hour = 0;
      int minute = 0;

      try {
        final parsedTime = DateFormat('hh:mm a').parse(timeStr.trim());
        hour = parsedTime.hour;
        minute = parsedTime.minute;
      } catch (_) {
        try {
          final parsedTime2 = DateFormat('HH:mm').parse(timeStr.trim());
          hour = parsedTime2.hour;
          minute = parsedTime2.minute;
        } catch (_) {
          return null;
        }
      }

      final dt = DateTime(dateObj.year, dateObj.month, dateObj.day, hour, minute);

      final offset = dt.timeZoneOffset;
      final hoursStr = offset.inHours.abs().toString().padLeft(2, '0');
      final minsStr = (offset.inMinutes.abs() % 60).toString().padLeft(2, '0');
      final sign = offset.isNegative ? '-' : '+';

      final isoDate = DateFormat("yyyy-MM-dd'T'HH:mm:ss").format(dt);
      return "$isoDate$sign$hoursStr:$minsStr";
    } catch (e) {
      if (kDebugMode) {
        debugPrint("Error formatting ISO date time: $e");
      }
      return null;
    }
  }

  Future<void> submitRequest() async {
    final checkInIso = _formatIsoDateTimeWithOffset(
      selectedBusinessDate.value,
      correctLogin.value,
    );
    final checkOutIso = _formatIsoDateTimeWithOffset(
      selectedBusinessDate.value,
      correctLogout.value,
    );

    if (checkInIso == null && checkOutIso == null) {
      Get.snackbar(
        'Validation Error',
        'Please select at least a check-in time or check-out time for correction',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return;
    }

    isLoading.value = true;
    try {
      final businessDateStr = DateFormat('yyyy-MM-dd').format(selectedBusinessDate.value);

      final request = AttendanceCorrectionRequest(
        businessDate: businessDateStr,
        requestedCheckInAt: checkInIso,
        requestedCheckOutAt: checkOutIso,
        reason: reason.value,
      );

      if (kDebugMode) {
        debugPrint("=== SUBMITTING ATTENDANCE CORRECTION REQUEST ===");
        debugPrint("Payload: ${request.toJson()}");
      }

      final response = await _repository.submitAttendanceCorrection(request);

      if (kDebugMode) {
        debugPrint("=== SUBMIT ATTENDANCE CORRECTION PARSED RESPONSE ===");
        debugPrint("Response Body: ${response.toJson()}");
      }

      if (response.success && response.data != null) {
        Get.snackbar(
          'Success',
          'Attendance correction request submitted successfully.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF16A34A),
          colorText: Colors.white,
        );

        Get.offNamed(
          RoutesName.regularization_request_status_view,
          arguments: response.data,
        );
      } else {
        Get.snackbar(
          'Error',
          response.message.isNotEmpty ? response.message : 'Correction request failed',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      final errStr = e.toString().replaceAll('Exception: ', '');
      if (errStr.contains('409') ||
          errStr.contains('ATTENDANCE_CORRECTION_ALREADY_PENDING') ||
          errStr.contains('already pending')) {
        Get.snackbar(
          'Request Conflict',
          'A correction request is already pending for the selected date.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange.shade800,
          colorText: Colors.white,
          duration: const Duration(seconds: 4),
        );
      } else {
        Get.snackbar(
          'Submission Error',
          errStr,
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent,
          colorText: Colors.white,
        );
      }
    } finally {
      isLoading.value = false;
    }
  }
}
