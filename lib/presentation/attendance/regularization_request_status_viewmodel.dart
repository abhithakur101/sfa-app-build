import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../../data/models/regularization_status_response.dart';
import '../../data/models/attendance_correction_models.dart';

class RegularizationDisplayData {
  final String requestId;
  final String attendanceDate;
  final String correctedTime;
  final String reason;
  final String approverName;
  final String status;

  RegularizationDisplayData({
    required this.requestId,
    required this.attendanceDate,
    required this.correctedTime,
    required this.reason,
    required this.approverName,
    required this.status,
  });
}

class RegularizationRequestStatusViewModel extends GetxController {
  final AttendanceRepository _repository;

  RegularizationRequestStatusViewModel(this._repository);

  final isLoading = false.obs;
  final displayData = Rxn<RegularizationDisplayData>();
  final errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _parseArguments();
  }

  void _parseArguments() {
    final args = Get.arguments;
    if (args == null) {
      fetchStatus('REG-240922');
      return;
    }

    if (args is AttendanceCorrectionData) {
      _populateFromCorrectionData(args);
    } else if (args is RegularizationStatusData) {
      _populateFromRegularizationData(args);
    } else if (args is Map<String, dynamic> || args is Map) {
      final map = Map<String, dynamic>.from(args);
      if (map.containsKey('businessDate') ||
          map.containsKey('reviewedByName') ||
          map.containsKey('uuid')) {
        try {
          final corrData = AttendanceCorrectionData.fromJson(map);
          _populateFromCorrectionData(corrData);
          return;
        } catch (_) {}
      }
      final reqId = map['requestId']?.toString() ?? map['uuid']?.toString();
      if (reqId != null && reqId.isNotEmpty) {
        fetchStatus(reqId);
      } else {
        fetchStatus('REG-240922');
      }
    } else if (args is String) {
      fetchStatus(args);
    } else {
      fetchStatus('REG-240922');
    }
  }

  void _populateFromCorrectionData(AttendanceCorrectionData data) {
    isLoading.value = false;
    errorMessage.value = '';

    String dateStr = data.businessDate;
    try {
      final dt = DateTime.parse(data.businessDate);
      dateStr = DateFormat('dd MMM yyyy').format(dt);
    } catch (_) {}

    final correctedTimeStr = _buildFormattedCorrectedTime(
      data.requestedCheckInAt,
      data.requestedCheckOutAt,
    );

    final managerName = (data.reviewedByName != null && data.reviewedByName!.trim().isNotEmpty)
        ? data.reviewedByName!.trim()
        : 'Not Available';

    displayData.value = RegularizationDisplayData(
      requestId: data.uuid.isNotEmpty ? data.uuid : 'N/A',
      attendanceDate: dateStr,
      correctedTime: correctedTimeStr,
      reason: data.reason.isNotEmpty ? data.reason : 'Not Specified',
      approverName: managerName,
      status: (data.latestStatus != null && data.latestStatus!.isNotEmpty)
          ? data.latestStatus!
          : (data.status.isNotEmpty ? data.status : 'PENDING'),
    );
  }

  void _populateFromRegularizationData(RegularizationStatusData data) {
    isLoading.value = false;
    errorMessage.value = '';

    final managerName = (data.approverName.trim().isNotEmpty)
        ? data.approverName.trim()
        : 'Not Available';

    displayData.value = RegularizationDisplayData(
      requestId: data.requestId,
      attendanceDate: data.attendanceDate,
      correctedTime: data.correctedTime.isNotEmpty ? data.correctedTime : 'Not Available',
      reason: data.reason.isNotEmpty ? data.reason : 'Not Specified',
      approverName: managerName,
      status: data.status,
    );
  }

  Future<void> fetchStatus(String requestId) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final response = await _repository.getRegularizationStatus(requestId);
      if (response.success && response.data != null) {
        _populateFromRegularizationData(response.data!);
      } else {
        errorMessage.value = response.message.isNotEmpty
            ? response.message
            : 'Request details unavailable';
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint("Error fetching status: $e");
      }
      errorMessage.value = e.toString().replaceAll('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  String _formatTimeOrNotAvailable(String? isoTime) {
    if (isoTime == null || isoTime.trim().isEmpty) {
      return "Not Available";
    }
    try {
      final dt = DateTime.parse(isoTime.trim()).toLocal();
      return DateFormat('hh:mm a').format(dt);
    } catch (_) {
      return "Not Available";
    }
  }

  String _buildFormattedCorrectedTime(String? checkInIso, String? checkOutIso) {
    final checkInTime = _formatTimeOrNotAvailable(checkInIso);
    final checkOutTime = _formatTimeOrNotAvailable(checkOutIso);

    if (checkInTime != "Not Available" && checkOutTime != "Not Available") {
      return "In: $checkInTime | Out: $checkOutTime";
    } else if (checkInTime != "Not Available") {
      return "In: $checkInTime | Out: Not Available";
    } else if (checkOutTime != "Not Available") {
      return "In: Not Available | Out: $checkOutTime";
    } else {
      return "Not Available";
    }
  }

  void done() {
    Get.until((route) =>
        route.settings.name == '/attendance_calendar_view' ||
        route.settings.name == '/dashboard_view' ||
        route.isFirst);
  }
}
