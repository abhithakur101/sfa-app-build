import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../data/models/daily_visit_report_models.dart';
import '../../data/repositories/daily_visit_report_repository_impl.dart';
import '../../domain/repositories/daily_visit_report_repository.dart';

enum DateFilterType { week, month, custom }

class VisitPlan {
  final String uuid;
  final String displayId;
  final String date;
  final String status;
  final List<CustomerInPlan> customers;

  VisitPlan({
    this.uuid = '',
    this.displayId = '',
    required this.date,
    required this.status,
    required this.customers,
  });
}

class CustomerInPlan {
  final String name;
  final String phone;
  final String role;
  final String customerTypeCode;
  final String customerTypeLabel;
  final String area;
  final String city;

  CustomerInPlan({
    required this.name,
    required this.phone,
    required this.role,
    this.customerTypeCode = 'RETAILER',
    this.customerTypeLabel = 'Retailer',
    this.area = '',
    this.city = '',
  });
}

class VisitPlansViewModel extends GetxController {
  final DailyVisitReportRepository _repository;

  VisitPlansViewModel({DailyVisitReportRepository? repository})
      : _repository = repository ?? DailyVisitReportRepositoryImpl();

  // --- Active Tab Index (0: Summary, 1: Customer List, 2: Comparison) ---
  final activeTabIndex = 0.obs;

  // --- Date Filtering State ---
  final selectedFilterType = DateFilterType.week.obs;
  final customFromDate = Rx<DateTime?>(null);
  final customToDate = Rx<DateTime?>(null);

  final activeFromDateStr = ''.obs;
  final activeToDateStr = ''.obs;
  final dateValidationError = ''.obs;

  // --- 1. Summary API State ---
  final isLoadingSummary = false.obs;
  final summaryData = Rxn<DailyVisitSummaryData>();
  final summaryError = ''.obs;

  // --- 2. Customer Details / Drill-Down API State ---
  final isLoadingCustomers = false.obs;
  final isLoadingMoreCustomers = false.obs;
  final customerList = <DailyVisitCustomerItem>[].obs;
  final customersError = ''.obs;

  final selectedClassification = 'ALL'.obs; // ALL, PLANNED, UNPLANNED
  final selectedStatus = 'ALL'.obs; // ALL, COMPLETED, MISSED, IN_PROGRESS, PLANNED
  final selectedCustomerType = 'ALL'.obs; // ALL, DISTRIBUTOR, RETAILER, MECHANIC, OTHER

  final currentPage = 0.obs;
  final totalPages = 1.obs;
  final hasMore = true.obs;
  final pageSize = 20;

  // --- 3. Comparison API State ---
  final isLoadingComparison = false.obs;
  final comparisonData = Rxn<DailyVisitComparisonData>();
  final comparisonError = ''.obs;
  final compareMode = 'WEEK'.obs; // WEEK, MONTH
  final comparisonAnchorDate = Rx<DateTime>(DateTime.now());

  // --- Legacy Compatibility Properties ---
  final selectedView = 'Self'.obs;
  final selectedDateIndex = 0.obs;
  final visitPlans = <VisitPlan>[].obs;
  final isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    _calculateDateRange();
    fetchAllData();
  }

  /// Calculates `from` and `to` date strings based on selected filter type
  void _calculateDateRange() {
    final now = DateTime.now();
    dateValidationError.value = '';

    if (selectedFilterType.value == DateFilterType.week) {
      // Week starts on Monday
      final monday = now.subtract(Duration(days: now.weekday - 1));
      final sunday = monday.add(const Duration(days: 6));
      activeFromDateStr.value = DateFormat('yyyy-MM-dd').format(monday);
      activeToDateStr.value = DateFormat('yyyy-MM-dd').format(sunday);
    } else if (selectedFilterType.value == DateFilterType.month) {
      // Month starts on 1st day of month
      final firstDay = DateTime(now.year, now.month, 1);
      final lastDay = DateTime(now.year, now.month + 1, 0);
      activeFromDateStr.value = DateFormat('yyyy-MM-dd').format(firstDay);
      activeToDateStr.value = DateFormat('yyyy-MM-dd').format(lastDay);
    } else if (selectedFilterType.value == DateFilterType.custom) {
      final from = customFromDate.value ?? now.subtract(const Duration(days: 7));
      final to = customToDate.value ?? now;

      final diffDays = to.difference(from).inDays;
      if (diffDays < 0) {
        dateValidationError.value = 'End date cannot be earlier than start date.';
        return;
      }
      if (diffDays > 93) {
        dateValidationError.value = 'Selected date range cannot exceed 93 days.';
        return;
      }

      activeFromDateStr.value = DateFormat('yyyy-MM-dd').format(from);
      activeToDateStr.value = DateFormat('yyyy-MM-dd').format(to);
    }
  }

  /// Change date filter (Week, Month, Custom)
  void setFilterType(DateFilterType type, {DateTime? customFrom, DateTime? customTo}) {
    selectedFilterType.value = type;
    if (type == DateFilterType.custom) {
      if (customFrom != null) customFromDate.value = customFrom;
      if (customTo != null) customToDate.value = customTo;
    }
    _calculateDateRange();

    if (dateValidationError.value.isEmpty) {
      fetchAllData();
    }
  }

  /// Fetch all APIs based on active filters
  Future<void> fetchAllData() async {
    if (dateValidationError.value.isNotEmpty) return;
    await Future.wait([
      fetchSummaryData(),
      fetchCustomersData(isRefresh: true),
      fetchComparisonData(),
    ]);
  }

  // ==========================================
  // API 1: SUMMARY API
  // ==========================================
  Future<void> fetchSummaryData() async {
    if (activeFromDateStr.value.isEmpty || activeToDateStr.value.isEmpty) return;
    isLoadingSummary.value = true;
    summaryError.value = '';

    try {
      final res = await _repository.getSummary(
        from: activeFromDateStr.value,
        to: activeToDateStr.value,
      );
      if (res.data != null) {
        summaryData.value = res.data;
      } else {
        summaryError.value = res.message ?? 'No summary data received.';
      }
    } catch (e) {
      summaryError.value = e.toString().replaceAll('Exception: ', '');
      if (kDebugMode) print("Summary API Error: $e");
    } finally {
      isLoadingSummary.value = false;
    }
  }

  // ==========================================
  // API 2: CUSTOMER DRILL-DOWN API
  // ==========================================
  Future<void> fetchCustomersData({bool isRefresh = false}) async {
    if (activeFromDateStr.value.isEmpty || activeToDateStr.value.isEmpty) return;

    if (isRefresh) {
      currentPage.value = 0;
      hasMore.value = true;
      customerList.clear();
      isLoadingCustomers.value = true;
    } else {
      if (!hasMore.value || isLoadingMoreCustomers.value) return;
      isLoadingMoreCustomers.value = true;
    }

    customersError.value = '';

    try {
      final res = await _repository.getCustomers(
        from: activeFromDateStr.value,
        to: activeToDateStr.value,
        classification: selectedClassification.value == 'ALL' ? null : selectedClassification.value,
        status: selectedStatus.value == 'ALL' ? null : selectedStatus.value,
        customerType: selectedCustomerType.value == 'ALL' ? null : selectedCustomerType.value,
        page: currentPage.value,
        size: pageSize,
      );

      if (res.data != null) {
        final newItems = res.data!.content;
        if (isRefresh) {
          customerList.assignAll(newItems);
        } else {
          // Prevent duplicates
          final existingUuids = customerList.map((e) => e.uuid).toSet();
          final filteredNew = newItems.where((e) => !existingUuids.contains(e.uuid)).toList();
          customerList.addAll(filteredNew);
        }

        totalPages.value = res.data!.totalPages;
        hasMore.value = !res.data!.last && (currentPage.value < totalPages.value - 1);
        if (hasMore.value) {
          currentPage.value++;
        }
      } else {
        if (isRefresh) {
          customersError.value = res.message ?? 'No customer data available.';
        }
      }
    } catch (e) {
      if (isRefresh) {
        customersError.value = e.toString().replaceAll('Exception: ', '');
      }
      if (kDebugMode) print("Customers API Error: $e");
    } finally {
      isLoadingCustomers.value = false;
      isLoadingMoreCustomers.value = false;
    }
  }

  /// Drill-down navigation triggered by tapping KPI cards or Customer Type rows
  void navigateToCustomerDetails({
    String? classification,
    String? status,
    String? customerType,
  }) {
    if (classification != null) selectedClassification.value = classification;
    if (status != null) selectedStatus.value = status;
    if (customerType != null) selectedCustomerType.value = customerType;

    activeTabIndex.value = 1; // Switch to Customer List tab
    fetchCustomersData(isRefresh: true);
  }

  void resetCustomerFilters() {
    selectedClassification.value = 'ALL';
    selectedStatus.value = 'ALL';
    selectedCustomerType.value = 'ALL';
    fetchCustomersData(isRefresh: true);
  }

  void updateClassificationFilter(String value) {
    selectedClassification.value = value;
    fetchCustomersData(isRefresh: true);
  }

  void updateStatusFilter(String value) {
    selectedStatus.value = value;
    fetchCustomersData(isRefresh: true);
  }

  void updateCustomerTypeFilter(String value) {
    selectedCustomerType.value = value;
    fetchCustomersData(isRefresh: true);
  }

  // ==========================================
  // API 3: COMPARISON API
  // ==========================================
  Future<void> fetchComparisonData() async {
    isLoadingComparison.value = true;
    comparisonError.value = '';

    final anchorDateStr = DateFormat('yyyy-MM-dd').format(comparisonAnchorDate.value);

    if (kDebugMode) {
      print("==========================================");
      print("DAILY VISIT COMPARISON API REQUEST");
      print("Compare Mode: ${compareMode.value}");
      print("Selected Anchor Date: ${comparisonAnchorDate.value}");
      print("Formatted API Date String (yyyy-MM-dd): $anchorDateStr");
      print("==========================================");
    }

    try {
      final res = await _repository.getComparison(
        compare: compareMode.value,
        date: anchorDateStr,
      );

      if (res.data != null) {
        comparisonData.value = res.data;
      } else {
        comparisonError.value = res.message ?? 'No comparison data available for the selected date.';
      }
    } catch (e) {
      final errStr = e.toString();
      if (errStr.contains('401')) {
        comparisonError.value = 'Session expired. Please log in again.';
      } else if (errStr.contains('403')) {
        comparisonError.value = 'Access denied. You do not have permission to view visit comparison reports.';
      } else if (errStr.contains('503')) {
        comparisonError.value = 'Comparison service is temporarily unavailable. Please try again.';
      } else if (errStr.contains('Network error') || errStr.contains('SocketException')) {
        comparisonError.value = 'Network failure. Please check your connection and retry.';
      } else {
        comparisonError.value = errStr.replaceAll('Exception: ', '').replaceAll('ApiException: ', '');
      }
      if (kDebugMode) {
        print("DAILY VISIT COMPARISON API FAILURE: $e");
      }
    } finally {
      isLoadingComparison.value = false;
    }
  }

  void setCompareMode(String mode) {
    compareMode.value = mode;
    fetchComparisonData();
  }

  void setComparisonAnchorDate(DateTime date) {
    comparisonAnchorDate.value = date;
    fetchComparisonData();
  }

  // ==========================================
  // TIMESTAMP HELPERS (UTC -> IST)
  // ==========================================
  String formatUtcToIst(String? utcIsoString) {
    if (utcIsoString == null || utcIsoString.trim().isEmpty || utcIsoString == 'N/A') {
      return '--:--';
    }

    try {
      DateTime dt = DateTime.parse(utcIsoString);
      if (!dt.isUtc && !utcIsoString.endsWith('Z')) {
        dt = DateTime.parse('${utcIsoString}Z');
      }
      // Convert to IST (UTC + 5:30)
      final istDateTime = dt.toUtc().add(const Duration(hours: 5, minutes: 30));
      return DateFormat('hh:mm a').format(istDateTime);
    } catch (_) {
      return utcIsoString;
    }
  }

  // Legacy helper method
  void changeView(String view) {
    selectedView.value = view;
  }
}
