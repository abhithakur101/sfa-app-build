import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../data/models/active_visit_response.dart';
import '../../domain/entities/outlet.dart';
import '../../domain/usecases/get_tickets_usecase.dart';
import '../../routes/route_names.dart';
import '../dashboard/dashboard_viewmodel.dart';

enum TicketsState { loading, success, error }

class TicketsViewModel extends GetxController {
  final GetTicketsUseCase getTicketsUseCase;

  TicketsViewModel(this.getTicketsUseCase);

  final selectedTabIndex = 1.obs; // 0 for Planned, 1 for Unplanned
  final plannedTickets = <Outlet>[].obs;
  
  // Filter Chips State: 'All', 'FR', 'A-Z', 'L3M', 'MTD', 'Beat'
  final selectedChip = 'All'.obs;
  final filterChips = ['All', 'FR', 'A-Z', 'L3M', 'MTD', 'Beat'];

  // Customer Type Filter State: 'All', 'RETAILER', 'DISTRIBUTOR', 'MECHANIC'
  final selectedCustomerType = 'All'.obs;

  // Search Target Filter State: 'All', 'Name', 'City', 'Owner'
  final selectedSearchBy = 'All'.obs;

  // Accumulated all planned & unplanned tickets from all pages
  final _allPlannedTickets = <Outlet>[];
  final _allUnplannedTickets = <Outlet>[];

  // Filtered tickets to show on UI
  final unplannedTickets = <Outlet>[].obs;
  
  final state = TicketsState.loading.obs;
  bool _hasFetched = false;

  // Active Visit States
  final isCheckingActiveVisit = false.obs;
  final hasActiveVisit = false.obs;
  final activeVisit = Rxn<ActiveVisitInfo>();
  final activeVisitErrorMessage = RxnString();

  // Pagination for unplanned tickets
  int _currentPage = 0;
  final int _pageSize = 20;
  bool _hasMore = true;
  final isLoadingMore = false.obs;

  // Search
  final searchQuery = ''.obs;
  final searchController = TextEditingController();

  // Scroll Controller
  final scrollController = ScrollController();

  @override
  void onInit() {
    super.onInit();
    debounce(searchQuery, (_) => _onSearchChanged(),
        time: const Duration(milliseconds: 300));
        
    scrollController.addListener(() {
      if (scrollController.position.pixels >= scrollController.position.maxScrollExtent - 200) {
        if (selectedTabIndex.value == 1) {
          loadMoreUnplannedTickets();
        }
      }
    });
  }

  @override
  void onClose() {
    scrollController.dispose();
    searchController.dispose();
    super.onClose();
  }

  void fetchTicketsIfNotFetched() {
    if (!_hasFetched || hasActiveVisit.value) {
      fetchTickets();
    }
  }

  Future<void> fetchTickets() async {
    _hasFetched = true;
    state.value = TicketsState.loading;
    isCheckingActiveVisit.value = true;
    activeVisitErrorMessage.value = null;

    try {
      // 1. Call Active Visit API automatically when employee opens Visit module
      final activeRes = await getTicketsUseCase.executeActiveVisit();

      if (activeRes.hasActiveVisit && activeRes.activeVisit != null) {
        hasActiveVisit.value = true;
        activeVisit.value = activeRes.activeVisit;
        isCheckingActiveVisit.value = false;
        state.value = TicketsState.success;

        // Automatically navigate directly to Visit In Progress screen
        _navigateToActiveVisit(activeRes.activeVisit!);
        return;
      }

      // No Active Visit
      hasActiveVisit.value = false;
      activeVisit.value = null;
      isCheckingActiveVisit.value = false;

      // 2. Fetch Planned & Unplanned lists
      plannedTickets.clear();
      unplannedTickets.clear();
      _allPlannedTickets.clear();
      _allUnplannedTickets.clear();

      _currentPage = 0;
      _hasMore = true;
      final dateStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
      final query = searchQuery.value.trim();
      final type = selectedCustomerType.value;

      final planned = await getTicketsUseCase.executePlanned(
        customerType: type != 'All' ? type : null,
        searchQuery: query.isNotEmpty ? query : null,
      );

      final unplanned = await getTicketsUseCase.executeUnplanned(
        customerType: type != 'All' ? type : null,
        date: dateStr,
        page: _currentPage,
        size: _pageSize,
        searchQuery: query.isNotEmpty ? query : null,
      );

      _allPlannedTickets.addAll(planned);
      _allUnplannedTickets.addAll(unplanned.outlets);
      
      if (unplanned.outlets.length < _pageSize || _currentPage >= unplanned.totalPages - 1) {
        _hasMore = false;
      }
      
      _applyFilterAndSearch();
      state.value = TicketsState.success;
    } catch (e) {
      isCheckingActiveVisit.value = false;
      final errorMsg = e.toString().replaceAll('Exception: ', '');
      activeVisitErrorMessage.value = errorMsg.isNotEmpty ? errorMsg : 'Failed to load customers. Please try again.';
      state.value = TicketsState.error;
      Get.snackbar(
        'Error',
        activeVisitErrorMessage.value ?? 'Failed to load customers. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  void _navigateToActiveVisit(ActiveVisitInfo active) {
    final visitId = active.visitId ?? '';
    if (visitId.isEmpty) return;

    final outlet = Outlet(
      id: active.customerUuid ?? visitId,
      firstName: active.customerName ?? 'Active Customer',
      firmName: active.customerName ?? 'Active Customer',
      customerType: active.visitType ?? 'PLANNED',
      lastName: '',
      mobileNumber: '',
      email: '',
      address: '',
      state: '',
      district: '',
      city: '',
      pinCode: '',
      photos: [],
    );

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (Get.currentRoute == RoutesName.visit_details_view) {
        return;
      }

      final navResult = await Get.toNamed(
        RoutesName.visit_details_view,
        arguments: {
          'visitId': visitId,
          'activeVisit': active,
          'outlet': outlet,
        },
      );

      if (navResult == 'CHECK_OUT_SUCCESS') {
        hasActiveVisit.value = false;
        activeVisit.value = null;
        if (Get.isRegistered<DashboardViewModel>()) {
          Get.find<DashboardViewModel>().changeTabIndex(2);
        }
      } else {
        // Navigated back via app/hardware back button
        if (Get.isRegistered<DashboardViewModel>()) {
          Get.find<DashboardViewModel>().changeTabIndex(2);
        }
      }
    });
  }

  Future<void> loadMoreUnplannedTickets() async {
    if (isLoadingMore.value || !_hasMore || hasActiveVisit.value) return;

    isLoadingMore.value = true;
    _currentPage++;
    try {
      final dateStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
      final query = searchQuery.value.trim();
      final type = selectedCustomerType.value;

      final unplanned = await getTicketsUseCase.executeUnplanned(
        customerType: type != 'All' ? type : null,
        date: dateStr,
        page: _currentPage,
        size: _pageSize,
        searchQuery: query.isNotEmpty ? query : null,
      );

      _allUnplannedTickets.addAll(unplanned.outlets);
      
      if (unplanned.outlets.length < _pageSize || _currentPage >= unplanned.totalPages - 1) {
        _hasMore = false;
      }
      
      _applyFilterAndSearch();
    } catch (e) {
      _currentPage--;
    } finally {
      isLoadingMore.value = false;
    }
  }

  bool get hasActiveFilters =>
      selectedCustomerType.value != 'All' ||
      selectedSearchBy.value != 'All' ||
      searchQuery.value.trim().isNotEmpty;

  String get activeCustomerTypeLabel {
    switch (selectedCustomerType.value.toUpperCase()) {
      case 'RETAILER':
        return 'Retailer';
      case 'DISTRIBUTOR':
        return 'Distributor';
      case 'MECHANIC':
        return 'Mechanic';
      default:
        return 'All';
    }
  }

  void setCustomerTypeFilter(String type) {
    if (selectedCustomerType.value == type) return;
    selectedCustomerType.value = type;
    fetchTickets();
  }

  void setSearchByFilter(String searchBy) {
    if (selectedSearchBy.value == searchBy) return;
    selectedSearchBy.value = searchBy;
    _applyFilterAndSearch();
  }

  void resetCustomerTypeFilter() {
    selectedCustomerType.value = 'All';
    fetchTickets();
  }

  void resetAllFilters() {
    selectedCustomerType.value = 'All';
    selectedSearchBy.value = 'All';
    selectedChip.value = 'All';
    searchController.clear();
    searchQuery.value = '';
    fetchTickets();
  }

  void _onSearchChanged() {
    fetchTickets();
  }

  void selectChip(String chip) {
    selectedChip.value = chip;
    _applyFilterAndSearch();
  }

  List<Outlet> _filterList(List<Outlet> sourceList) {
    final query = searchQuery.value.toLowerCase().trim();
    final typeFilter = selectedCustomerType.value.toUpperCase();
    final searchBy = selectedSearchBy.value;

    List<Outlet> result = List.from(sourceList);

    // 1. Apply Search Query Filter
    if (query.isNotEmpty) {
      result = result.where((outlet) {
        final firstName = outlet.firstName.toLowerCase();
        final firmName = outlet.firmName.toLowerCase();
        final lastName = outlet.lastName.toLowerCase();
        final mobile = outlet.mobileNumber.toLowerCase();
        final city = outlet.city.toLowerCase();
        final district = outlet.district.toLowerCase();
        final area = (outlet.area ?? '').toLowerCase();

        if (searchBy == 'Name') {
          return firstName.contains(query) || firmName.contains(query);
        } else if (searchBy == 'City') {
          return city.contains(query) || district.contains(query) || area.contains(query);
        } else if (searchBy == 'Owner') {
          return lastName.contains(query) || mobile.contains(query) || firstName.contains(query);
        } else {
          return firstName.contains(query) ||
              firmName.contains(query) ||
              lastName.contains(query) ||
              mobile.contains(query) ||
              city.contains(query) ||
              district.contains(query) ||
              area.contains(query);
        }
      }).toList();
    }

    // 2. Apply Customer Type Filter
    if (typeFilter != 'ALL') {
      result = result.where((outlet) {
        return outlet.customerTypeCode == typeFilter;
      }).toList();
    }

    // 3. Apply Chip Sorting
    switch (selectedChip.value) {
      case 'A-Z':
        result.sort((a, b) => (a.firmName.isNotEmpty ? a.firmName : a.firstName)
            .compareTo(b.firmName.isNotEmpty ? b.firmName : b.firstName));
        break;
      case 'FR':
      case 'L3M':
      case 'MTD':
      case 'Beat':
      case 'All':
      default:
        break;
    }

    return result;
  }

  void _applyFilterAndSearch() {
    unplannedTickets.assignAll(_filterList(_allUnplannedTickets));
    plannedTickets.assignAll(_filterList(_allPlannedTickets));
  }

  void onSearchQueryChanged(String query) {
    searchQuery.value = query;
  }

  void clearSearch() {
    searchController.clear();
    searchQuery.value = '';
    _applyFilterAndSearch();
  }

  void changeTab(int index) {
    selectedTabIndex.value = index;
  }
}
