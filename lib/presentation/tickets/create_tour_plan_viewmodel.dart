import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../data/datasource/remote/expense_api_service.dart';
import '../../data/models/expense_models.dart';
import '../../domain/repositories/expense_repository.dart';
import '../expense_claim/expense_claim_viewmodel.dart';

class ExpenseCategoryDefinition {
  final String id; // e.g. 'TRAVEL', 'LODGING', etc.
  final String title;
  final IconData icon;

  const ExpenseCategoryDefinition({
    required this.id,
    required this.title,
    required this.icon,
  });
}

// Helper for date-only comparison
DateTime _normalizeDate(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

// Form Data structures for each category
class TravelExpenseData {
  final mode = ''.obs;
  final travelClass = ''.obs;
  final from = ''.obs;
  final to = ''.obs;
  final date = Rxn<DateTime>();
  final amount = ''.obs;
  final bookingRef = ''.obs;

  double get calculatedTotal => double.tryParse(amount.value.trim()) ?? 0.0;

  String? getValidationError(DateTime? claimStart, DateTime? claimEnd) {
    if (mode.value.trim().isEmpty) return 'Travel Mode is required.';
    if (from.value.trim().isEmpty) return 'From Location is required.';
    if (to.value.trim().isEmpty) return 'To Location is required.';
    if (date.value == null) return 'Travel Date is required.';
    if (amount.value.trim().isEmpty) return 'Travel Amount is required.';
    final amt = double.tryParse(amount.value.trim()) ?? 0.0;
    if (amt <= 0) return 'Travel Amount must be greater than 0.';

    final travelDt = _normalizeDate(date.value!);

    if (claimStart != null) {
      final start = _normalizeDate(claimStart);
      if (travelDt.isBefore(start)) {
        return 'Travel Date cannot be before tour start date.';
      }
    }

    if (claimEnd != null) {
      final end = _normalizeDate(claimEnd);
      if (travelDt.isAfter(end)) {
        return 'Travel Date cannot be after tour end date.';
      }
    }

    final today = _normalizeDate(DateTime.now());
    if (travelDt.isAfter(today)) {
      return 'Travel Date cannot be in the future.';
    }

    return null;
  }

  bool isValid(DateTime? claimStart, DateTime? claimEnd) {
    return getValidationError(claimStart, claimEnd) == null;
  }

  void reset() {
    mode.value = '';
    travelClass.value = '';
    from.value = '';
    to.value = '';
    date.value = null;
    amount.value = '';
    bookingRef.value = '';
  }
}

class LodgingExpenseData {
  final hotelName = ''.obs;
  final city = ''.obs;
  final roomType = ''.obs;
  final checkInDate = Rxn<DateTime>();
  final checkOutDate = Rxn<DateTime>();
  final amount = ''.obs;

  int get nights {
    if (checkInDate.value == null || checkOutDate.value == null) return 0;
    final diff = checkOutDate.value!.difference(checkInDate.value!).inDays;
    return diff >= 0 ? diff : 0;
  }

  double get calculatedTotal => double.tryParse(amount.value.trim()) ?? 0.0;

  String? getValidationError(DateTime? claimStart, DateTime? claimEnd) {
    if (hotelName.value.trim().isEmpty) return 'Hotel Name is required.';
    if (city.value.trim().isEmpty) return 'City / Location is required.';
    if (roomType.value.trim().isEmpty) return 'Room Type is required.';
    if (checkInDate.value == null) return 'Check-in Date is required.';
    if (checkOutDate.value == null) return 'Check-out Date is required.';
    if (amount.value.trim().isEmpty) return 'Accommodation Amount is required.';
    final amt = double.tryParse(amount.value.trim()) ?? 0.0;
    if (amt <= 0) return 'Accommodation Amount must be greater than 0.';

    final inDate = _normalizeDate(checkInDate.value!);
    final outDate = _normalizeDate(checkOutDate.value!);

    if (outDate.isBefore(inDate) || outDate.isAtSameMomentAs(inDate)) {
      return 'Check-out Date must be after Check-in Date.';
    }

    if (claimStart != null) {
      final start = _normalizeDate(claimStart);
      if (inDate.isBefore(start)) {
        return 'Check-in Date cannot be before tour start date.';
      }
    }

    if (claimEnd != null) {
      final end = _normalizeDate(claimEnd);
      if (inDate.isAfter(end)) {
        return 'Check-in Date cannot be after tour end date.';
      }
    }

    final today = _normalizeDate(DateTime.now());
    if (inDate.isAfter(today)) {
      return 'Check-in Date cannot be in the future.';
    }

    return null;
  }

  bool isValid(DateTime? claimStart, DateTime? claimEnd) {
    return getValidationError(claimStart, claimEnd) == null;
  }

  void reset() {
    hotelName.value = '';
    city.value = '';
    roomType.value = '';
    checkInDate.value = null;
    checkOutDate.value = null;
    amount.value = '';
  }
}

class FoodExpenseData {
  final mealType = ''.obs;
  final date = Rxn<DateTime>();
  final numberOfMeals = ''.obs;
  final amount = ''.obs;

  double get calculatedTotal => double.tryParse(amount.value.trim()) ?? 0.0;

  String? getValidationError(DateTime? claimStart, DateTime? claimEnd) {
    if (mealType.value.trim().isEmpty) return 'Meal Type is required.';
    if (date.value == null) return 'Expense Date is required.';
    if (numberOfMeals.value.trim().isEmpty) return 'Number of Meals is required.';
    final meals = int.tryParse(numberOfMeals.value.trim()) ?? 0;
    if (meals < 1) return 'Number of Meals must be at least 1.';
    if (amount.value.trim().isEmpty) return 'Meal Amount is required.';
    final amt = double.tryParse(amount.value.trim()) ?? 0.0;
    if (amt <= 0) return 'Meal Amount must be greater than 0.';

    final dt = _normalizeDate(date.value!);
    if (claimStart != null) {
      final start = _normalizeDate(claimStart);
      if (dt.isBefore(start)) return 'Food expense date cannot be before tour start date.';
    }
    if (claimEnd != null) {
      final end = _normalizeDate(claimEnd);
      if (dt.isAfter(end)) return 'Food expense date cannot be after tour end date.';
    }
    final today = _normalizeDate(DateTime.now());
    if (dt.isAfter(today)) return 'Food expense date cannot be in the future.';

    return null;
  }

  bool isValid(DateTime? claimStart, DateTime? claimEnd) {
    return getValidationError(claimStart, claimEnd) == null;
  }

  void reset() {
    mealType.value = '';
    date.value = null;
    numberOfMeals.value = '';
    amount.value = '';
  }
}

class DailyAllowanceExpenseData {
  final fromDate = Rxn<DateTime>();
  final toDate = Rxn<DateTime>();
  final ratePerDay = ''.obs;
  final remarks = ''.obs;

  int get days {
    if (fromDate.value == null || toDate.value == null) return 0;
    final diff = toDate.value!.difference(fromDate.value!).inDays + 1;
    return diff >= 0 ? diff : 0;
  }

  double get calculatedTotal {
    final rate = double.tryParse(ratePerDay.value.trim()) ?? 0.0;
    return days * rate;
  }

  String? getValidationError(DateTime? claimStart, DateTime? claimEnd) {
    if (fromDate.value == null) return 'Allowance From Date is required.';
    if (toDate.value == null) return 'Allowance To Date is required.';
    if (ratePerDay.value.trim().isEmpty) return 'Daily Rate is required.';
    final rate = double.tryParse(ratePerDay.value.trim()) ?? 0.0;
    if (rate <= 0) return 'Daily Rate must be greater than 0.';
    if (days <= 0) return 'Allowance days must be at least 1.';

    final fDt = _normalizeDate(fromDate.value!);
    final tDt = _normalizeDate(toDate.value!);

    if (tDt.isBefore(fDt)) return 'Allowance To Date cannot be before Allowance From Date.';

    if (claimStart != null) {
      final start = _normalizeDate(claimStart);
      if (fDt.isBefore(start)) return 'Allowance From Date cannot be before tour start date.';
    }
    if (claimEnd != null) {
      final end = _normalizeDate(claimEnd);
      if (tDt.isAfter(end)) return 'Allowance To Date cannot be after tour end date.';
    }
    final today = _normalizeDate(DateTime.now());
    if (fDt.isAfter(today)) return 'Allowance From Date cannot be in the future.';

    return null;
  }

  bool isValid(DateTime? claimStart, DateTime? claimEnd) {
    return getValidationError(claimStart, claimEnd) == null;
  }

  void reset() {
    fromDate.value = null;
    toDate.value = null;
    ratePerDay.value = '';
    remarks.value = '';
  }
}

class FuelExpenseData {
  final vehicleType = ''.obs;
  final vehicleNumber = ''.obs;
  final fuelType = ''.obs;
  final date = Rxn<DateTime>();
  final quantity = ''.obs;
  final ratePerUnit = ''.obs;

  double get calculatedTotal {
    final qty = double.tryParse(quantity.value.trim()) ?? 0.0;
    final rate = double.tryParse(ratePerUnit.value.trim()) ?? 0.0;
    return qty * rate;
  }

  String? getValidationError(DateTime? claimStart, DateTime? claimEnd) {
    if (vehicleType.value.trim().isEmpty) return 'Vehicle Type is required.';
    if (vehicleNumber.value.trim().isEmpty) return 'Vehicle Number is required.';
    if (fuelType.value.trim().isEmpty) return 'Fuel Type is required.';
    if (date.value == null) return 'Fuel Expense Date is required.';
    if (quantity.value.trim().isEmpty) return 'Fuel Quantity is required.';
    final qty = double.tryParse(quantity.value.trim()) ?? 0.0;
    if (qty <= 0) return 'Fuel Quantity must be greater than 0.';
    if (ratePerUnit.value.trim().isEmpty) return 'Fuel Rate per Unit is required.';
    final rate = double.tryParse(ratePerUnit.value.trim()) ?? 0.0;
    if (rate <= 0) return 'Fuel Rate per Unit must be greater than 0.';

    final dt = _normalizeDate(date.value!);
    if (claimStart != null) {
      final start = _normalizeDate(claimStart);
      if (dt.isBefore(start)) return 'Fuel expense date cannot be before tour start date.';
    }
    if (claimEnd != null) {
      final end = _normalizeDate(claimEnd);
      if (dt.isAfter(end)) return 'Fuel expense date cannot be after tour end date.';
    }
    final today = _normalizeDate(DateTime.now());
    if (dt.isAfter(today)) return 'Fuel expense date cannot be in the future.';

    return null;
  }

  bool isValid(DateTime? claimStart, DateTime? claimEnd) {
    return getValidationError(claimStart, claimEnd) == null;
  }

  void reset() {
    vehicleType.value = '';
    vehicleNumber.value = '';
    fuelType.value = '';
    date.value = null;
    quantity.value = '';
    ratePerUnit.value = '';
  }
}

class LocalConveyanceExpenseData {
  final mode = ''.obs;
  final date = Rxn<DateTime>();
  final from = ''.obs;
  final to = ''.obs;
  final amount = ''.obs;

  double get calculatedTotal => double.tryParse(amount.value.trim()) ?? 0.0;

  String? getValidationError(DateTime? claimStart, DateTime? claimEnd) {
    if (mode.value.trim().isEmpty) return 'Travel Mode is required.';
    if (date.value == null) return 'Travel Date is required.';
    if (from.value.trim().isEmpty) return 'From Location is required.';
    if (to.value.trim().isEmpty) return 'To Location is required.';
    if (amount.value.trim().isEmpty) return 'Conveyance Amount is required.';
    final amt = double.tryParse(amount.value.trim()) ?? 0.0;
    if (amt <= 0) return 'Conveyance Amount must be greater than 0.';

    final dt = _normalizeDate(date.value!);
    if (claimStart != null) {
      final start = _normalizeDate(claimStart);
      if (dt.isBefore(start)) return 'Conveyance date cannot be before tour start date.';
    }
    if (claimEnd != null) {
      final end = _normalizeDate(claimEnd);
      if (dt.isAfter(end)) return 'Conveyance date cannot be after tour end date.';
    }
    final today = _normalizeDate(DateTime.now());
    if (dt.isAfter(today)) return 'Conveyance date cannot be in the future.';

    return null;
  }

  bool isValid(DateTime? claimStart, DateTime? claimEnd) {
    return getValidationError(claimStart, claimEnd) == null;
  }

  void reset() {
    mode.value = '';
    date.value = null;
    from.value = '';
    to.value = '';
    amount.value = '';
  }
}

class OtherExpenseData {
  final title = ''.obs;
  final date = Rxn<DateTime>();
  final amount = ''.obs;
  final description = ''.obs;

  double get calculatedTotal => double.tryParse(amount.value.trim()) ?? 0.0;

  String? getValidationError(DateTime? claimStart, DateTime? claimEnd) {
    if (title.value.trim().isEmpty) return 'Expense Title is required.';
    if (title.value.trim().length > 150) return 'Expense Title cannot exceed 150 characters.';
    if (description.value.trim().isEmpty) return 'Description is required.';
    if (description.value.trim().length > 500) return 'Description cannot exceed 500 characters.';
    if (date.value == null) return 'Expense Date is required.';
    if (amount.value.trim().isEmpty) return 'Amount is required.';
    final amt = double.tryParse(amount.value.trim()) ?? 0.0;
    if (amt <= 0) return 'Amount must be greater than 0.';

    final dt = _normalizeDate(date.value!);
    if (claimStart != null) {
      final start = _normalizeDate(claimStart);
      if (dt.isBefore(start)) return 'Expense date cannot be before tour start date.';
    }
    if (claimEnd != null) {
      final end = _normalizeDate(claimEnd);
      if (dt.isAfter(end)) return 'Expense date cannot be after tour end date.';
    }
    final today = _normalizeDate(DateTime.now());
    if (dt.isAfter(today)) return 'Expense date cannot be in the future.';

    return null;
  }

  bool isValid(DateTime? claimStart, DateTime? claimEnd) {
    return getValidationError(claimStart, claimEnd) == null;
  }

  void reset() {
    date.value = null;
    amount.value = '';
    description.value = '';
  }
}

class CreateTourPlanViewModel extends GetxController {
  ExpenseRepository get _repository => Get.find<ExpenseRepository>();

  final isResubmitMode = false.obs;
  String? existingClaimUuid;
  final removeDocumentUuids = <String>[].obs;
  final existingDocuments = <DocumentItemModel>[].obs;

  final selectedTabIndex = 0.obs; // 0: Local, 1: Outstation

  final startDate = Rxn<DateTime>();
  final endDate = Rxn<DateTime>();

  final travelPurpose = ''.obs;
  final location = ''.obs;
  final policyExceptionChecked = false.obs;
  final requiresExceptionSelection = false.obs;

  // Options loaded dynamically from backend
  final formOptionsData = Rxn<ExpenseFormOptionsData>();
  final categoryModels = <ExpenseCategoryModel>[].obs;
  final limitModels = <ExpenseLimitData>[].obs;

  final isLoadingOptions = false.obs;
  final isSubmitting = false.obs;

  // Static icon mapping matching Prompt instructions
  static const Map<String, IconData> categoryIconMap = {
    'TRAVEL': Icons.flight_takeoff_rounded,
    'LODGING': Icons.bed_rounded,
    'FOOD_MEAL': Icons.restaurant_rounded,
    'DAILY_ALLOWANCE': Icons.calendar_month_rounded,
    'FUEL': Icons.local_gas_station_rounded,
    'LOCAL_CONVEYANCE': Icons.directions_car_rounded,
    'OTHER': Icons.receipt_long_rounded,
  };

  static const List<ExpenseCategoryDefinition> allCategoryDefinitions = [
    ExpenseCategoryDefinition(id: 'TRAVEL', title: 'Travel', icon: Icons.flight_takeoff_rounded),
    ExpenseCategoryDefinition(id: 'LODGING', title: 'Lodging / Hotel', icon: Icons.bed_rounded),
    ExpenseCategoryDefinition(id: 'FOOD_MEAL', title: 'Food / Meal', icon: Icons.restaurant_rounded),
    ExpenseCategoryDefinition(id: 'DAILY_ALLOWANCE', title: 'Daily Allowance', icon: Icons.calendar_month_rounded),
    ExpenseCategoryDefinition(id: 'FUEL', title: 'Fuel', icon: Icons.local_gas_station_rounded),
    ExpenseCategoryDefinition(id: 'LOCAL_CONVEYANCE', title: 'Local Conveyance', icon: Icons.directions_car_rounded),
    ExpenseCategoryDefinition(id: 'OTHER', title: 'Other Expenses', icon: Icons.receipt_long_rounded),
  ];

  // Selected Expense Type IDs (e.g. 'TRAVEL', 'LODGING')
  final selectedExpenseTypeIds = <String>[].obs;
  final isExpenseDropdownOpen = false.obs;

  // Form Data instances for categories
  final travelData = TravelExpenseData();
  final lodgingData = LodgingExpenseData();
  final foodData = FoodExpenseData();
  final daData = DailyAllowanceExpenseData();
  final fuelData = FuelExpenseData();
  final localData = LocalConveyanceExpenseData();
  final otherData = OtherExpenseData();

  // Section UI states
  final sectionExpandedState = <String, RxBool>{}.obs;
  final sectionErrorState = <String, RxBool>{}.obs;

  // Field error signals
  final startDateError = false.obs;
  final endDateError = false.obs;
  final expenseTypeError = false.obs;
  final locationError = false.obs;
  final purposeError = false.obs;
  final documentError = false.obs;
  final planDropdownError = false.obs;

  // Eligible Plans State
  final eligiblePlans = <EligiblePlanModel>[].obs;
  final selectedPlan = Rxn<EligiblePlanModel>();
  final isLoadingEligiblePlans = false.obs;
  final eligiblePlansError = ''.obs;
  String currentIdempotencyKey = '';

  // Places to Visit
  final placesToVisit = <String>[''].obs;

  // Attached files
  final attachedFiles = <PlatformFile>[].obs;

  bool isSectionExpanded(String categoryId) {
    final code = categoryId.toUpperCase();
    if (!sectionExpandedState.containsKey(code)) {
      sectionExpandedState[code] = true.obs;
    }
    return sectionExpandedState[code]!.value;
  }

  bool hasSectionError(String categoryId) {
    final code = categoryId.toUpperCase();
    if (!sectionErrorState.containsKey(code)) {
      sectionErrorState[code] = false.obs;
    }
    return sectionErrorState[code]!.value;
  }

  @override
  void onInit() {
    super.onInit();
    for (final cat in allCategoryDefinitions) {
      sectionExpandedState[cat.id] = true.obs;
      sectionErrorState[cat.id] = false.obs;
    }
    fetchFormOptions();
    fetchEligiblePlans();
  }

  Future<void> fetchEligiblePlans() async {
    isLoadingEligiblePlans.value = true;
    eligiblePlansError.value = '';
    try {
      final list = await _repository.getEligiblePlans();
      eligiblePlans.assignAll(list);
      if (list.isEmpty) {
        selectedPlan.value = null;
      } else {
        final currentUuid = selectedPlan.value?.planUuid;
        if (currentUuid != null && list.any((p) => p.planUuid == currentUuid)) {
          selectedPlan.value = list.firstWhere((p) => p.planUuid == currentUuid);
        } else {
          // Never auto-pick a plan: the user must choose explicitly.
          selectedPlan.value = null;
        }
      }
    } catch (e) {
      eligiblePlansError.value = e.toString();
      eligiblePlans.clear();
      selectedPlan.value = null;
    } finally {
      isLoadingEligiblePlans.value = false;
    }
  }

  void selectPlan(EligiblePlanModel? plan) {
    selectedPlan.value = plan;
    planDropdownError.value = false;
    if (plan != null) {
      if (plan.planType.toUpperCase() == 'OUTSTATION') {
        selectedTabIndex.value = 1;
      } else {
        selectedTabIndex.value = 0;
      }

      try {
        if (plan.fromDate.isNotEmpty) {
          startDate.value = DateTime.parse(plan.fromDate);
          startDateError.value = false;
        }
        if (plan.toDate.isNotEmpty) {
          endDate.value = DateTime.parse(plan.toDate);
          endDateError.value = false;
        }
      } catch (_) {}
    }
  }

  Future<void> fetchFormOptions() async {
    isLoadingOptions.value = true;
    try {
      final opts = await _repository.getExpenseFormOptions();
      formOptionsData.value = opts;
    } catch (_) {
      formOptionsData.value = ExpenseFormOptionsData.empty();
    }

    try {
      final cats = await _repository.getExpenseCategories();
      if (cats.isNotEmpty) {
        categoryModels.assignAll(cats);
      }
    } catch (_) {}

    try {
      final limits = await _repository.getExpenseLimits();
      limitModels.assignAll(limits);
    } catch (_) {}

    isLoadingOptions.value = false;
  }

  // Dynamic Options lists
  List<String> get travelModesList =>
      formOptionsData.value?.travelModes ?? ['TRAIN', 'BUS', 'FLIGHT', 'CAR', 'TAXI', 'AUTO', 'BIKE', 'OTHER'];

  List<String> get travelClassesList =>
      formOptionsData.value?.travelClasses ?? ['ECONOMY', 'SLEEPER', 'AC_3_TIER', 'AC_2_TIER', 'AC_1_TIER', 'BUSINESS', 'GENERAL'];

  List<String> get roomTypesList =>
      formOptionsData.value?.roomTypes ?? ['SINGLE', 'DOUBLE', 'DELUXE', 'SUITE', 'DORMITORY'];

  List<String> get mealTypesList =>
      formOptionsData.value?.mealTypes ?? ['BREAKFAST', 'LUNCH', 'DINNER', 'SNACKS'];

  List<String> get vehicleTypesList =>
      formOptionsData.value?.vehicleTypes ?? ['TWO_WHEELER', 'THREE_WHEELER', 'FOUR_WHEELER'];

  List<String> get fuelTypesList =>
      formOptionsData.value?.fuelTypes ?? ['PETROL', 'DIESEL', 'CNG', 'ELECTRIC'];

  int get maxClaimDays => formOptionsData.value?.maxClaimDays ?? 31;
  int get maxDocuments => formOptionsData.value?.maxDocuments ?? 10;
  int get maxDocumentBytes => formOptionsData.value?.maxDocumentBytes ?? 5242880;

  String get startDateText =>
      startDate.value != null ? formatDate(startDate.value!) : 'Start date';

  String get endDateText =>
      endDate.value != null ? formatDate(endDate.value!) : 'End date';

  String formatDate(DateTime date) {
    final months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return "${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}";
  }

  String formatApiDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return "$y-$m-$d";
  }

  String formatCurrency(double amount) {
    if (amount <= 0) return '₹0';
    return "₹${amount.toStringAsFixed(amount.truncateToDouble() == amount ? 0 : 2)}";
  }

  double get estimatedClaimTotal {
    double total = 0.0;
    if (selectedExpenseTypeIds.contains('TRAVEL')) total += travelData.calculatedTotal;
    if (selectedExpenseTypeIds.contains('LODGING')) total += lodgingData.calculatedTotal;
    if (selectedExpenseTypeIds.contains('FOOD_MEAL')) total += foodData.calculatedTotal;
    if (selectedExpenseTypeIds.contains('DAILY_ALLOWANCE')) total += daData.calculatedTotal;
    if (selectedExpenseTypeIds.contains('FUEL')) total += fuelData.calculatedTotal;
    if (selectedExpenseTypeIds.contains('LOCAL_CONVEYANCE')) total += localData.calculatedTotal;
    if (selectedExpenseTypeIds.contains('OTHER')) total += otherData.calculatedTotal;
    return total;
  }

  double getCategorySubtotal(String categoryId) {
    switch (categoryId.toUpperCase()) {
      case 'TRAVEL':
        return travelData.calculatedTotal;
      case 'LODGING':
        return lodgingData.calculatedTotal;
      case 'FOOD_MEAL':
      case 'FOOD':
        return foodData.calculatedTotal;
      case 'DAILY_ALLOWANCE':
      case 'DA':
        return daData.calculatedTotal;
      case 'FUEL':
        return fuelData.calculatedTotal;
      case 'LOCAL_CONVEYANCE':
      case 'LOCAL':
        return localData.calculatedTotal;
      case 'OTHER':
        return otherData.calculatedTotal;
      default:
        return 0.0;
    }
  }

  void setTab(int index) {
    // In create mode the claim type follows the selected plan.
    if (!isResubmitMode.value && selectedPlan.value != null) return;
    selectedTabIndex.value = index;
  }

  void toggleDropdownMenu() {
    isExpenseDropdownOpen.value = !isExpenseDropdownOpen.value;
  }

  void closeDropdownMenu() {
    isExpenseDropdownOpen.value = false;
  }

  void reset() {
    isResubmitMode.value = false;
    existingClaimUuid = null;
    removeDocumentUuids.clear();
    existingDocuments.clear();

    selectedTabIndex.value = 0;
    startDate.value = null;
    endDate.value = null;
    travelPurpose.value = '';
    location.value = '';
    policyExceptionChecked.value = false;
    requiresExceptionSelection.value = false;
    selectedExpenseTypeIds.clear();
    isExpenseDropdownOpen.value = false;
    placesToVisit.assignAll(['']);
    attachedFiles.clear();

    travelData.reset();
    lodgingData.reset();
    foodData.reset();
    daData.reset();
    fuelData.reset();
    localData.reset();
    otherData.reset();

    startDateError.value = false;
    endDateError.value = false;
    expenseTypeError.value = false;
    locationError.value = false;
    purposeError.value = false;
    documentError.value = false;
    planDropdownError.value = false;
    selectedPlan.value = null;

    currentIdempotencyKey = '';
    fetchEligiblePlans();

    for (final key in sectionExpandedState.keys) {
      sectionExpandedState[key]?.value = true;
      sectionErrorState[key]?.value = false;
    }
  }

  // Prepopulate form for RESUBMIT flow
  void prepopulateForResubmit(ExpenseClaimDetailModel detail) {
    reset();
    isResubmitMode.value = true;
    existingClaimUuid = detail.claimUuid;
    selectedTabIndex.value = detail.claimType.toUpperCase() == 'OUTSTATION' ? 1 : 0;

    try {
      if (detail.fromDate.isNotEmpty) startDate.value = DateTime.parse(detail.fromDate);
      if (detail.toDate.isNotEmpty) endDate.value = DateTime.parse(detail.toDate);
    } catch (_) {}

    travelPurpose.value = detail.travelPurpose;
    location.value = detail.location ?? '';
    if (detail.location != null && detail.location!.isNotEmpty) {
      placesToVisit.assignAll([detail.location!]);
    }
    policyExceptionChecked.value = detail.policyException;
    existingDocuments.assignAll(detail.documents);

    for (final item in detail.items) {
      final code = item.categoryCode.toUpperCase();
      if (!selectedExpenseTypeIds.contains(code)) {
        selectedExpenseTypeIds.add(code);
      }

      final d = item.details;
      final dt = item.expenseDate != null ? DateTime.tryParse(item.expenseDate!) : null;

      switch (code) {
        case 'TRAVEL':
          travelData.mode.value = d['travelMode']?.toString() ?? '';
          travelData.travelClass.value = d['travelClass']?.toString() ?? '';
          travelData.from.value = d['fromLocation']?.toString() ?? '';
          travelData.to.value = d['toLocation']?.toString() ?? '';
          travelData.amount.value = item.amount.toString();
          travelData.bookingRef.value = d['ticketReference']?.toString() ?? '';
          travelData.date.value = dt;
          break;
        case 'LODGING':
          lodgingData.hotelName.value = d['hotelName']?.toString() ?? '';
          lodgingData.city.value = d['city']?.toString() ?? '';
          lodgingData.roomType.value = d['roomType']?.toString() ?? '';
          lodgingData.amount.value = item.amount.toString();
          if (d['checkInDate'] != null) lodgingData.checkInDate.value = DateTime.tryParse(d['checkInDate'].toString());
          if (d['checkOutDate'] != null) lodgingData.checkOutDate.value = DateTime.tryParse(d['checkOutDate'].toString());
          break;
        case 'FOOD_MEAL':
          foodData.mealType.value = d['mealType']?.toString() ?? '';
          foodData.numberOfMeals.value = d['numberOfMeals']?.toString() ?? '1';
          foodData.amount.value = item.amount.toString();
          foodData.date.value = dt;
          break;
        case 'DAILY_ALLOWANCE':
          if (d['allowanceFrom'] != null) daData.fromDate.value = DateTime.tryParse(d['allowanceFrom'].toString());
          if (d['allowanceTo'] != null) daData.toDate.value = DateTime.tryParse(d['allowanceTo'].toString());
          daData.ratePerDay.value = d['dailyRate']?.toString() ?? '';
          daData.remarks.value = d['remarks']?.toString() ?? '';
          break;
        case 'FUEL':
          fuelData.vehicleType.value = d['vehicleType']?.toString() ?? '';
          fuelData.vehicleNumber.value = d['vehicleNumber']?.toString() ?? '';
          fuelData.fuelType.value = d['fuelType']?.toString() ?? '';
          fuelData.quantity.value = d['quantity']?.toString() ?? '';
          fuelData.ratePerUnit.value = d['ratePerUnit']?.toString() ?? '';
          fuelData.date.value = dt;
          break;
        case 'LOCAL_CONVEYANCE':
          localData.mode.value = d['travelMode']?.toString() ?? '';
          localData.from.value = d['fromLocation']?.toString() ?? '';
          localData.to.value = d['toLocation']?.toString() ?? '';
          localData.amount.value = item.amount.toString();
          localData.date.value = dt;
          break;
        case 'OTHER':
          otherData.title.value = d['title']?.toString() ?? '';
          otherData.description.value = d['description']?.toString() ?? '';
          otherData.amount.value = item.amount.toString();
          otherData.date.value = dt;
          break;
      }
    }
  }

  Future<void> selectStartDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: startDate.value ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      startDate.value = picked;
      startDateError.value = false;
      if (endDate.value != null && endDate.value!.isBefore(picked)) {
        endDate.value = picked;
      }
    }
  }

  Future<void> selectEndDate(BuildContext context) async {
    final first = startDate.value ?? DateTime(2000);
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: endDate.value ?? first,
      firstDate: first,
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      // Check 31 days limit
      final diff = picked.difference(first).inDays + 1;
      if (diff > maxClaimDays) {
        Get.snackbar(
          'Date Limit Exceeded',
          'Claim period cannot exceed $maxClaimDays days.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade50,
          colorText: Colors.red.shade900,
        );
        return;
      }
      endDate.value = picked;
      endDateError.value = false;
    }
  }

  Future<void> selectBoundedDate(
    BuildContext context,
    Rxn<DateTime> dateTarget, {
    DateTime? minDate,
  }) async {
    final first = minDate ?? startDate.value ?? DateTime(2000);
    final last = endDate.value ?? DateTime.now();

    DateTime init = dateTarget.value ?? DateTime.now();
    if (init.isBefore(first)) init = first;
    if (init.isAfter(last)) init = last;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: init,
      firstDate: first,
      lastDate: last,
    );
    if (picked != null) {
      dateTarget.value = picked;
    }
  }

  void toggleExpenseTypeById(String categoryId) {
    final code = categoryId.toUpperCase();
    if (selectedExpenseTypeIds.contains(code)) {
      selectedExpenseTypeIds.remove(code);
    } else {
      selectedExpenseTypeIds.add(code);
      sectionExpandedState[code]?.value = true;
      sectionErrorState[code]?.value = false;
    }
    expenseTypeError.value = selectedExpenseTypeIds.isEmpty;
    checkLimits();
  }

  void checkLimits() {
    bool exceptionRequired = false;
    for (final code in selectedExpenseTypeIds) {
      final subtotal = getCategorySubtotal(code);
      final limit = limitModels.firstWhereOrNull((l) => l.categoryCode.toUpperCase() == code);
      if (limit != null && limit.maxAmount != null && subtotal > limit.maxAmount!) {
        if (limit.requiresException || limit.limitAction == 'WARN' || limit.limitAction == 'BLOCK') {
          exceptionRequired = true;
        }
      }
    }
    requiresExceptionSelection.value = exceptionRequired;
  }

  void toggleSectionExpansion(String categoryId) {
    final code = categoryId.toUpperCase();
    if (sectionExpandedState.containsKey(code)) {
      sectionExpandedState[code]!.value = !sectionExpandedState[code]!.value;
    }
  }

  void addPlace() {
    placesToVisit.add('');
  }

  void updatePlace(int index, String value) {
    if (index >= 0 && index < placesToVisit.length) {
      placesToVisit[index] = value;
      location.value = placesToVisit.where((p) => p.trim().isNotEmpty).join(', ');
      if (value.trim().isNotEmpty) {
        locationError.value = false;
      }
    }
  }

  void removePlace(int index) {
    if (placesToVisit.length > 1) {
      placesToVisit.removeAt(index);
    } else {
      placesToVisit[0] = '';
    }
    location.value = placesToVisit.where((p) => p.trim().isNotEmpty).join(', ');
  }

  Future<void> pickDocument() async {
    final totalCurrentDocs = (existingDocuments.length - removeDocumentUuids.length) + attachedFiles.length;
    if (totalCurrentDocs >= maxDocuments) {
      Get.snackbar(
        'Document Limit',
        'Maximum $maxDocuments documents allowed per claim.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade900,
      );
      return;
    }

    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      );

      if (files.isNotEmpty) {
        for (final file in files) {
          int fileSize = file.lengthSync() ?? 0;
          if (fileSize <= 0 && file.path != null) {
            try {
              fileSize = File(file.path!).lengthSync();
            } catch (_) {}
          }
          if (fileSize > maxDocumentBytes) {
            Get.snackbar(
              'File Size Limit',
              'File "${file.name}" exceeds maximum allowed size of 5 MB.',
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.red.shade50,
              colorText: Colors.red.shade900,
            );
            continue;
          }
          if (!attachedFiles.any((f) => f.path == file.path && f.name == file.name)) {
            attachedFiles.add(file);
          }
        }
        documentError.value = false;
      }
    } catch (e) {
      Get.snackbar(
        'File Selection Error',
        'Could not pick file: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade900,
      );
    }
  }

  void removeDocumentAt(int index) {
    if (index >= 0 && index < attachedFiles.length) {
      attachedFiles.removeAt(index);
      final totalRemaining = (existingDocuments.length - removeDocumentUuids.length) + attachedFiles.length;
      if (totalRemaining == 0) {
        documentError.value = true;
      }
    }
  }

  void markExistingDocumentForDeletion(String docUuid) {
    final totalRemaining = (existingDocuments.length - removeDocumentUuids.length - 1) + attachedFiles.length;
    if (totalRemaining <= 0) {
      Get.snackbar(
        'Document Required',
        'At least one document is mandatory for claim submission.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade900,
      );
      return;
    }
    removeDocumentUuids.add(docUuid);
    existingDocuments.removeWhere((d) => d.documentUuid == docUuid);
  }

  String? getCategoryValidationError(String categoryId) {
    final code = categoryId.toUpperCase();
    switch (code) {
      case 'TRAVEL':
        return travelData.getValidationError(startDate.value, endDate.value);
      case 'LODGING':
        return lodgingData.getValidationError(startDate.value, endDate.value);
      case 'FOOD_MEAL':
      case 'FOOD':
        return foodData.getValidationError(startDate.value, endDate.value);
      case 'DAILY_ALLOWANCE':
      case 'DA':
        return daData.getValidationError(startDate.value, endDate.value);
      case 'FUEL':
        return fuelData.getValidationError(startDate.value, endDate.value);
      case 'LOCAL_CONVEYANCE':
      case 'LOCAL':
        return localData.getValidationError(startDate.value, endDate.value);
      case 'OTHER':
        return otherData.getValidationError(startDate.value, endDate.value);
      default:
        return null;
    }
  }

  bool validateForm() {
    bool ok = true;
    final validationErrors = <String>[];

    if (!isResubmitMode.value) {
      if (selectedPlan.value == null) {
        planDropdownError.value = true;
        validationErrors.add('Select an eligible plan to claim against.');
        ok = false;
      } else {
        planDropdownError.value = false;
      }
    }

    startDateError.value = startDate.value == null;
    if (startDateError.value) {
      validationErrors.add('Start Date is required.');
      ok = false;
    }

    endDateError.value = endDate.value == null ||
        (startDate.value != null && endDate.value!.isBefore(startDate.value!));
    if (endDateError.value) {
      if (endDate.value == null) {
        validationErrors.add('End Date is required.');
      } else {
        validationErrors.add('End Date must be on or after Start Date.');
      }
      ok = false;
    }

    if (startDate.value != null && endDate.value != null) {
      final diff = endDate.value!.difference(startDate.value!).inDays + 1;
      if (diff > maxClaimDays) {
        endDateError.value = true;
        validationErrors.add('Claim period cannot exceed $maxClaimDays days.');
        ok = false;
      }
    }

    expenseTypeError.value = selectedExpenseTypeIds.isEmpty;
    if (expenseTypeError.value) {
      validationErrors.add('At least one Expense Type must be selected.');
      ok = false;
    }

    // Validate active category sections
    for (final id in selectedExpenseTypeIds) {
      final code = id.toUpperCase();
      final catErr = getCategoryValidationError(code);
      bool isCatValid = (catErr == null);

      sectionErrorState[code]?.value = !isCatValid;
      if (catErr != null) {
        ok = false;
        sectionExpandedState[code]?.value = true;
        final catTitle = CreateTourPlanViewModel.allCategoryDefinitions
            .firstWhereOrNull((c) => c.id == code)?.title ?? code;
        validationErrors.add('$catTitle: $catErr');
      }
    }

    final locStr = placesToVisit.where((p) => p.trim().isNotEmpty).join(', ');
    locationError.value = locStr.isEmpty;
    if (locationError.value) {
      validationErrors.add('Location / Places to Visit is required.');
      ok = false;
    }

    purposeError.value = travelPurpose.value.trim().isEmpty;
    if (purposeError.value) {
      validationErrors.add('Travel Purpose is required.');
      ok = false;
    }

    final totalDocs = (existingDocuments.length - removeDocumentUuids.length) + attachedFiles.length;
    if (totalDocs < 1) {
      documentError.value = true;
      validationErrors.add('Minimum 1 document attachment is mandatory.');
      ok = false;
    } else if (totalDocs > maxDocuments) {
      documentError.value = true;
      validationErrors.add('Maximum $maxDocuments documents allowed per claim.');
      ok = false;
    } else {
      documentError.value = false;
    }

    // Check BLOCK limits
    for (final code in selectedExpenseTypeIds) {
      final subtotal = getCategorySubtotal(code);
      final limit = limitModels.firstWhereOrNull((l) => l.categoryCode.toUpperCase() == code);
      if (limit != null && limit.limitAction == 'BLOCK' && limit.maxAmount != null && subtotal > limit.maxAmount!) {
        if (!policyExceptionChecked.value) {
          final catTitle = CreateTourPlanViewModel.allCategoryDefinitions
              .firstWhereOrNull((c) => c.id == code)?.title ?? code;
          validationErrors.add('$catTitle exceeds limit of ₹${limit.maxAmount}. Request Policy Exception to proceed.');
          ok = false;
        }
      }
    }

    if (!ok && validationErrors.isNotEmpty) {
      Get.snackbar(
        'Validation Error',
        validationErrors.first,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF17193F),
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
        duration: const Duration(seconds: 4),
      );
    }

    return ok;
  }

  List<ExpenseItemCreateRequest> buildExpenseItemRequests() {
    final list = <ExpenseItemCreateRequest>[];

    for (final code in selectedExpenseTypeIds) {
      switch (code) {
        case 'TRAVEL':
          list.add(ExpenseItemCreateRequest(
            categoryCode: 'TRAVEL',
            expenseDate: travelData.date.value != null ? formatApiDate(travelData.date.value!) : null,
            amount: travelData.calculatedTotal,
            travelMode: travelData.mode.value.toUpperCase(),
            travelClass: travelData.travelClass.value.isNotEmpty ? travelData.travelClass.value.toUpperCase() : null,
            fromLocation: travelData.from.value,
            toLocation: travelData.to.value,
            ticketReference: travelData.bookingRef.value,
          ));
          break;
        case 'LODGING':
          list.add(ExpenseItemCreateRequest(
            categoryCode: 'LODGING',
            expenseDate: lodgingData.checkInDate.value != null ? formatApiDate(lodgingData.checkInDate.value!) : null,
            amount: lodgingData.calculatedTotal,
            hotelName: lodgingData.hotelName.value,
            city: lodgingData.city.value,
            roomType: lodgingData.roomType.value.toUpperCase(),
            checkInDate: lodgingData.checkInDate.value != null ? formatApiDate(lodgingData.checkInDate.value!) : null,
            checkOutDate: lodgingData.checkOutDate.value != null ? formatApiDate(lodgingData.checkOutDate.value!) : null,
          ));
          break;
        case 'FOOD_MEAL':
          list.add(ExpenseItemCreateRequest(
            categoryCode: 'FOOD_MEAL',
            expenseDate: foodData.date.value != null ? formatApiDate(foodData.date.value!) : null,
            amount: foodData.calculatedTotal,
            mealType: foodData.mealType.value.toUpperCase(),
            numberOfMeals: int.tryParse(foodData.numberOfMeals.value) ?? 1,
          ));
          break;
        case 'DAILY_ALLOWANCE':
          list.add(ExpenseItemCreateRequest(
            categoryCode: 'DAILY_ALLOWANCE',
            expenseDate: daData.fromDate.value != null ? formatApiDate(daData.fromDate.value!) : null,
            amount: daData.calculatedTotal,
            allowanceFrom: daData.fromDate.value != null ? formatApiDate(daData.fromDate.value!) : null,
            allowanceTo: daData.toDate.value != null ? formatApiDate(daData.toDate.value!) : null,
            dailyRate: double.tryParse(daData.ratePerDay.value) ?? 0.0,
            remarks: daData.remarks.value,
          ));
          break;
        case 'FUEL':
          list.add(ExpenseItemCreateRequest(
            categoryCode: 'FUEL',
            expenseDate: fuelData.date.value != null ? formatApiDate(fuelData.date.value!) : null,
            amount: fuelData.calculatedTotal,
            vehicleType: fuelData.vehicleType.value.toUpperCase().replaceAll(' ', '_'),
            vehicleNumber: fuelData.vehicleNumber.value,
            fuelType: fuelData.fuelType.value.toUpperCase(),
            quantity: double.tryParse(fuelData.quantity.value) ?? 0.0,
            ratePerUnit: double.tryParse(fuelData.ratePerUnit.value) ?? 0.0,
          ));
          break;
        case 'LOCAL_CONVEYANCE':
          list.add(ExpenseItemCreateRequest(
            categoryCode: 'LOCAL_CONVEYANCE',
            expenseDate: localData.date.value != null ? formatApiDate(localData.date.value!) : null,
            amount: localData.calculatedTotal,
            travelMode: localData.mode.value.toUpperCase(),
            fromLocation: localData.from.value,
            toLocation: localData.to.value,
          ));
          break;
        case 'OTHER':
          list.add(ExpenseItemCreateRequest(
            categoryCode: 'OTHER',
            expenseDate: otherData.date.value != null ? formatApiDate(otherData.date.value!) : null,
            amount: otherData.calculatedTotal,
            title: otherData.title.value,
            description: otherData.description.value,
          ));
          break;
      }
    }

    return list;
  }

  Future<void> createPlan() async {
    if (isSubmitting.value) return;

    if (!validateForm()) {
      Get.snackbar(
        'Validation Error',
        'Please fix the highlighted fields',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFF17193F),
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
        duration: const Duration(seconds: 3),
      );
      return;
    }

    if (currentIdempotencyKey.isEmpty) {
      currentIdempotencyKey = ExpenseApiService().generateUuidV4();
    }

    isSubmitting.value = true;
    try {
      final locStr = placesToVisit.where((p) => p.trim().isNotEmpty).join(', ');

      ExpenseClaimCreateRequest request;
      if (isResubmitMode.value) {
        request = ExpenseClaimCreateRequest(
          fromDate: formatApiDate(startDate.value!),
          toDate: formatApiDate(endDate.value!),
          travelPurpose: travelPurpose.value.trim(),
          location: locStr,
          policyException: policyExceptionChecked.value,
          items: buildExpenseItemRequests(),
          removeDocumentUuids: removeDocumentUuids.isNotEmpty ? removeDocumentUuids : null,
        );
      } else {
        request = ExpenseClaimCreateRequest(
          planUuid: selectedPlan.value!.planUuid,
          fromDate: formatApiDate(startDate.value!),
          toDate: formatApiDate(endDate.value!),
          travelPurpose: travelPurpose.value.trim(),
          location: locStr,
          policyException: policyExceptionChecked.value,
          items: buildExpenseItemRequests(),
        );
      }

      if (kDebugMode) {
        final requestMap = request.toJson();
        final prettyJson = const JsonEncoder.withIndent('  ').convert(requestMap);
        debugPrint('\n==================================================');
        debugPrint('======== SERIALIZED CLAIM JSON (SUBMIT/RESUBMIT) ========');
        debugPrint('Idempotency-Key: $currentIdempotencyKey');
        debugPrint(prettyJson);
        debugPrint('==================================================\n');
      }

      final newFilePaths = attachedFiles
          .map((f) => f.path ?? '')
          .where((p) => p.isNotEmpty && File(p).existsSync())
          .toList();

      ExpenseClaimDetailModel detail;

      if (isResubmitMode.value && existingClaimUuid != null) {
        detail = await _repository.resubmitExpenseClaim(
          existingClaimUuid!,
          request,
          newFilePaths,
          idempotencyKey: currentIdempotencyKey,
        );
      } else {
        detail = await _repository.createExpenseClaim(
          request,
          newFilePaths,
          idempotencyKey: currentIdempotencyKey,
        );
      }

      isSubmitting.value = false;
      currentIdempotencyKey = ''; // Clear on success
      // The plan is now claimed: clear it and refresh the list so it cannot
      // be claimed twice.
      selectedPlan.value = null;
      fetchEligiblePlans();

      if (Get.isRegistered<ExpenseClaimViewModel>()) {
        Get.find<ExpenseClaimViewModel>().fetchClaims(refresh: true);
      }

      Get.back();

      if (detail.policyAlerts.isNotEmpty) {
        Get.snackbar(
          'Submitted with Policy Warnings',
          detail.policyAlerts.join('\n'),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.amber.shade100,
          colorText: Colors.amber.shade900,
          duration: const Duration(seconds: 5),
          margin: const EdgeInsets.all(12),
        );
      } else {
        Get.snackbar(
          'Success',
          'Expense claim ${detail.claimNumber} submitted successfully ✓',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade50,
          colorText: Colors.green.shade900,
          margin: const EdgeInsets.all(12),
        );
      }
    } catch (e) {
      isSubmitting.value = false;
      String msg = e.toString();
      if (msg.startsWith("Exception: ")) {
        msg = msg.substring(11);
      }

      if (e is ExpenseApiException) {
        final planProblem = e.code == 'EXPENSE_PLAN_ALREADY_CLAIMED' ||
            e.code == 'EXPENSE_PLAN_NOT_ELIGIBLE' ||
            e.statusCode == 409 ||
            e.statusCode == 422;
        if (planProblem && !isResubmitMode.value) {
          // Force a fresh choice and a new idempotency key for the next try.
          selectedPlan.value = null;
          currentIdempotencyKey = '';
          fetchEligiblePlans();
        }
      }

      Get.snackbar(
        'Submission Error',
        msg,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade50,
        colorText: Colors.red.shade900,
        margin: const EdgeInsets.all(12),
        duration: const Duration(seconds: 4),
      );
    }
  }
}
