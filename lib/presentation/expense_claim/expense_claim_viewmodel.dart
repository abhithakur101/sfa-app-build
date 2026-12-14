import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../tickets/create_tour_plan_bottom_sheet.dart';
import '../tickets/create_tour_plan_viewmodel.dart';

class ClaimModel {
  final String id;
  final String tourType; // 'Local' or 'Outstation'
  final String startDate;
  final String endDate;
  final String travelPurpose;
  final List<String> expenseTypes;
  final List<String> placesToVisit;
  final List<String> documents;
  String status; // 'Pending', 'Approved', 'Rejected', 'Cancelled'

  ClaimModel({
    required this.id,
    required this.tourType,
    required this.startDate,
    required this.endDate,
    required this.travelPurpose,
    required this.expenseTypes,
    required this.placesToVisit,
    required this.documents,
    required this.status,
  });

  String get dateRange => "$startDate – $endDate";

  String get description => travelPurpose;
}

class ExpenseClaimViewModel extends GetxController {
  final selectedTab = 0.obs; // 0 for Local, 1 for Outstation
  final selectedStatusFilter = 'All'.obs; // 'All', 'Pending', 'Approved', 'Rejected', 'Cancelled'
  final searchQuery = ''.obs;

  final claims = <ClaimModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadInitialClaims();
  }

  void _loadInitialClaims() {
    claims.assignAll([
      ClaimModel(
        id: '1',
        tourType: 'Outstation',
        startDate: '12 Dec 2026',
        endDate: '15 Dec 2026',
        travelPurpose: 'Client visit and branch audit',
        expenseTypes: ['Travel / Conveyance', 'Lodging / Hotel', 'Food / Meals', 'Fuel'],
        placesToVisit: ['Bhopal', 'Ujjain'],
        documents: ['Hotel_Bill_1.pdf', 'Fuel_Receipt_2.pdf', 'Ticket_Copy_3.pdf'],
        status: 'Pending',
      ),
      ClaimModel(
        id: '2',
        tourType: 'Local',
        startDate: '02 Dec 2026',
        endDate: '03 Dec 2026',
        travelPurpose: 'Distributor meeting',
        expenseTypes: ['Daily Allowance', 'Travel / Conveyance'],
        placesToVisit: ['Dewas'],
        documents: ['Fuel_Receipt_1.pdf'],
        status: 'Approved',
      ),
      ClaimModel(
        id: '3',
        tourType: 'Outstation',
        startDate: '20 Nov 2026',
        endDate: '22 Nov 2026',
        travelPurpose: 'Market survey',
        expenseTypes: ['Misc / Others', 'Fuel'],
        placesToVisit: ['Jabalpur', 'Katni', 'Sagar'],
        documents: ['Hotel_Bill_1.pdf', 'Fuel_Receipt_2.pdf'],
        status: 'Rejected',
      ),
      ClaimModel(
        id: '4',
        tourType: 'Local',
        startDate: '05 Nov 2026',
        endDate: '05 Nov 2026',
        travelPurpose: 'Training session',
        expenseTypes: ['Food / Meals'],
        placesToVisit: ['Mumbai'],
        documents: ['Food_Bill_1.pdf'],
        status: 'Cancelled',
      ),
      ClaimModel(
        id: '5',
        tourType: 'Outstation',
        startDate: '28 Oct 2026',
        endDate: '30 Oct 2026',
        travelPurpose: 'Quarterly review with regional team',
        expenseTypes: ['Lodging / Hotel', 'Daily Allowance'],
        placesToVisit: ['Pune', 'Nashik'],
        documents: ['Hotel_Bill_1.pdf', 'Fuel_Receipt_2.pdf', 'Ticket_Copy_3.pdf', 'Food_Bill_4.pdf'],
        status: 'Approved',
      ),
    ]);
  }

  void changeTab(int index) {
    selectedTab.value = index;
  }

  void setStatusFilter(String filter) {
    selectedStatusFilter.value = filter;
  }

  void setSearchQuery(String query) {
    searchQuery.value = query.trim().toLowerCase();
  }

  List<ClaimModel> get filteredClaims {
    final targetTourType = selectedTab.value == 0 ? 'Local' : 'Outstation';
    final query = searchQuery.value;
    final statusFilter = selectedStatusFilter.value;

    return claims.where((claim) {
      if (claim.tourType.toLowerCase() != targetTourType.toLowerCase()) {
        return false;
      }
      if (statusFilter != 'All' && claim.status.toLowerCase() != statusFilter.toLowerCase()) {
        return false;
      }
      if (query.isNotEmpty) {
        final content =
            "${claim.travelPurpose} ${claim.placesToVisit.join(' ')} ${claim.expenseTypes.join(' ')}"
                .toLowerCase();
        if (!content.contains(query)) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  int getStatusCount(String status) {
    final targetTourType = selectedTab.value == 0 ? 'Local' : 'Outstation';
    if (status == 'All') {
      return claims
          .where((c) => c.tourType.toLowerCase() == targetTourType.toLowerCase())
          .length;
    }
    return claims
        .where((c) =>
            c.tourType.toLowerCase() == targetTourType.toLowerCase() &&
            c.status.toLowerCase() == status.toLowerCase())
        .length;
  }

  void addClaim(ClaimModel claim) {
    claims.insert(0, claim);
  }

  void cancelClaimById(String id) {
    final index = claims.indexWhere((c) => c.id == id);
    if (index != -1) {
      final old = claims[index];
      claims[index] = ClaimModel(
        id: old.id,
        tourType: old.tourType,
        startDate: old.startDate,
        endDate: old.endDate,
        travelPurpose: old.travelPurpose,
        expenseTypes: old.expenseTypes,
        placesToVisit: old.placesToVisit,
        documents: old.documents,
        status: 'Cancelled',
      );
      claims.refresh();
    }
  }

  void cancelClaim(int index) {
    if (index >= 0 && index < claims.length) {
      cancelClaimById(claims[index].id);
    }
  }

  void selectLocalTour() {
    final createVm = Get.put(CreateTourPlanViewModel());
    createVm.reset();
    createVm.setTab(0);
    Get.bottomSheet(
      const CreateTourPlanBottomSheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  void selectOutstationTour() {
    final createVm = Get.put(CreateTourPlanViewModel());
    createVm.reset();
    createVm.setTab(1);
    Get.bottomSheet(
      const CreateTourPlanBottomSheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }
}
