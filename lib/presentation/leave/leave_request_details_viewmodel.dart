import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../domain/repositories/leave_repository.dart';
import '../../data/models/leave_models.dart';

import 'leave_dashboard_viewmodel.dart';

class LeaveRequestDetailsViewModel extends GetxController {
  final LeaveRepository _repository;

  LeaveRequestDetailsViewModel(this._repository);

  final requestData = Rxn<LeaveRequestData>();
  final isLoading = false.obs;
  final errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _parseAndFetchDetails();
  }

  void _parseAndFetchDetails() {
    final args = Get.arguments;
    if (args == null) {
      errorMessage.value = 'No request details specified';
      return;
    }

    String? uuid;
    if (args is LeaveRequestData) {
      requestData.value = args;
      uuid = args.uuid;
    } else if (args is LeaveHistoryItem) {
      if (args.requestData != null) {
        requestData.value = args.requestData;
      }
      uuid = args.id;
    } else if (args is String) {
      uuid = args;
    }

    if (uuid != null && uuid.isNotEmpty) {
      fetchRequestDetails(uuid);
    }
  }

  Future<void> fetchRequestDetails(String uuid) async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final details = await _repository.getLeaveRequestDetails(uuid);
      requestData.value = details;
    } catch (e) {
      if (kDebugMode) {
        debugPrint("[LEAVE DETAILS ERROR] $e");
      }
      if (requestData.value == null) {
        errorMessage.value = e.toString().replaceAll('Exception: ', '');
      }
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> cancelLeave({String? reason}) async {
    if (requestData.value == null || isLoading.value) return;

    isLoading.value = true;
    try {
      final updatedData = await _repository.cancelLeaveRequest(
        requestData.value!.uuid,
        reason: reason,
      );

      final current = requestData.value!;
      requestData.value = LeaveRequestData(
        uuid: updatedData.uuid.isNotEmpty ? updatedData.uuid : current.uuid,
        leaveTypeUuid: updatedData.leaveTypeUuid ?? current.leaveTypeUuid,
        leaveTypeName: updatedData.leaveTypeName.isNotEmpty ? updatedData.leaveTypeName : current.leaveTypeName,
        fromDate: updatedData.fromDate.isNotEmpty ? updatedData.fromDate : current.fromDate,
        toDate: updatedData.toDate.isNotEmpty ? updatedData.toDate : current.toDate,
        halfDay: updatedData.halfDay,
        totalDays: updatedData.totalDays > 0 ? updatedData.totalDays : current.totalDays,
        reason: updatedData.reason.isNotEmpty ? updatedData.reason : current.reason,
        status: 'CANCELLED',
        appliedAt: updatedData.appliedAt ?? current.appliedAt,
        reviewerName: updatedData.reviewerName ?? current.reviewerName,
        reviewerComment: updatedData.reviewerComment ?? current.reviewerComment,
        reviewedAt: updatedData.reviewedAt ?? current.reviewedAt,
        reportingManagerName: updatedData.reportingManagerName ?? current.reportingManagerName,
        reportingManagerUuid: updatedData.reportingManagerUuid ?? current.reportingManagerUuid,
        pendingWith: updatedData.pendingWith ?? current.pendingWith,
        clientReference: updatedData.clientReference ?? current.clientReference,
      );

      if (Get.isRegistered<LeaveDashboardViewModel>()) {
        Get.find<LeaveDashboardViewModel>().fetchData();
      }

      // Close bottom sheet immediately on success
      Get.back();

      Get.snackbar(
        'Success',
        'Leave request cancelled successfully.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF16A34A),
        colorText: Colors.white,
      );
    } catch (e) {
      final rawErr = e.toString().replaceAll('Exception: ', '').replaceAll('DioException: ', '').trim();
      _showErrorDialog('Cancel Leave Failed', rawErr);
    } finally {
      isLoading.value = false;
    }
  }

  void _showErrorDialog(String title, String rawMessage) {
    String cleanMessage = rawMessage;
    cleanMessage = cleanMessage
        .replaceAll(RegExp(r'^Exception:\s*'), '')
        .replaceAll(RegExp(r'^DioException:\s*'), '')
        .replaceAll(RegExp(r'\{field:\s*[^,]+,\s*message:\s*([^}]+)\}'), r'$1')
        .replaceAll(RegExp(r'\{[^}]*\}'), '')
        .trim();

    if (cleanMessage.isEmpty) {
      cleanMessage = 'Unable to cancel leave request. Please try again.';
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
              Text(
                title,
                style: const TextStyle(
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
}
