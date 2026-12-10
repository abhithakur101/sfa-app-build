import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../domain/repositories/leave_repository.dart';
import '../../data/models/leave_models.dart';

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

  Future<void> cancelLeave() async {
    if (requestData.value == null) return;

    isLoading.value = true;
    try {
      await _repository.cancelLeaveRequest(requestData.value!.uuid);

      final current = requestData.value!;
      requestData.value = LeaveRequestData(
        uuid: current.uuid,
        leaveTypeUuid: current.leaveTypeUuid,
        leaveTypeName: current.leaveTypeName,
        fromDate: current.fromDate,
        toDate: current.toDate,
        halfDay: current.halfDay,
        totalDays: current.totalDays,
        reason: current.reason,
        status: 'CANCELLED',
        appliedAt: current.appliedAt,
        reviewerName: current.reviewerName,
        reviewerComment: current.reviewerComment,
        reviewedAt: current.reviewedAt,
        clientReference: current.clientReference,
      );

      Get.back(); // Close bottom sheet
      Get.snackbar(
        'Success',
        'Leave request cancelled successfully.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF16A34A),
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to cancel leave request.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }
}
