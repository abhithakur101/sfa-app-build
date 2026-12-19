import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../domain/repositories/leave_repository.dart';
import '../../data/models/leave_models.dart';
import 'leave_dashboard_viewmodel.dart';
import 'package:intl/intl.dart';
import 'package:file_picker/file_picker.dart';

class ApplyLeaveViewModel extends GetxController {
  final LeaveRepository _repository;

  ApplyLeaveViewModel(this._repository);

  final leaveTypesList = <LeaveType>[].obs;
  final selectedLeaveType = Rxn<LeaveType>();
  final isFetchingLeaveTypes = false.obs;

  final fromDate = Rxn<DateTime>();
  final toDate = Rxn<DateTime>();

  final isHalfDay = false.obs;
  final duration = 'Full Day'.obs; // Full Day, First Half, Second Half

  final reason = ''.obs;
  final attachmentName = ''.obs;
  final attachmentPath = ''.obs;
  final attachmentSize = ''.obs;

  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchLeaveTypes();
  }

  Future<void> fetchLeaveTypes() async {
    isFetchingLeaveTypes.value = true;
    try {
      final types = await _repository.getLeaveTypes();
      leaveTypesList.assignAll(types);
      if (types.isNotEmpty) {
        selectedLeaveType.value = types.first;
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint("Error fetching leave types: $e");
      }
    } finally {
      isFetchingLeaveTypes.value = false;
    }
  }

  Future<void> selectFromDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: fromDate.value ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      fromDate.value = picked;
      if (toDate.value == null || toDate.value!.isBefore(picked)) {
        toDate.value = picked;
      }
    }
  }

  Future<void> selectToDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: toDate.value ?? fromDate.value ?? DateTime.now(),
      firstDate: fromDate.value ?? DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      if (fromDate.value != null && picked.isBefore(fromDate.value!)) {
        Get.rawSnackbar(
          title: 'Invalid Date',
          message: 'To Date cannot be earlier than From Date',
          backgroundColor: Colors.redAccent,
        );
        return;
      }
      toDate.value = picked;
    }
  }

  void updateDuration(String label) {
    duration.value = label;
    if (label == 'First Half' || label == 'Second Half') {
      isHalfDay.value = true;
    } else {
      isHalfDay.value = false;
    }
  }

  Future<void> pickAttachment() async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      );

      if (file != null && file.path != null) {
        final ioFile = File(file.path!);
        final sizeInBytes = ioFile.lengthSync();
        final sizeInMb = sizeInBytes / (1024 * 1024);

        if (sizeInMb > 5) {
          Get.rawSnackbar(
            title: 'Error',
            message: 'File size exceeds 5MB limit.',
            backgroundColor: Colors.red,
          );
          return;
        }

        attachmentPath.value = file.path!;
        attachmentName.value = file.name;
        attachmentSize.value = sizeInMb < 1
            ? '${(sizeInBytes / 1024).toStringAsFixed(1)} KB'
            : '${sizeInMb.toStringAsFixed(1)} MB';
      }
    } catch (e) {
      Get.rawSnackbar(
        title: 'Error',
        message: 'Failed to pick file.',
        backgroundColor: Colors.red,
      );
    }
  }

  void removeAttachment() {
    attachmentName.value = '';
    attachmentPath.value = '';
  }

  int get calculatedDays {
    if (fromDate.value == null || toDate.value == null) return 0;
    final diff = toDate.value!.difference(fromDate.value!).inDays + 1;
    return diff > 0 ? diff : 0;
  }

  String get requestedDurationString {
    if (fromDate.value == null || toDate.value == null) return '';
    final format = DateFormat('dd MMM');
    final String dates = fromDate.value!.isAtSameMomentAs(toDate.value!)
        ? format.format(fromDate.value!)
        : '${DateFormat('dd').format(fromDate.value!)}–${format.format(toDate.value!)}';

    if (isHalfDay.value) {
      return '0.5 day · $dates';
    } else {
      final days = calculatedDays;
      return '$days ${days == 1 ? "day" : "days"} · $dates';
    }
  }

  Future<void> submit() async {
    if (selectedLeaveType.value == null) {
      _showErrorDialog('Please select a leave type.');
      return;
    }

    if (fromDate.value == null || toDate.value == null) {
      _showErrorDialog('Please select From Date and To Date.');
      return;
    }

    if (toDate.value!.isBefore(fromDate.value!)) {
      _showErrorDialog('To Date cannot be earlier than From Date.');
      return;
    }

    if (reason.value.trim().isEmpty) {
      _showErrorDialog('Please enter a reason for your leave.');
      return;
    }

    isLoading.value = true;
    try {
      final clientRef = 'LV-REF-${DateTime.now().millisecondsSinceEpoch}';
      final payload = LeaveRequestPayload(
        leaveTypeUuid: selectedLeaveType.value!.uuid,
        fromDate: DateFormat('yyyy-MM-dd').format(fromDate.value!),
        toDate: DateFormat('yyyy-MM-dd').format(toDate.value!),
        halfDay: isHalfDay.value,
        reason: reason.value.trim(),
        clientReference: clientRef,
      );

      final response = await _repository.submitLeaveRequest(payload);

      if (kDebugMode) {
        debugPrint("=== LEAVE APPLICATION SUBMISSION SUCCESSFUL ===");
        debugPrint("UUID              : ${response.uuid}");
        debugPrint("Leave Type        : ${response.leaveTypeName}");
        debugPrint("Dates             : ${response.fromDate} to ${response.toDate}");
        debugPrint("Total Days        : ${response.totalDays}");
        debugPrint("Status            : ${response.status}");
        debugPrint("Reporting Manager : ${response.reviewerName ?? response.reportingManagerName ?? 'N/A'}");
      }

      if (Get.isRegistered<LeaveDashboardViewModel>()) {
        Get.find<LeaveDashboardViewModel>().fetchData();
      }

      Get.back(result: response);

      final managerNameStr = (response.reviewerName != null && response.reviewerName!.trim().isNotEmpty)
          ? response.reviewerName!.trim()
          : (response.reportingManagerName != null && response.reportingManagerName!.trim().isNotEmpty
              ? response.reportingManagerName!.trim()
              : 'Reporting Manager');

      Future.delayed(const Duration(milliseconds: 300), () {
        _showSuccessDialog(response, managerNameStr);
      });
    } catch (e) {
      final rawErr = e.toString().replaceAll('Exception: ', '').replaceAll('DioException: ', '').trim();
      _showErrorDialog(rawErr);
    } finally {
      isLoading.value = false;
    }
  }

  void _showErrorDialog(String rawMessage) {
    String cleanMessage = rawMessage;
    cleanMessage = cleanMessage
        .replaceAll(RegExp(r'^Exception:\s*'), '')
        .replaceAll(RegExp(r'^DioException:\s*'), '')
        .replaceAll(RegExp(r'\{field:\s*[^,]+,\s*message:\s*([^}]+)\}'), r'$1')
        .replaceAll(RegExp(r'\{[^}]*\}'), '')
        .trim();

    if (cleanMessage.isEmpty) {
      cleanMessage = 'Unable to submit leave request. Please try again.';
    } else {
      cleanMessage = cleanMessage[0].toUpperCase() + cleanMessage.substring(1);
      if (!cleanMessage.endsWith('.')) {
        cleanMessage = '$cleanMessage.';
      }
    }

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  color: Color(0xFFFEE2E2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  color: Color(0xFFDC2626),
                  size: 36,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Leave Application Failed',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                cleanMessage,
                style: const TextStyle(
                  color: Color(0xFF4B5563),
                  fontSize: 13.5,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: () => Get.back(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF555ABC),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Close',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSuccessDialog(LeaveRequestData response, String managerName) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  color: Color(0xFFDCFCE7),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle_rounded, color: Color(0xFF16A34A), size: 36),
              ),
              const SizedBox(height: 12),
              const Text(
                'Request Submitted',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 4),
              const Text(
                'Your leave request has been submitted successfully.',
                style: TextStyle(color: Colors.grey, fontSize: 12),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF9FAFB),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE5E7EB)),
                ),
                child: Column(
                  children: [
                    _buildPopupRow('Leave Type', response.leaveTypeName),
                    const Divider(height: 12),
                    _buildPopupRow('From Date', response.fromDate),
                    const Divider(height: 12),
                    _buildPopupRow('To Date', response.toDate),
                    const Divider(height: 12),
                    _buildPopupRow(
                      'Total Days',
                      '${response.totalDays.toStringAsFixed(response.totalDays % 1 == 0 ? 0 : 1)} ${response.totalDays == 1 ? "day" : "days"}${response.halfDay ? " (Half Day)" : ""}',
                    ),
                    const Divider(height: 12),
                    _buildPopupRow('Status', response.status),
                    const Divider(height: 12),
                    _buildPopupRow('Reporting Manager', managerName),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: () => Get.back(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF555ABC),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    elevation: 0,
                  ),
                  child: const Text('OK', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPopupRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: Colors.black),
          ),
        ),
      ],
    );
  }
}
