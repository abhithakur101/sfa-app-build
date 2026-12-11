import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import '../../domain/repositories/leave_repository.dart';
import '../../data/models/leave_models.dart';
import '../../routes/route_names.dart';

class LeaveDashboardViewModel extends GetxController {
  final LeaveRepository _repository;

  LeaveDashboardViewModel(this._repository);

  final isLoading = false.obs;
  final isHistoryLoading = false.obs;
  final balance = Rxn<LeaveBalance>();
  final history = <LeaveRequestData>[].obs;
  final errorMessage = ''.obs;
  final selectedFilter = 'all'.obs;

  int get allCount => history.length;
  int get pendingCount => history.where((r) => _isPending(r.status)).length;
  int get approvedCount => history.where((r) => _isApproved(r.status)).length;
  int get rejectedCount => history.where((r) => _isRejected(r.status)).length;

  static bool _isPending(String status) {
    final s = status.trim().toUpperCase();
    return s.contains('PENDING') || s.contains('SUBMIT') || s.contains('APPL');
  }

  static bool _isApproved(String status) {
    final s = status.trim().toUpperCase();
    return s.contains('APPROV') || s.contains('ACCEPT');
  }

  static bool _isRejected(String status) {
    final s = status.trim().toUpperCase();
    return s.contains('REJECT') || s.contains('DECLIN') || s.contains('CANCEL');
  }

  List<LeaveRequestData> get filteredHistory {
    final filter = selectedFilter.value.toLowerCase().trim();
    if (filter == 'pending') {
      return history.where((r) => _isPending(r.status)).toList();
    } else if (filter == 'approved') {
      return history.where((r) => _isApproved(r.status)).toList();
    } else if (filter == 'rejected') {
      return history.where((r) => _isRejected(r.status)).toList();
    }
    return history;
  }

  void setFilter(String filter) {
    selectedFilter.value = filter;
    selectedFilter.refresh();
    history.refresh();
  }

  @override
  void onInit() {
    super.onInit();
    fetchData();
  }

  Future<void> fetchData() async {
    isLoading.value = true;
    isHistoryLoading.value = true;
    errorMessage.value = '';
    try {
      final bal = await _repository.getLeaveBalance();
      balance.value = bal;
      
      final histRes = await _repository.getLeaveHistory(page: 0, size: 50);
      history.assignAll(histRes.content);
    } catch (e) {
      if (kDebugMode) {
        debugPrint("[LEAVE DASHBOARD ERROR] $e");
      }
      errorMessage.value = e.toString().replaceAll('Exception: ', '');
    } finally {
      isLoading.value = false;
      isHistoryLoading.value = false;
    }
  }

  Future<void> fetchHistoryOnly() async {
    isHistoryLoading.value = true;
    try {
      final histRes = await _repository.getLeaveHistory(page: 0, size: 50);
      history.assignAll(histRes.content);
    } catch (e) {
      if (kDebugMode) {
        debugPrint("[LEAVE DASHBOARD HISTORY ERROR] $e");
      }
    } finally {
      isHistoryLoading.value = false;
    }
  }

  void goToApplyLeave() {
    Get.toNamed(RoutesName.apply_leave_view)?.then((result) {
      fetchData();
    });
  }

  void goToRequestDetails(LeaveRequestData item) {
    Get.toNamed(RoutesName.leave_request_details_view, arguments: item)?.then((_) => fetchData());
  }
}
