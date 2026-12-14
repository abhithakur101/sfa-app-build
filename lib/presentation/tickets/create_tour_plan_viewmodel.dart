import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../expense_claim/expense_claim_viewmodel.dart';

class CreateTourPlanViewModel extends GetxController {
  final selectedTabIndex = 0.obs; // 0: Local, 1: Outstation

  final startDate = Rxn<DateTime>();
  final endDate = Rxn<DateTime>();

  final travelPurpose = ''.obs;

  // Expense Type (Multi-Select)
  final availableExpenseTypes = const [
    'Travel / Conveyance',
    'Lodging / Hotel',
    'Food / Meals',
    'Daily Allowance',
    'Fuel',
    'Misc / Others',
  ];
  final selectedExpenseTypes = <String>[].obs;

  // Dynamic Places to Visit
  final placesToVisit = <String>[''].obs;

  // Document Attachment (Mandatory, Multiple Upload)
  final attachedFiles = <PlatformFile>[].obs;

  String get startDateText =>
      startDate.value != null ? _formatDate(startDate.value!) : 'Start date';

  String get endDateText =>
      endDate.value != null ? _formatDate(endDate.value!) : 'End date';

  String _formatDate(DateTime date) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return "${date.day.toString().padLeft(2, '0')} ${months[date.month - 1]} ${date.year}";
  }

  void setTab(int index) {
    selectedTabIndex.value = index;
  }

  void reset() {
    startDate.value = null;
    endDate.value = null;
    travelPurpose.value = '';
    selectedExpenseTypes.clear();
    placesToVisit.assignAll(['']);
    attachedFiles.clear();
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
    }
  }

  Future<void> selectEndDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: endDate.value ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      endDate.value = picked;
    }
  }

  // --- Expense Type Methods ---
  void toggleExpenseType(String type) {
    if (selectedExpenseTypes.contains(type)) {
      selectedExpenseTypes.remove(type);
    } else {
      selectedExpenseTypes.add(type);
    }
  }

  void removeExpenseType(String type) {
    selectedExpenseTypes.remove(type);
  }

  // --- Dynamic Place to Visit Methods ---
  void addPlace() {
    placesToVisit.add('');
  }

  void updatePlace(int index, String value) {
    if (index >= 0 && index < placesToVisit.length) {
      placesToVisit[index] = value;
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
    }
  }

  void removeDocument() {
    if (attachedFiles.isNotEmpty) {
      attachedFiles.removeLast();
    }
  }

  // --- Validation & Submit ---
  bool validateForm() {
    if (startDate.value == null) {
      _showValidationError('Please select a Start Date');
      return false;
    }
    if (endDate.value == null) {
      _showValidationError('Please select an End Date');
      return false;
    }
    if (endDate.value!.isBefore(startDate.value!)) {
      _showValidationError('End Date cannot be before Start Date');
      return false;
    }
    if (travelPurpose.value.trim().isEmpty) {
      _showValidationError('Please enter Travel Purpose');
      return false;
    }
    if (selectedExpenseTypes.isEmpty) {
      _showValidationError('Please select at least one Expense Type');
      return false;
    }
    final validPlaces = placesToVisit.where((p) => p.trim().isNotEmpty).toList();
    if (validPlaces.isEmpty) {
      _showValidationError('Please add at least one Place to Visit');
      return false;
    }
    if (attachedFiles.isEmpty) {
      _showValidationError('Please attach at least one supporting document (PDF, JPG, PNG)');
      return false;
    }
    return true;
  }

  void _showValidationError(String message) {
    Get.snackbar(
      'Required Field',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: const Color(0xFFFFF1F2),
      colorText: const Color(0xFF9F1239),
      margin: const EdgeInsets.all(12),
      duration: const Duration(seconds: 3),
    );
  }

  void createPlan() {
    if (!validateForm()) return;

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
      'Expense and claim submitted successfully',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.shade50,
      colorText: Colors.green.shade900,
      margin: const EdgeInsets.all(12),
    );
  }
}
