import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../expense_claim/expense_claim_viewmodel.dart';

class ExpenseCategoryDefinition {
  final String id;
  final String title;
  final IconData icon;

  const ExpenseCategoryDefinition({
    required this.id,
    required this.title,
    required this.icon,
  });
}

// Model classes for individual expense category form states
class TravelExpenseData {
  final mode = ''.obs;
  final travelClass = ''.obs;
  final from = ''.obs;
  final to = ''.obs;
  final date = Rxn<DateTime>();
  final amount = ''.obs;
  final bookingRef = ''.obs;

  double get calculatedTotal => double.tryParse(amount.value.trim()) ?? 0.0;

  bool get isValid =>
      mode.value.trim().isNotEmpty &&
      from.value.trim().isNotEmpty &&
      to.value.trim().isNotEmpty &&
      date.value != null &&
      amount.value.trim().isNotEmpty &&
      (double.tryParse(amount.value.trim()) ?? 0.0) > 0;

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

  bool get isValid =>
      hotelName.value.trim().isNotEmpty &&
      city.value.trim().isNotEmpty &&
      roomType.value.trim().isNotEmpty &&
      checkInDate.value != null &&
      checkOutDate.value != null &&
      amount.value.trim().isNotEmpty &&
      (double.tryParse(amount.value.trim()) ?? 0.0) > 0;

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

  bool get isValid =>
      mealType.value.trim().isNotEmpty &&
      date.value != null &&
      numberOfMeals.value.trim().isNotEmpty &&
      (int.tryParse(numberOfMeals.value.trim()) ?? 0) > 0 &&
      amount.value.trim().isNotEmpty &&
      (double.tryParse(amount.value.trim()) ?? 0.0) > 0;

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

  bool get isValid =>
      fromDate.value != null &&
      toDate.value != null &&
      ratePerDay.value.trim().isNotEmpty &&
      (double.tryParse(ratePerDay.value.trim()) ?? 0.0) > 0;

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

  bool get isValid =>
      vehicleType.value.trim().isNotEmpty &&
      vehicleNumber.value.trim().isNotEmpty &&
      fuelType.value.trim().isNotEmpty &&
      date.value != null &&
      quantity.value.trim().isNotEmpty &&
      (double.tryParse(quantity.value.trim()) ?? 0.0) > 0 &&
      ratePerUnit.value.trim().isNotEmpty &&
      (double.tryParse(ratePerUnit.value.trim()) ?? 0.0) > 0;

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

  bool get isValid =>
      mode.value.trim().isNotEmpty &&
      date.value != null &&
      from.value.trim().isNotEmpty &&
      to.value.trim().isNotEmpty &&
      amount.value.trim().isNotEmpty &&
      (double.tryParse(amount.value.trim()) ?? 0.0) > 0;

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

  bool get isValid =>
      title.value.trim().isNotEmpty &&
      date.value != null &&
      amount.value.trim().isNotEmpty &&
      (double.tryParse(amount.value.trim()) ?? 0.0) > 0 &&
      description.value.trim().isNotEmpty;

  void reset() {
    title.value = '';
    date.value = null;
    amount.value = '';
    description.value = '';
  }
}

class CreateTourPlanViewModel extends GetxController {
  final selectedTabIndex = 1.obs; // 0: Local, 1: Outstation (Outstation default per HTML)

  final startDate = Rxn<DateTime>();
  final endDate = Rxn<DateTime>();

  final travelPurpose = ''.obs;

  // Static definition list matching HTML CATS
  static const List<ExpenseCategoryDefinition> allCategoryDefinitions = [
    ExpenseCategoryDefinition(id: 'travel', title: 'Travel', icon: Icons.flight_takeoff_rounded),
    ExpenseCategoryDefinition(id: 'lodging', title: 'Lodging / Hotel', icon: Icons.bed_rounded),
    ExpenseCategoryDefinition(id: 'food', title: 'Food / Meal', icon: Icons.restaurant_rounded),
    ExpenseCategoryDefinition(id: 'da', title: 'Daily Allowance', icon: Icons.calendar_month_rounded),
    ExpenseCategoryDefinition(id: 'fuel', title: 'Fuel', icon: Icons.local_gas_station_rounded),
    ExpenseCategoryDefinition(id: 'local', title: 'Local Conveyance', icon: Icons.directions_car_rounded),
    ExpenseCategoryDefinition(id: 'other', title: 'Other Expenses', icon: Icons.receipt_long_rounded),
  ];

  // Selected Expense Type IDs
  final selectedExpenseTypeIds = <String>[].obs;

  // Dropdown menu expanded state
  final isExpenseDropdownOpen = false.obs;

  // Dynamic Expense Data instances
  final travelData = TravelExpenseData();
  final lodgingData = LodgingExpenseData();
  final foodData = FoodExpenseData();
  final daData = DailyAllowanceExpenseData();
  final fuelData = FuelExpenseData();
  final localData = LocalConveyanceExpenseData();
  final otherData = OtherExpenseData();

  // Section UI states (expanded & error)
  final sectionExpandedState = <String, RxBool>{}.obs;
  final sectionErrorState = <String, RxBool>{}.obs;

  // Validation Error Signals for Form Fields
  final startDateError = false.obs;
  final endDateError = false.obs;
  final expenseTypeError = false.obs;
  final placeError = false.obs;
  final purposeError = false.obs;
  final documentError = false.obs;

  // Dynamic Places to Visit
  final placesToVisit = <String>[''].obs;

  // Document Attachment (Mandatory, Multiple Upload)
  final attachedFiles = <PlatformFile>[].obs;

  @override
  void onInit() {
    super.onInit();
    for (final cat in allCategoryDefinitions) {
      sectionExpandedState[cat.id] = true.obs;
      sectionErrorState[cat.id] = false.obs;
    }
  }

  // --- Display / Formatter Helpers ---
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

  String formatCurrency(double amount) {
    if (amount <= 0) return '₹0';
    return "₹${amount.toStringAsFixed(amount.truncateToDouble() == amount ? 0 : 2)}";
  }

  // Backwards compatibility getter for availableExpenseTypes string list
  List<String> get availableExpenseTypes =>
      allCategoryDefinitions.map((c) => c.title).toList();

  // Backwards compatibility getter for selectedExpenseTypes string list
  List<String> get selectedExpenseTypes => allCategoryDefinitions
      .where((c) => selectedExpenseTypeIds.contains(c.id))
      .map((c) => c.title)
      .toList();

  // Grand Total Calculation across selected categories
  double get estimatedClaimTotal {
    double total = 0.0;
    if (selectedExpenseTypeIds.contains('travel')) total += travelData.calculatedTotal;
    if (selectedExpenseTypeIds.contains('lodging')) total += lodgingData.calculatedTotal;
    if (selectedExpenseTypeIds.contains('food')) total += foodData.calculatedTotal;
    if (selectedExpenseTypeIds.contains('da')) total += daData.calculatedTotal;
    if (selectedExpenseTypeIds.contains('fuel')) total += fuelData.calculatedTotal;
    if (selectedExpenseTypeIds.contains('local')) total += localData.calculatedTotal;
    if (selectedExpenseTypeIds.contains('other')) total += otherData.calculatedTotal;
    return total;
  }

  double getCategorySubtotal(String categoryId) {
    switch (categoryId) {
      case 'travel':
        return travelData.calculatedTotal;
      case 'lodging':
        return lodgingData.calculatedTotal;
      case 'food':
        return foodData.calculatedTotal;
      case 'da':
        return daData.calculatedTotal;
      case 'fuel':
        return fuelData.calculatedTotal;
      case 'local':
        return localData.calculatedTotal;
      case 'other':
        return otherData.calculatedTotal;
      default:
        return 0.0;
    }
  }

  void setTab(int index) {
    selectedTabIndex.value = index;
  }

  void toggleDropdownMenu() {
    isExpenseDropdownOpen.value = !isExpenseDropdownOpen.value;
  }

  void closeDropdownMenu() {
    isExpenseDropdownOpen.value = false;
  }

  void reset() {
    selectedTabIndex.value = 1;
    startDate.value = null;
    endDate.value = null;
    travelPurpose.value = '';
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
    placeError.value = false;
    purposeError.value = false;
    documentError.value = false;

    for (final key in sectionExpandedState.keys) {
      sectionExpandedState[key]?.value = true;
      sectionErrorState[key]?.value = false;
    }
  }

  Future<void> selectStartDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: startDate.value ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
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
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: endDate.value ?? (startDate.value ?? DateTime.now()),
      firstDate: startDate.value ?? DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      endDate.value = picked;
      endDateError.value = false;
    }
  }

  // Pick Date bounded by Start Date and End Date
  Future<void> selectBoundedDate(
    BuildContext context,
    Rxn<DateTime> dateTarget, {
    DateTime? minDate,
  }) async {
    final first = minDate ?? startDate.value ?? DateTime(2000);
    final last = endDate.value ?? DateTime(2100);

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

  // --- Expense Type Methods ---
  void toggleExpenseTypeById(String categoryId) {
    if (selectedExpenseTypeIds.contains(categoryId)) {
      selectedExpenseTypeIds.remove(categoryId);
    } else {
      selectedExpenseTypeIds.add(categoryId);
      sectionExpandedState[categoryId]?.value = true;
      sectionErrorState[categoryId]?.value = false;
    }
    expenseTypeError.value = selectedExpenseTypeIds.isEmpty;
  }

  void toggleExpenseType(String title) {
    final def = allCategoryDefinitions.firstWhereOrNull((c) => c.title == title);
    if (def != null) {
      toggleExpenseTypeById(def.id);
    }
  }

  void removeExpenseType(String title) {
    final def = allCategoryDefinitions.firstWhereOrNull((c) => c.title == title);
    if (def != null) {
      selectedExpenseTypeIds.remove(def.id);
    }
  }

  void toggleSectionExpansion(String categoryId) {
    if (sectionExpandedState.containsKey(categoryId)) {
      sectionExpandedState[categoryId]!.value = !sectionExpandedState[categoryId]!.value;
    }
  }

  // --- Dynamic Place to Visit Methods ---
  void addPlace() {
    placesToVisit.add('');
  }

  void updatePlace(int index, String value) {
    if (index >= 0 && index < placesToVisit.length) {
      placesToVisit[index] = value;
      if (value.trim().isNotEmpty) {
        placeError.value = false;
      }
    }
  }

  void removePlace(int index) {
    if (placesToVisit.length > 1) {
      placesToVisit.removeAt(index);
    } else {
      placesToVisit[0] = '';
    }
  }

  // --- Document Attachment Methods ---
  Future<void> pickDocument() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      );

      if (files.isNotEmpty) {
        for (final file in files) {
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
      if (attachedFiles.isEmpty) {
        documentError.value = true;
      }
    }
  }

  // --- Validation & Submit ---
  bool validateForm() {
    bool ok = true;

    startDateError.value = startDate.value == null;
    if (startDateError.value) ok = false;

    endDateError.value = endDate.value == null ||
        (startDate.value != null && endDate.value!.isBefore(startDate.value!));
    if (endDateError.value) ok = false;

    expenseTypeError.value = selectedExpenseTypeIds.isEmpty;
    if (expenseTypeError.value) ok = false;

    // Check each active expense category section
    for (final id in selectedExpenseTypeIds) {
      bool isCatValid = true;
      switch (id) {
        case 'travel':
          isCatValid = travelData.isValid;
          break;
        case 'lodging':
          isCatValid = lodgingData.isValid;
          break;
        case 'food':
          isCatValid = foodData.isValid;
          break;
        case 'da':
          isCatValid = daData.isValid;
          break;
        case 'fuel':
          isCatValid = fuelData.isValid;
          break;
        case 'local':
          isCatValid = localData.isValid;
          break;
        case 'other':
          isCatValid = otherData.isValid;
          break;
      }

      sectionErrorState[id]?.value = !isCatValid;
      if (!isCatValid) {
        ok = false;
        // Expand invalid section so user sees missing fields
        sectionExpandedState[id]?.value = true;
      }
    }

    final validPlaces = placesToVisit.where((p) => p.trim().isNotEmpty).toList();
    placeError.value = validPlaces.isEmpty;
    if (placeError.value) ok = false;

    purposeError.value = travelPurpose.value.trim().isEmpty;
    if (purposeError.value) ok = false;

    documentError.value = attachedFiles.isEmpty;
    if (documentError.value) ok = false;

    return ok;
  }

  void createPlan() {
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

    if (Get.isRegistered<ExpenseClaimViewModel>()) {
      final historyVm = Get.find<ExpenseClaimViewModel>();
      historyVm.addClaim(
        ClaimModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          tourType: selectedTabIndex.value == 0 ? 'Local' : 'Outstation',
          startDate: startDateText,
          endDate: endDateText,
          travelPurpose: travelPurpose.value.trim(),
          expenseTypes: List.from(selectedExpenseTypes),
          placesToVisit: placesToVisit.where((p) => p.trim().isNotEmpty).toList(),
          documents: attachedFiles.map((f) => f.name).toList(),
          status: 'Pending',
        ),
      );
    }

    Get.back();
    Get.snackbar(
      'Success',
      'Tour plan with claim of ${formatCurrency(estimatedClaimTotal)} submitted successfully ✓',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.shade50,
      colorText: Colors.green.shade900,
      margin: const EdgeInsets.all(12),
    );
  }
}
