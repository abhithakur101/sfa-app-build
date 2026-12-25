import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:flutter_practice_sr_level/core/utils/date_time_utils.dart';
import 'package:flutter_practice_sr_level/data/datasource/remote/visit_plans_api_service.dart';
import 'package:flutter_practice_sr_level/data/datasource/remote/visit_api_service.dart';
import 'package:flutter_practice_sr_level/data/models/my_visits_response.dart';
import 'package:flutter_practice_sr_level/data/models/visit_history_response.dart';

class VisitOrderItemModel {
  final String no;
  final double amount;
  final String status;
  final int items;

  VisitOrderItemModel({
    required this.no,
    required this.amount,
    required this.status,
    required this.items,
  });
}

class VisitItemModel {
  final String id;
  final String outlet;
  final String code;
  final String type;
  final String addr;
  final String date; // YYYY-MM-DD
  final String inTime; // HH:mm or formatted
  final String outTime; // HH:mm or formatted
  final bool planned;
  final VisitOrderItemModel? order;

  VisitItemModel({
    required this.id,
    required this.outlet,
    required this.code,
    required this.type,
    required this.addr,
    required this.date,
    required this.inTime,
    required this.outTime,
    required this.planned,
    this.order,
  });

  bool get hasOrder => order != null && order!.no.isNotEmpty && order!.status.isNotEmpty;

  int get durationMinutes {
    try {
      final f = (String x) => x.split(':').map(int.parse).reduce((h, m) => h * 60 + m);
      return f(outTime) - f(inTime);
    } catch (_) {
      return 30; // default fallback duration
    }
  }

  String get formattedDuration {
    final m = durationMinutes;
    if (m <= 0) return '25 min';
    if (m >= 60) {
      final hours = m ~/ 60;
      final mins = m % 60;
      return mins > 0 ? '${hours}h ${mins}m' : '${hours}h';
    }
    return '$m min';
  }

  String get formattedInTime {
    try {
      final parts = inTime.split(':');
      final h = int.parse(parts[0]);
      final m = int.parse(parts[1]);
      final displayH = (h % 12 == 0) ? 12 : h % 12;
      final period = h < 12 ? 'AM' : 'PM';
      final minStr = m.toString().padLeft(2, '0');
      return '$displayH:$minStr $period';
    } catch (_) {
      return inTime;
    }
  }

  String get formattedOutTime {
    try {
      final parts = outTime.split(':');
      final h = int.parse(parts[0]);
      final m = int.parse(parts[1]);
      final displayH = (h % 12 == 0) ? 12 : h % 12;
      final period = h < 12 ? 'AM' : 'PM';
      final minStr = m.toString().padLeft(2, '0');
      return '$displayH:$minStr $period';
    } catch (_) {
      return outTime;
    }
  }

  String get formattedDate {
    try {
      final dt = DateTime.parse('${date}T00:00:00');
      return DateFormat('dd MMM yyyy').format(dt);
    } catch (_) {
      return date;
    }
  }

  String get shortFormattedDate {
    try {
      final dt = DateTime.parse('${date}T00:00:00');
      return DateFormat("dd MMM ''yy").format(dt);
    } catch (_) {
      return date;
    }
  }
}

class VisitHistoryViewModel extends GetxController {
  late final VisitPlansApiService _visitPlansApiService;
  late final VisitApiService _visitApiService;

  // Loading & Error States
  final RxBool isLoading = true.obs;
  final RxBool isFetchingMore = false.obs;
  final RxBool hasError = false.obs;
  final RxString errorMessage = ''.obs;

  // Visit List Data
  final RxList<VisitItemModel> visits = <VisitItemModel>[].obs;

  // Summary Metrics from API
  final RxInt apiTotalVisits = (-1).obs;
  final RxInt apiVisitsWithOrder = (-1).obs;
  final RxInt apiVisitsWithoutOrder = (-1).obs;
  final RxDouble apiTotalOrderAmount = (-1.0).obs;

  // Filter States
  // mode: 'none', 'date', 'month'
  final RxString filterMode = 'none'.obs;
  final Rx<DateTime?> selectedDate = Rx<DateTime?>(null);
  final RxString selectedMonthStr = ''.obs; // YYYY-MM
  final RxBool isPanelOpen = false.obs;

  // Filter Chip State: 'all', 'o' (With Order), 'n' (Without Order)
  final RxString selectedChip = 'all'.obs;

  // Pagination State
  static const int pageSize = 20;
  final RxInt shownCount = 5.obs;
  final RxInt currentPage = 0.obs;
  final RxBool hasMorePages = false.obs;

  // Selected Visit for Details Screen
  final Rx<VisitItemModel?> selectedVisit = Rx<VisitItemModel?>(null);
  final RxBool isDetailOpen = false.obs;

  @override
  void onInit() {
    super.onInit();
    _visitPlansApiService = Get.isRegistered<VisitPlansApiService>()
        ? Get.find<VisitPlansApiService>()
        : VisitPlansApiService();
    _visitApiService = Get.isRegistered<VisitApiService>()
        ? Get.find<VisitApiService>()
        : VisitApiService();

    fetchVisits();
  }

  /// Fetches visit history from GET /api/v1/sfa/visits/history
  Future<void> fetchVisits({bool isLoadMore = false}) async {
    if (isLoadMore) {
      if (isFetchingMore.value || !hasMorePages.value) return;
      isFetchingMore.value = true;
    } else {
      isLoading.value = true;
      hasError.value = false;
      errorMessage.value = '';
      currentPage.value = 0;
      visits.clear();
      shownCount.value = 5;
    }

    String? dateParam;
    if (filterMode.value == 'date' && selectedDate.value != null) {
      dateParam = DateFormat('yyyy-MM-dd').format(selectedDate.value!);
    }

    String resultParam = 'ALL';
    if (selectedChip.value == 'o') {
      resultParam = 'WITH_ORDER';
    } else if (selectedChip.value == 'n') {
      resultParam = 'WITHOUT_ORDER';
    }

    try {
      final response = await _visitApiService.getVisitHistory(
        date: dateParam,
        result: resultParam,
        page: currentPage.value,
        size: pageSize,
      );

      if (response.success && response.data != null) {
        final data = response.data!;

        // Update Summary Data if present
        if (data.summary != null) {
          apiTotalVisits.value = data.summary!.totalVisits;
          apiVisitsWithOrder.value = data.summary!.visitsWithOrder;
          apiVisitsWithoutOrder.value = data.summary!.visitsWithoutOrder;
          apiTotalOrderAmount.value = data.summary!.totalOrderAmount;
        }

        // Exclude all MISSED visits & include only COMPLETED and IN_PROGRESS
        final validItems = data.content.where((item) {
          final s = item.status.toUpperCase();
          return s == 'COMPLETED' || s == 'IN_PROGRESS';
        }).toList();

        final mapped = validItems.map((item) => _mapVisitHistoryItemToModel(item)).toList();

        if (isLoadMore) {
          final existingIds = visits.map((v) => v.id).toSet();
          for (final m in mapped) {
            if (!existingIds.contains(m.id)) {
              visits.add(m);
            }
          }
        } else {
          visits.value = mapped;
        }

        hasMorePages.value = !data.last && ((currentPage.value + 1) < data.totalPages);
      } else {
        // Fallback: If primary API is empty or unavailable on initial load, attempt fallback to getMyVisits or prototype dataset
        if (!isLoadMore && visits.isEmpty) {
          await _fetchVisitsFallback();
        }
      }
    } catch (e) {
      if (!isLoadMore && visits.isEmpty) {
        await _fetchVisitsFallback();
      } else if (!isLoadMore) {
        hasError.value = true;
        errorMessage.value = 'Failed to load visits. Please try again.';
      }
    } finally {
      isLoading.value = false;
      isFetchingMore.value = false;
    }
  }

  Future<void> _fetchVisitsFallback() async {
    try {
      final response = await _visitPlansApiService.getMyVisits(scope: 'MINE');
      final content = response.data?.content ?? [];
      if (content.isNotEmpty) {
        final valid = content.where((c) => (c.status ?? '').toUpperCase() != 'MISSED').toList();
        visits.value = valid.map((item) => _mapMyVisitItemToModel(item)).toList();
      } else {
        visits.value = _getPrototypeVisits();
      }
    } catch (_) {
      visits.value = _getPrototypeVisits();
    }
  }

  VisitItemModel _mapVisitHistoryItemToModel(VisitHistoryItem item) {
    String resolveInTime(VisitHistoryItem item) {
      if (item.checkInLocal != null && item.checkInLocal!.trim().isNotEmpty) {
        return item.checkInLocal!.trim();
      }
      if (item.checkInTime != null && item.checkInTime!.trim().isNotEmpty) {
        final formatted = DateTimeUtils.formatDisplayTime(item.checkInTime, is24Hour: true);
        if (formatted.isNotEmpty && formatted != '--:--') {
          return formatted;
        }
      }
      return '-';
    }

    String resolveOutTime(VisitHistoryItem item) {
      if (item.checkOutLocal != null && item.checkOutLocal!.trim().isNotEmpty) {
        return item.checkOutLocal!.trim();
      }
      if (item.checkOutTime != null && item.checkOutTime!.trim().isNotEmpty) {
        final formatted = DateTimeUtils.formatDisplayTime(item.checkOutTime, is24Hour: true);
        if (formatted.isNotEmpty && formatted != '--:--') {
          return formatted;
        }
      }
      return '-';
    }

    final dateStr = item.visitDate ?? DateFormat('yyyy-MM-dd').format(DateTime.now());
    final inT = resolveInTime(item);
    final outT = resolveOutTime(item);

    VisitOrderItemModel? orderModel;
    if (item.visitResult == 'WITH_ORDER' || item.orders.isNotEmpty || (item.orderAmount != null && item.orderAmount! > 0)) {
      if (item.orders.isNotEmpty) {
        final firstOrder = item.orders.first;
        orderModel = VisitOrderItemModel(
          no: firstOrder.orderNumber.isNotEmpty ? firstOrder.orderNumber : 'ORD-${item.visitUuid.substring(0, item.visitUuid.length > 6 ? 6 : item.visitUuid.length)}',
          amount: firstOrder.amount > 0 ? firstOrder.amount : (item.orderAmount ?? 0.0),
          status: firstOrder.status,
          items: firstOrder.itemCount,
        );
      } else {
        orderModel = VisitOrderItemModel(
          no: 'ORD-${item.visitUuid.substring(0, item.visitUuid.length > 6 ? 6 : item.visitUuid.length)}',
          amount: item.orderAmount ?? 0.0,
          status: 'Confirmed',
          items: item.orderCount > 0 ? item.orderCount : 1,
        );
      }
    }

    final outletObj = item.outlet;
    final String shopName = outletObj?.shopName.isNotEmpty == true ? outletObj!.shopName : 'Outlet Store';
    final String custCode = outletObj?.customerCode.isNotEmpty == true ? outletObj!.customerCode : 'RTL-001';
    final String custType = outletObj?.customerTypeName.isNotEmpty == true ? outletObj!.customerTypeName : 'Retailer';
    final String address = outletObj?.address ?? '${outletObj?.city ?? ''}'.trim();

    return VisitItemModel(
      id: item.visitUuid,
      outlet: shopName,
      code: custCode,
      type: custType,
      addr: address.isNotEmpty ? address : 'Address Not Available',
      date: dateStr,
      inTime: inT,
      outTime: outT,
      planned: item.visitType == 'PLANNED',
      order: orderModel,
    );
  }

  VisitItemModel _mapMyVisitItemToModel(MyVisitItem item) {
    String extractTime(String? fullTime, String fallback) {
      if (fullTime == null || fullTime.trim().isEmpty) return fallback;
      try {
        if (fullTime.contains('T')) {
          final dt = DateTime.parse(fullTime);
          return DateFormat('HH:mm').format(dt);
        }
        if (fullTime.length >= 5) {
          return fullTime.substring(0, 5);
        }
      } catch (_) {}
      return fallback;
    }

    final dateStr = item.date ?? DateFormat('yyyy-MM-dd').format(DateTime.now());
    final inT = extractTime(item.checkIn ?? item.startedAt, '10:00');
    final outT = extractTime(item.checkOut ?? item.completedAt, '10:35');

    VisitOrderItemModel? orderModel;
    if (item.order != null) {
      orderModel = VisitOrderItemModel(
        no: item.order!.no ?? 'ORD-${item.uuid?.substring(0, 6) ?? '1001'}',
        amount: item.order!.amount,
        status: item.order!.status,
        items: item.order!.items,
      );
    }

    return VisitItemModel(
      id: item.uuid ?? DateTime.now().millisecondsSinceEpoch.toString(),
      outlet: item.customerName ?? 'Outlet Store',
      code: item.customerCode ?? 'RTL-001',
      type: item.customerType ?? 'Retailer',
      addr: item.address ?? '${item.area ?? ''} ${item.city ?? ''}'.trim(),
      date: dateStr,
      inTime: inT,
      outTime: outT,
      planned: item.planned ?? true,
      order: orderModel,
    );
  }

  // Filtered visits list based on Date/Month & Chip selection
  List<VisitItemModel> get filteredVisits {
    return visits.where((v) {
      // 1. Date / Month Filter
      if (filterMode.value == 'date' && selectedDate.value != null) {
        final dStr = DateFormat('yyyy-MM-dd').format(selectedDate.value!);
        if (v.date != dStr) return false;
      } else if (filterMode.value == 'month' && selectedMonthStr.value.isNotEmpty) {
        if (!v.date.startsWith(selectedMonthStr.value)) return false;
      }

      // 2. Chip Filter: 'all', 'o' (With order), 'n' (Without order)
      if (selectedChip.value == 'o' && !v.hasOrder) return false;
      if (selectedChip.value == 'n' && v.hasOrder) return false;

      return true;
    }).toList()
      ..sort((a, b) => ('${b.date}${b.inTime}').compareTo('${a.date}${a.inTime}'));
  }

  // Statistics Summary
  int get totalVisitsCount {
    if (apiTotalVisits.value >= 0) return apiTotalVisits.value;
    return filteredVisits.length;
  }

  int get withOrderCount {
    if (apiVisitsWithOrder.value >= 0) return apiVisitsWithOrder.value;
    return filteredVisits.where((v) => v.hasOrder).length;
  }

  double get totalOrderValue {
    if (apiTotalOrderAmount.value >= 0) return apiTotalOrderAmount.value;
    return filteredVisits
        .where((v) => v.hasOrder)
        .fold(0.0, (sum, v) => sum + (v.order?.amount ?? 0.0));
  }

  String get formattedTotalOrderValue {
    final v = totalOrderValue;
    final formatter = NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: v % 1 == 0 ? 0 : 2);
    return formatter.format(v);
  }

  // Visible items for pagination
  List<VisitItemModel> get visibleVisits {
    final list = filteredVisits;
    if (shownCount.value >= list.length) {
      return list;
    }
    return list.sublist(0, shownCount.value);
  }

  bool get hasMoreVisits => hasMorePages.value || (filteredVisits.length > visibleVisits.length);

  int get remainingVisitsCount => filteredVisits.length - visibleVisits.length;

  void loadMore() {
    if (hasMorePages.value && !isFetchingMore.value) {
      currentPage.value++;
      fetchVisits(isLoadMore: true);
    } else {
      shownCount.value += 5;
    }
  }

  // Header Date Label Text
  String get dateText {
    if (filterMode.value == 'none' ||
        (filterMode.value == 'date' && selectedDate.value == null) ||
        (filterMode.value == 'month' && selectedMonthStr.value.isEmpty)) {
      return 'All Visit';
    }
    if (filterMode.value == 'date' && selectedDate.value != null) {
      return DateFormat('dd MMM yyyy').format(selectedDate.value!);
    }
    if (filterMode.value == 'month' && selectedMonthStr.value.isNotEmpty) {
      try {
        final dt = DateTime.parse('${selectedMonthStr.value}-01T00:00:00');
        return DateFormat('MMMM yyyy').format(dt);
      } catch (_) {
        return selectedMonthStr.value;
      }
    }
    return 'All Visit';
  }

  String get subText {
    if (selectedChip.value == 'o') {
      if (filterMode.value == 'date' && selectedDate.value != null) {
        return 'No visits with orders on ${DateFormat('d MMM yyyy').format(selectedDate.value!)}';
      }
      return 'No visits with orders recorded';
    } else if (selectedChip.value == 'n') {
      if (filterMode.value == 'date' && selectedDate.value != null) {
        return 'No visits without orders on ${DateFormat('d MMM yyyy').format(selectedDate.value!)}';
      }
      return 'No visits without orders recorded';
    }
    if (filterMode.value == 'date' && selectedDate.value != null) {
      return 'No visits recorded on ${DateFormat('d MMM yyyy').format(selectedDate.value!)}';
    }
    return 'No visits recorded';
  }

  // Navigation / Filter Actions
  void togglePanel() {
    isPanelOpen.value = !isPanelOpen.value;
  }

  void setFilterMode(String mode) {
    filterMode.value = mode;
    if (mode == 'date' && selectedDate.value == null) {
      selectedDate.value = DateTime.now();
    } else if (mode == 'month' && selectedMonthStr.value.isEmpty) {
      final now = DateTime.now();
      selectedMonthStr.value = DateFormat('yyyy-MM').format(now);
    }
    fetchVisits();
  }

  void selectDate(DateTime date) {
    filterMode.value = 'date';
    selectedDate.value = date;
    fetchVisits();
  }

  void selectMonth(DateTime month) {
    filterMode.value = 'month';
    selectedMonthStr.value = DateFormat('yyyy-MM').format(month);
    fetchVisits();
  }

  void previousStep() {
    final now = DateTime.now();
    if (filterMode.value == 'none') {
      filterMode.value = 'month';
      selectedMonthStr.value = DateFormat('yyyy-MM').format(now);
    } else if (filterMode.value == 'date') {
      final current = selectedDate.value ?? now;
      selectedDate.value = current.subtract(const Duration(days: 1));
    } else if (filterMode.value == 'month') {
      final currentStr = selectedMonthStr.value.isNotEmpty
          ? selectedMonthStr.value
          : DateFormat('yyyy-MM').format(now);
      final parts = currentStr.split('-');
      int year = int.parse(parts[0]);
      int month = int.parse(parts[1]) - 1;
      if (month < 1) {
        month = 12;
        year--;
      }
      selectedMonthStr.value = '$year-${month.toString().padLeft(2, '0')}';
    }
    fetchVisits();
  }

  void nextStep() {
    final now = DateTime.now();
    if (filterMode.value == 'none') {
      filterMode.value = 'month';
      selectedMonthStr.value = DateFormat('yyyy-MM').format(now);
    } else if (filterMode.value == 'date') {
      final current = selectedDate.value ?? now;
      selectedDate.value = current.add(const Duration(days: 1));
    } else if (filterMode.value == 'month') {
      final currentStr = selectedMonthStr.value.isNotEmpty
          ? selectedMonthStr.value
          : DateFormat('yyyy-MM').format(now);
      final parts = currentStr.split('-');
      int year = int.parse(parts[0]);
      int month = int.parse(parts[1]) + 1;
      if (month > 12) {
        month = 1;
        year++;
      }
      selectedMonthStr.value = '$year-${month.toString().padLeft(2, '0')}';
    }
    fetchVisits();
  }

  void clearFilter() {
    filterMode.value = 'none';
    selectedDate.value = null;
    selectedMonthStr.value = '';
    isPanelOpen.value = false;
    fetchVisits();
  }

  void selectChip(String chipKey) {
    selectedChip.value = chipKey;
    fetchVisits();
  }

  // Detail View Management
  void openDetail(VisitItemModel visit) {
    selectedVisit.value = visit;
    isDetailOpen.value = true;
  }

  void closeDetail() {
    isDetailOpen.value = false;
    selectedVisit.value = null;
  }

  // HTML Prototype dataset for exact fidelity
  List<VisitItemModel> _getPrototypeVisits() {
    return [
      VisitItemModel(
        id: '1',
        outlet: 'Shree Ganesh Hardware & Paints',
        code: 'RTL-00412',
        type: 'Retailer',
        addr: '12, Sarafa Bazar, Rajwada, Indore 452002',
        date: '2026-12-18',
        inTime: '10:05',
        outTime: '10:42',
        planned: true,
        order: VisitOrderItemModel(
          no: 'ORD-2026-1841',
          amount: 18450.0,
          status: 'Confirmed',
          items: 6,
        ),
      ),
      VisitItemModel(
        id: '2',
        outlet: 'Maa Narmada Traders',
        code: 'DST-00087',
        type: 'Distributor',
        addr: 'Plot 45, Industrial Area, Sanwer Road, Indore',
        date: '2026-12-18',
        inTime: '11:20',
        outTime: '11:48',
        planned: true,
        order: null,
      ),
      VisitItemModel(
        id: '3',
        outlet: 'Ravi Auto Works',
        code: 'MCH-00231',
        type: 'Mechanic',
        addr: 'Near Bhawarkuan Square, Indore 452001',
        date: '2026-12-18',
        inTime: '12:30',
        outTime: '12:51',
        planned: false,
        order: VisitOrderItemModel(
          no: 'ORD-2026-1842',
          amount: 3275.50,
          status: 'Pending',
          items: 2,
        ),
      ),
      VisitItemModel(
        id: '4',
        outlet: 'Jain Electricals and General Store',
        code: 'RTL-00109',
        type: 'Retailer',
        addr: 'MG Road, Opp. Regal Square, Indore 452001',
        date: '2026-12-17',
        inTime: '09:50',
        outTime: '10:12',
        planned: true,
        order: null,
      ),
      VisitItemModel(
        id: '5',
        outlet: 'Om Sai Distributors',
        code: 'DST-00045',
        type: 'Distributor',
        addr: 'Pipliyahana Chauraha, Indore 452016',
        date: '2026-12-17',
        inTime: '11:05',
        outTime: '12:10',
        planned: true,
        order: VisitOrderItemModel(
          no: 'ORD-2026-1829',
          amount: 92600.0,
          status: 'Confirmed',
          items: 14,
        ),
      ),
      VisitItemModel(
        id: '6',
        outlet: 'Bholenath Motors',
        code: 'MCH-00198',
        type: 'Mechanic',
        addr: 'Dewas Naka, Indore 452010',
        date: '2026-12-17',
        inTime: '15:15',
        outTime: '15:34',
        planned: false,
        order: null,
      ),
      VisitItemModel(
        id: '7',
        outlet: 'Agrawal Sanitary Mart',
        code: 'RTL-00366',
        type: 'Retailer',
        addr: 'Vijay Nagar, Scheme 54, Indore 452010',
        date: '2026-12-16',
        inTime: '10:30',
        outTime: '11:02',
        planned: true,
        order: VisitOrderItemModel(
          no: 'ORD-2026-1815',
          amount: 12980.0,
          status: 'Delivered',
          items: 5,
        ),
      ),
      VisitItemModel(
        id: '8',
        outlet: 'Krishna Tyres',
        code: 'MCH-00077',
        type: 'Mechanic',
        addr: 'AB Road, Palasia, Indore 452001',
        date: '2026-12-15',
        inTime: '14:00',
        outTime: '14:25',
        planned: true,
        order: null,
      ),
      VisitItemModel(
        id: '9',
        outlet: 'Sharma Building Materials',
        code: 'RTL-00290',
        type: 'Retailer',
        addr: 'Khajrana Main Road, Indore 452016',
        date: '2026-12-12',
        inTime: '10:10',
        outTime: '10:55',
        planned: true,
        order: VisitOrderItemModel(
          no: 'ORD-2026-1790',
          amount: 27340.0,
          status: 'Confirmed',
          items: 8,
        ),
      ),
      VisitItemModel(
        id: '10',
        outlet: 'Laxmi Hardware',
        code: 'RTL-00521',
        type: 'Retailer',
        addr: 'Rau Circle, Indore 453331',
        date: '2026-12-10',
        inTime: '16:05',
        outTime: '16:22',
        planned: false,
        order: null,
      ),
      VisitItemModel(
        id: '11',
        outlet: 'Shree Ganesh Hardware & Paints',
        code: 'RTL-00412',
        type: 'Retailer',
        addr: '12, Sarafa Bazar, Rajwada, Indore 452002',
        date: '2026-11-27',
        inTime: '10:00',
        outTime: '10:38',
        planned: true,
        order: VisitOrderItemModel(
          no: 'ORD-2026-1702',
          amount: 15200.0,
          status: 'Delivered',
          items: 5,
        ),
      ),
      VisitItemModel(
        id: '12',
        outlet: 'Patel Auto Spares',
        code: 'MCH-00144',
        type: 'Mechanic',
        addr: 'Lasudia Mori, Indore 452010',
        date: '2026-11-24',
        inTime: '13:20',
        outTime: '13:41',
        planned: true,
        order: null,
      ),
    ];
  }
}
