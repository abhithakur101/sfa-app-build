import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/models/expense_models.dart';
import '../../domain/repositories/expense_repository.dart';
import '../tickets/create_tour_plan_bottom_sheet.dart';
import '../tickets/create_tour_plan_viewmodel.dart';

class ExpenseClaimViewModel extends GetxController {
  ExpenseRepository get _repository => Get.find<ExpenseRepository>();

  final selectedTab = 0.obs; // 0 for Local, 1 for Outstation
  final selectedStatusFilter = 'All'.obs; // 'All', 'Pending', 'Approved', 'Rejected', 'Cancelled'
  final searchQuery = ''.obs;

  final fromDate = Rxn<DateTime>();
  final toDate = Rxn<DateTime>();

  final claims = <ExpenseClaimSummaryModel>[].obs;
  final statusCounts = StatusCountsModel.empty().obs;

  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final isError = false.obs;
  final errorMessage = ''.obs;

  int page = 0;
  final int pageSize = 20;
  bool hasMore = true;

  final selectedClaimDetail = Rxn<ExpenseClaimDetailModel>();
  final isLoadingDetail = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchClaims(refresh: true);
  }

  String get currentClaimType => selectedTab.value == 0 ? 'LOCAL' : 'OUTSTATION';

  String? _formatDateParam(DateTime? dt) {
    if (dt == null) return null;
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return "$y-$m-$d";
  }

  Future<void> fetchClaims({bool refresh = false}) async {
    if (refresh) {
      page = 0;
      hasMore = true;
      isLoading.value = true;
      isError.value = false;
      errorMessage.value = '';
    } else {
      if (!hasMore || isLoadingMore.value || isLoading.value) return;
      isLoadingMore.value = true;
    }

    try {
      final listData = await _repository.getExpenseClaims(
        claimType: currentClaimType,
        statusGroup: selectedStatusFilter.value == 'All' ? null : selectedStatusFilter.value,
        q: searchQuery.value.isEmpty ? null : searchQuery.value,
        fromDate: _formatDateParam(fromDate.value),
        toDate: _formatDateParam(toDate.value),
        page: page,
        size: pageSize,
      );

      statusCounts.value = listData.counts;

      if (refresh) {
        claims.assignAll(listData.claims);
      } else {
        claims.addAll(listData.claims);
      }

      hasMore = !listData.last && (listData.claims.length >= pageSize);
      if (hasMore) page++;
    } catch (e) {
      isError.value = true;
      String msg = e.toString();
      if (msg.startsWith("Exception: ")) {
        msg = msg.substring(11);
      }
      errorMessage.value = msg;
    } finally {
      isLoading.value = false;
      isLoadingMore.value = false;
    }
  }

  void changeTab(int index) {
    if (selectedTab.value == index) return;
    selectedTab.value = index;
    fetchClaims(refresh: true);
  }

  void setStatusFilter(String filter) {
    if (selectedStatusFilter.value == filter) return;
    selectedStatusFilter.value = filter;
    fetchClaims(refresh: true);
  }

  void setSearchQuery(String query) {
    searchQuery.value = query.trim();
    fetchClaims(refresh: true);
  }

  void setDateRange(DateTime? start, DateTime? end) {
    fromDate.value = start;
    toDate.value = end;
    fetchClaims(refresh: true);
  }

  void clearDateRange() {
    fromDate.value = null;
    toDate.value = null;
    fetchClaims(refresh: true);
  }

  List<ExpenseClaimSummaryModel> get filteredClaims => claims;

  int getStatusCount(String status) {
    return statusCounts.value.getCountForStatus(status);
  }

  Future<void> loadClaimDetail(String claimUuid) async {
    isLoadingDetail.value = true;
    selectedClaimDetail.value = null;
    try {
      final detail = await _repository.getExpenseClaimDetail(claimUuid);
      selectedClaimDetail.value = detail;
    } catch (e) {
      String msg = e.toString();
      if (msg.startsWith("Exception: ")) msg = msg.substring(11);
      Get.snackbar(
        'Error',
        'Failed to load claim details: $msg',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade900,
      );
    } finally {
      isLoadingDetail.value = false;
    }
  }

  Future<void> cancelClaimByUuid(String claimUuid, {String? remarks}) async {
    try {
      await _repository.cancelExpenseClaim(claimUuid, remarks: remarks);
      Get.snackbar(
        'Cancelled',
        'Claim cancelled successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade900,
        margin: const EdgeInsets.all(12),
      );
      fetchClaims(refresh: true);
      if (selectedClaimDetail.value?.claimUuid == claimUuid) {
        loadClaimDetail(claimUuid);
      }
    } catch (e) {
      String msg = e.toString();
      if (msg.startsWith("Exception: ")) msg = msg.substring(11);
      Get.snackbar(
        'Cancel Failed',
        msg,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade900,
        margin: const EdgeInsets.all(12),
      );
    }
  }

  Future<Uint8List?> fetchDocumentBytes(String claimUuid, String documentUuid) async {
    try {
      return await _repository.downloadDocumentFile(claimUuid, documentUuid);
    } catch (e) {
      Get.snackbar(
        'Download Error',
        'Could not download document file: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade900,
      );
      return null;
    }
  }

  void startResubmitClaim(ExpenseClaimDetailModel detail) {
    CreateTourPlanViewModel createVm;
    if (Get.isRegistered<CreateTourPlanViewModel>()) {
      createVm = Get.find<CreateTourPlanViewModel>();
    } else {
      createVm = Get.put(CreateTourPlanViewModel());
    }
    createVm.prepopulateForResubmit(detail);
    Get.bottomSheet(
      const CreateTourPlanBottomSheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void selectLocalTour() {
    CreateTourPlanViewModel createVm;
    if (Get.isRegistered<CreateTourPlanViewModel>()) {
      createVm = Get.find<CreateTourPlanViewModel>();
    } else {
      createVm = Get.put(CreateTourPlanViewModel());
    }
    createVm.reset();
    createVm.setTab(0);
    Get.bottomSheet(
      const CreateTourPlanBottomSheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void selectOutstationTour() {
    CreateTourPlanViewModel createVm;
    if (Get.isRegistered<CreateTourPlanViewModel>()) {
      createVm = Get.find<CreateTourPlanViewModel>();
    } else {
      createVm = Get.put(CreateTourPlanViewModel());
    }
    createVm.reset();
    createVm.setTab(1);
    Get.bottomSheet(
      const CreateTourPlanBottomSheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }
}
