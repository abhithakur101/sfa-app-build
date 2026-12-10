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

  @override
  void onInit() {
    super.onInit();
    fetchData();
  }

  Future<void> fetchData() async {
    isLoading.value = true;
    errorMessage.value = '';
    try {
      final bal = await _repository.getLeaveBalance();
      balance.value = bal;
      
      final histRes = await _repository.getLeaveHistory(page: 0, size: 20);
      history.assignAll(histRes.content);
    } catch (e) {
      if (kDebugMode) {
        debugPrint("[LEAVE DASHBOARD ERROR] $e");
      }
      errorMessage.value = e.toString().replaceAll('Exception: ', '');
    } finally {
      isLoading.value = false;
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
