import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'create_tour_plan_viewmodel.dart';

class CreateTourPlanBottomSheet extends StatelessWidget {
  const CreateTourPlanBottomSheet({super.key});

  static const Color primaryNavy = Color(0xFF17193F);
  static const Color primaryBlue = Color(0xFF4B4BC8);
  static const Color softBlue = Color(0xFFEEF0FF);
  static const Color cardBorderColor = Color(0xFFE6E8F0);
  static const Color fieldBgColor = Color(0xFFF8FAFC);
  static const Color secondaryTextColor = Color(0xFF6B7280);
  static const Color errorRed = Color(0xFFDC2626);

  @override
  Widget build(BuildContext context) {
    final viewModel = Get.find<CreateTourPlanViewModel>();

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.92,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(26),
          topRight: Radius.circular(26),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Grab Handle
            Container(
              margin: const EdgeInsets.only(top: 10, bottom: 4),
              width: 44,
              height: 5,
              decoration: BoxDecoration(
                color: cardBorderColor,
                borderRadius: BorderRadius.circular(5),
              ),
            ),

            // Header Title
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Create Expenses And Claim',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: primaryNavy,
                  ),
                ),
              ),
            ),

            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Segmented Control (Local / Outstation)
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Obx(
                        () => Row(
                          children: [
                            Expanded(
                              child: _buildTabButton(
                                title: 'Local',
                                isSelected: viewModel.selectedTabIndex.value == 0,
                                onTap: () => viewModel.setTab(0),
                              ),
                            ),
                            Expanded(
                              child: _buildTabButton(
                                title: 'Outstation',
                                isSelected: viewModel.selectedTabIndex.value == 1,
                                onTap: () => viewModel.setTab(1),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Date Range Section
                    _buildLabel('Date Range'),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: Obx(
                            () => _buildDateField(
                              context: context,
                              text: viewModel.startDateText,
                              hasValue: viewModel.startDate.value != null,
                              isError: viewModel.startDateError.value,
                              onTap: () => viewModel.selectStartDate(context),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Obx(
                            () => _buildDateField(
                              context: context,
                              text: viewModel.endDateText,
                              hasValue: viewModel.endDate.value != null,
                              isError: viewModel.endDateError.value,
                              onTap: () => viewModel.selectEndDate(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Obx(() {
                      if (viewModel.startDateError.value || viewModel.endDateError.value) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            viewModel.endDateError.value &&
                                    viewModel.startDate.value != null &&
                                    viewModel.endDate.value != null &&
                                    viewModel.endDate.value!.isBefore(viewModel.startDate.value!)
                                ? 'End date must be on or after start date'
                                : 'Required',
                            style: const TextStyle(color: errorRed, fontSize: 11),
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    }),
                    const SizedBox(height: 14),

                    // Multi-Select Expense Type Dropdown Section
                    _buildExpenseTypeDropdown(context, viewModel),
                    const SizedBox(height: 14),

                    // Dynamic Collapsible Expense Sections
                    Obx(
                      () => Column(
                        children: viewModel.selectedExpenseTypeIds.map((id) {
                          final def = CreateTourPlanViewModel.allCategoryDefinitions
                              .firstWhere((c) => c.id == id);
                          return _buildCategorySectionCard(context, viewModel, def);
                        }).toList(),
                      ),
                    ),

                    ///////remover from sagar panse /////

                    // Place to Visit Section

                    const SizedBox(height: 6),
                    Obx(
                      () => Column(
                        children: List.generate(viewModel.placesToVisit.length, (index) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _PlaceInputRow(
                              index: index,
                              initialValue: viewModel.placesToVisit[index],
                              onChanged: (val) => viewModel.updatePlace(index, val),
                              onRemove: () => viewModel.removePlace(index),
                              showRemove: viewModel.placesToVisit.length > 1,
                              isError: viewModel.placeError.value &&
                                  viewModel.placesToVisit[index].trim().isEmpty,
                            ),
                          );
                        }),
                      ),
                    ),
                    Obx(() {
                      if (viewModel.placeError.value) {
                        return const Padding(
                          padding: EdgeInsets.only(bottom: 8),
                          child: Text(
                            'Enter at least one place',
                            style: TextStyle(color: errorRed, fontSize: 11),
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    }),
                    const SizedBox(height: 8),

                    // Travel Purpose Section
                    _buildLabel('Travel Purpose'),
                    const SizedBox(height: 6),
                    Obx(
                      () => TextField(
                        controller: TextEditingController(text: viewModel.travelPurpose.value)
                          ..selection = TextSelection.collapsed(offset: viewModel.travelPurpose.value.length),
                        onChanged: (val) {
                          viewModel.travelPurpose.value = val;
                          if (val.trim().isNotEmpty) viewModel.purposeError.value = false;
                        },
                        maxLines: 3,
                        style: const TextStyle(fontSize: 14, color: primaryNavy),
                        decoration: InputDecoration(
                          hintText: 'Enter travel purpose…',
                          hintStyle: const TextStyle(color: secondaryTextColor, fontSize: 13),
                          fillColor: fieldBgColor,
                          filled: true,
                          contentPadding: const EdgeInsets.all(12),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: viewModel.purposeError.value ? errorRed : cardBorderColor,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(
                              color: viewModel.purposeError.value ? errorRed : cardBorderColor,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: primaryBlue),
                          ),
                        ),
                      ),
                    ),
                    Obx(() {
                      if (viewModel.purposeError.value) {
                        return const Padding(
                          padding: EdgeInsets.only(top: 4, bottom: 8),
                          child: Text(
                            'Required',
                            style: TextStyle(color: errorRed, fontSize: 11),
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    }),
                    const SizedBox(height: 14),

                    // Document Attachment Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: RichText(
                            text: const TextSpan(
                              text: 'Document Attachment ',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: primaryNavy,
                              ),
                              children: [
                                TextSpan(text: '*', style: TextStyle(color: errorRed)),
                                TextSpan(
                                  text: ' (Mandatory)',
                                  style: TextStyle(
                                    fontWeight: FontWeight.normal,
                                    color: secondaryTextColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () => viewModel.pickDocument(),
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                            child: Row(
                              children: const [
                                Icon(Icons.insert_drive_file_outlined, size: 16, color: primaryBlue),
                                SizedBox(width: 4),
                                Text(
                                  '+ Upload',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: primaryBlue,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: () => viewModel.pickDocument(),
                      borderRadius: BorderRadius.circular(14),
                      child: Obx(
                        () => Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                          decoration: BoxDecoration(
                            color: fieldBgColor,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: viewModel.documentError.value ? errorRed : primaryBlue,
                              width: 1.5,
                              style: BorderStyle.solid,
                            ),
                          ),
                          child: Column(
                            children: const [
                              Icon(Icons.cloud_upload_outlined, size: 30, color: primaryBlue),
                              SizedBox(height: 6),
                              Text(
                                'Tap to upload bills, tickets or receipts',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: primaryBlue,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Document List
                    Obx(() {
                      if (viewModel.attachedFiles.isEmpty) {
                        return viewModel.documentError.value
                            ? const Padding(
                                padding: EdgeInsets.only(top: 4),
                                child: Text(
                                  'Attach at least one document',
                                  style: TextStyle(color: errorRed, fontSize: 11),
                                ),
                              )
                            : const SizedBox.shrink();
                      }

                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Column(
                          children: List.generate(viewModel.attachedFiles.length, (index) {
                            final file = viewModel.attachedFiles[index];
                            int sizeKb = 1;
                            if (file.path != null) {
                              try {
                                sizeKb = (File(file.path!).lengthSync() / 1024).round();
                                if (sizeKb < 1) sizeKb = 1;
                              } catch (_) {}
                            }

                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: cardBorderColor),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.insert_drive_file_outlined,
                                      size: 18, color: primaryBlue),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      file.name,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: primaryNavy,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Text(
                                    '$sizeKb KB',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: secondaryTextColor,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  InkWell(
                                    onTap: () => _previewFile(context, file, sizeKb),
                                    child: const Padding(
                                      padding: EdgeInsets.all(4),
                                      child: Icon(Icons.visibility_outlined,
                                          size: 16, color: primaryBlue),
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () => viewModel.removeDocumentAt(index),
                                    child: const Padding(
                                      padding: EdgeInsets.all(4),
                                      child: Icon(Icons.close_rounded,
                                          size: 16, color: secondaryTextColor),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ),
                      );
                    }),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),

            // Footer Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: cardBorderColor)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Estimated claim',
                          style: TextStyle(fontSize: 11, color: secondaryTextColor),
                        ),
                        Obx(
                          () => Text(
                            viewModel.formatCurrency(viewModel.estimatedClaimTotal),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: primaryNavy,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  OutlinedButton(
                    onPressed: () => Get.back(),
                    style: OutlinedButton.styleFrom(
                      backgroundColor: softBlue,
                      foregroundColor: primaryBlue,
                      side: BorderSide.none,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                    ),
                    child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: () => viewModel.createPlan(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryNavy,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                    ),
                    child: const Text('Submit', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Sub-Widgets ---
  Widget _buildLabel(String title, {bool isRequired = true}) {
    return RichText(
      text: TextSpan(
        text: title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: primaryNavy,
        ),
        children: isRequired
            ? const [TextSpan(text: ' *', style: TextStyle(color: errorRed))]
            : [],
      ),
    );
  }

  Widget _buildTabButton({
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? primaryNavy : Colors.transparent,
          borderRadius: BorderRadius.circular(50),
        ),
        alignment: Alignment.center,
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : secondaryTextColor,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildDateField({
    required BuildContext context,
    required String text,
    required bool hasValue,
    required bool isError,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: fieldBgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isError ? errorRed : cardBorderColor),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              text,
              style: TextStyle(
                fontSize: 13,
                color: hasValue ? primaryNavy : secondaryTextColor,
                fontWeight: hasValue ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
            const Icon(Icons.calendar_today_outlined, size: 16, color: primaryBlue),
          ],
        ),
      ),
    );
  }

  // --- Expense Type Multi-Select Dropdown ---
  Widget _buildExpenseTypeDropdown(BuildContext context, CreateTourPlanViewModel viewModel) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: const TextSpan(
            text: 'Expense Type ',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: primaryNavy,
            ),
            children: [
              TextSpan(text: '*', style: TextStyle(color: errorRed)),
              TextSpan(
                text: ' (Select Multiple)',
                style: TextStyle(
                  fontWeight: FontWeight.normal,
                  color: secondaryTextColor,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),

        // Trigger Button
        Obx(() {
          final count = viewModel.selectedExpenseTypeIds.length;
          final titleText = count > 0 ? '$count selected' : 'Select expense types';

          return GestureDetector(
            onTap: () => viewModel.toggleDropdownMenu(),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: fieldBgColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: viewModel.expenseTypeError.value ? errorRed : cardBorderColor,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    titleText,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: count > 0 ? FontWeight.bold : FontWeight.normal,
                      color: count > 0 ? primaryNavy : secondaryTextColor,
                    ),
                  ),
                  Icon(
                    viewModel.isExpenseDropdownOpen.value
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: secondaryTextColor,
                  ),
                ],
              ),
            ),
          );
        }),

        // Dropdown Menu Card
        Obx(() {
          if (!viewModel.isExpenseDropdownOpen.value) {
            return const SizedBox.shrink();
          }

          return Container(
            margin: const EdgeInsets.only(top: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: cardBorderColor),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(20),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: [
                ...CreateTourPlanViewModel.allCategoryDefinitions.map((cat) {
                  return Obx(() {
                    final isChecked = viewModel.selectedExpenseTypeIds.contains(cat.id);
                    return InkWell(
                      onTap: () => viewModel.toggleExpenseTypeById(cat.id),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        decoration: const BoxDecoration(
                          border: Border(bottom: BorderSide(color: cardBorderColor, width: 0.5)),
                        ),
                        child: Row(
                          children: [
                            Checkbox(
                              value: isChecked,
                              onChanged: (_) => viewModel.toggleExpenseTypeById(cat.id),
                              activeColor: primaryBlue,
                              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              visualDensity: VisualDensity.compact,
                            ),
                            const SizedBox(width: 8),
                            Icon(cat.icon, size: 18, color: primaryBlue),
                            const SizedBox(width: 10),
                            Text(
                              cat.title,
                              style: const TextStyle(
                                fontSize: 14,
                                color: primaryNavy,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  });
                }),
                // Done Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => viewModel.closeDropdownMenu(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryNavy,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(13),
                          bottomRight: Radius.circular(13),
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Done', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          );
        }),

        // Selected Removable Chips
        Obx(() {
          if (viewModel.selectedExpenseTypeIds.isEmpty) {
            return viewModel.expenseTypeError.value
                ? const Padding(
                    padding: EdgeInsets.only(top: 4),
                    child: Text(
                      'Select at least one expense type',
                      style: TextStyle(color: errorRed, fontSize: 11),
                    ),
                  )
                : const SizedBox.shrink();
          }

          return Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: viewModel.selectedExpenseTypeIds.map((id) {
                final def = CreateTourPlanViewModel.allCategoryDefinitions
                    .firstWhere((c) => c.id == id);
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: softBlue,
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        def.title,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: primaryBlue,
                        ),
                      ),
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: () => viewModel.toggleExpenseTypeById(id),
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: primaryBlue.withAlpha(30),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close_rounded, size: 12, color: primaryBlue),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          );
        }),
      ],
    );
  }

  // --- Category Section Card Builder ---
  Widget _buildCategorySectionCard(
    BuildContext context,
    CreateTourPlanViewModel viewModel,
    ExpenseCategoryDefinition def,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cardBorderColor),
      ),
      child: Column(
        children: [
          // Header Row
          InkWell(
            onTap: () => viewModel.toggleSectionExpansion(def.id),
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: softBlue,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: primaryBlue,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(def.icon, size: 16, color: Colors.white),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    def.title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: primaryNavy,
                    ),
                  ),
                  const Spacer(),
                  Obx(() {
                    final subtotal = viewModel.getCategorySubtotal(def.id);
                    return subtotal > 0
                        ? Padding(
                            padding: const EdgeInsets.only(right: 6),
                            child: Text(
                              viewModel.formatCurrency(subtotal),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: primaryBlue,
                              ),
                            ),
                          )
                        : const SizedBox.shrink();
                  }),
                  Obx(() {
                    final hasErr = viewModel.sectionErrorState[def.id]?.value ?? false;
                    return hasErr
                        ? Container(
                            margin: const EdgeInsets.only(right: 6),
                            width: 18,
                            height: 18,
                            decoration: const BoxDecoration(
                              color: errorRed,
                              shape: BoxShape.circle,
                            ),
                            alignment: Alignment.center,
                            child: const Text(
                              '!',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          )
                        : const SizedBox.shrink();
                  }),
                  Obx(() {
                    final isExpanded = viewModel.sectionExpandedState[def.id]?.value ?? true;
                    return Icon(
                      isExpanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: secondaryTextColor,
                    );
                  }),
                ],
              ),
            ),
          ),

          // Body Form Fields
          Obx(() {
            final isExpanded = viewModel.sectionExpandedState[def.id]?.value ?? true;
            if (!isExpanded) return const SizedBox.shrink();

            return Padding(
              padding: const EdgeInsets.all(12),
              child: _buildCategoryFormBody(context, viewModel, def.id),
            );
          }),
        ],
      ),
    );
  }

  // --- Category Specific Forms ---
  Widget _buildCategoryFormBody(
    BuildContext context,
    CreateTourPlanViewModel viewModel,
    String categoryId,
  ) {
    switch (categoryId) {
      case 'travel':
        return _buildTravelForm(context, viewModel);
      case 'lodging':
        return _buildLodgingForm(context, viewModel);
      case 'food':
        return _buildFoodForm(context, viewModel);
      case 'da':
        return _buildDailyAllowanceForm(context, viewModel);
      case 'fuel':
        return _buildFuelForm(context, viewModel);
      case 'local':
        return _buildLocalConveyanceForm(context, viewModel);
      case 'other':
        return _buildOtherExpensesForm(context, viewModel);
      default:
        return const SizedBox.shrink();
    }
  }

  // 1. Travel Form
  Widget _buildTravelForm(BuildContext context, CreateTourPlanViewModel viewModel) {
    final d = viewModel.travelData;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildDropdownField(
                label: 'Travel Mode',
                value: d.mode.value,
                options: const ["Flight", "Train", "Bus", "Taxi / Cab", "Personal Vehicle", "Other"],
                onChanged: (val) => d.mode.value = val ?? '',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildDropdownField(
                label: 'Travel Class',
                isRequired: false,
                value: d.travelClass.value,
                options: const [
                  "Economy", "Premium Economy", "Business", "Sleeper",
                  "AC 3 Tier", "AC 2 Tier", "Chair Car", "Not applicable"
                ],
                onChanged: (val) => d.travelClass.value = val ?? '',
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildInputField(
                label: 'From Location',
                hint: 'From location',
                initialValue: d.from.value,
                onChanged: (val) => d.from.value = val,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildInputField(
                label: 'To Location',
                hint: 'To location',
                initialValue: d.to.value,
                onChanged: (val) => d.to.value = val,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Obx(
                () => _buildCategoryDateField(
                  context: context,
                  label: 'Travel Date',
                  date: d.date.value,
                  viewModel: viewModel,
                  onTap: () => viewModel.selectBoundedDate(context, d.date),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildInputField(
                label: 'Travel Amount (₹)',
                hint: '0',
                keyboardType: TextInputType.number,
                initialValue: d.amount.value,
                onChanged: (val) => d.amount.value = val,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _buildInputField(
          label: 'Ticket / Booking Reference',
          isRequired: false,
          hint: 'Ticket / Booking Reference',
          initialValue: d.bookingRef.value,
          onChanged: (val) => d.bookingRef.value = val,
        ),
      ],
    );
  }

  // 2. Lodging Form
  Widget _buildLodgingForm(BuildContext context, CreateTourPlanViewModel viewModel) {
    final d = viewModel.lodgingData;
    return Column(
      children: [
        _buildInputField(
          label: 'Hotel Name',
          hint: 'Hotel Name',
          initialValue: d.hotelName.value,
          onChanged: (val) => d.hotelName.value = val,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildInputField(
                label: 'City / Location',
                hint: 'City / Location',
                initialValue: d.city.value,
                onChanged: (val) => d.city.value = val,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildDropdownField(
                label: 'Room Type',
                value: d.roomType.value,
                options: const ["Single", "Double", "Deluxe", "Suite", "Dormitory"],
                onChanged: (val) => d.roomType.value = val ?? '',
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Obx(
                () => _buildCategoryDateField(
                  context: context,
                  label: 'Check-in Date',
                  date: d.checkInDate.value,
                  viewModel: viewModel,
                  onTap: () => viewModel.selectBoundedDate(context, d.checkInDate),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Obx(
                () => _buildCategoryDateField(
                  context: context,
                  label: 'Check-out Date',
                  date: d.checkOutDate.value,
                  viewModel: viewModel,
                  minDate: d.checkInDate.value,
                  onTap: () => viewModel.selectBoundedDate(
                    context,
                    d.checkOutDate,
                    minDate: d.checkInDate.value,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Obx(
                () => _buildCalcDisplayField(
                  label: 'Number of Nights',
                  value: d.nights > 0 ? '${d.nights} Night${d.nights > 1 ? 's' : ''}' : 'Auto-calculated',
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildInputField(
                label: 'Accommodation Amount (₹)',
                hint: '0',
                keyboardType: TextInputType.number,
                initialValue: d.amount.value,
                onChanged: (val) => d.amount.value = val,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // 3. Food Form
  Widget _buildFoodForm(BuildContext context, CreateTourPlanViewModel viewModel) {
    final d = viewModel.foodData;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildDropdownField(
                label: 'Meal Type',
                value: d.mealType.value,
                options: const ["Breakfast", "Lunch", "Dinner"],
                onChanged: (val) => d.mealType.value = val ?? '',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Obx(
                () => _buildCategoryDateField(
                  context: context,
                  label: 'Expense Date',
                  date: d.date.value,
                  viewModel: viewModel,
                  onTap: () => viewModel.selectBoundedDate(context, d.date),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildInputField(
                label: 'Number of Meals',
                hint: '0',
                keyboardType: TextInputType.number,
                initialValue: d.numberOfMeals.value,
                onChanged: (val) => d.numberOfMeals.value = val,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildInputField(
                label: 'Amount (₹)',
                hint: '0',
                keyboardType: TextInputType.number,
                initialValue: d.amount.value,
                onChanged: (val) => d.amount.value = val,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // 4. Daily Allowance Form
  Widget _buildDailyAllowanceForm(BuildContext context, CreateTourPlanViewModel viewModel) {
    final d = viewModel.daData;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Obx(
                () => _buildCategoryDateField(
                  context: context,
                  label: 'Allowance From',
                  date: d.fromDate.value,
                  viewModel: viewModel,
                  onTap: () => viewModel.selectBoundedDate(context, d.fromDate),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Obx(
                () => _buildCategoryDateField(
                  context: context,
                  label: 'Allowance To',
                  date: d.toDate.value,
                  viewModel: viewModel,
                  minDate: d.fromDate.value,
                  onTap: () => viewModel.selectBoundedDate(
                    context,
                    d.toDate,
                    minDate: d.fromDate.value,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Obx(
                () => _buildCalcDisplayField(
                  label: 'Number of Days',
                  value: d.days > 0 ? '${d.days} Day${d.days > 1 ? 's' : ''}' : 'Auto-calculated',
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildInputField(
                label: 'Daily Allowance (₹ / day)',
                hint: '0',
                keyboardType: TextInputType.number,
                initialValue: d.ratePerDay.value,
                onChanged: (val) => d.ratePerDay.value = val,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Obx(
          () => _buildCalcDisplayField(
            label: 'Total Allowance',
            value: d.calculatedTotal > 0
                ? viewModel.formatCurrency(d.calculatedTotal)
                : 'Auto-calculated',
          ),
        ),
        const SizedBox(height: 10),
        _buildInputField(
          label: 'Purpose / Remarks',
          isRequired: false,
          hint: 'Enter purpose / remarks…',
          maxLines: 2,
          initialValue: d.remarks.value,
          onChanged: (val) => d.remarks.value = val,
        ),
      ],
    );
  }

  // 5. Fuel Form
  Widget _buildFuelForm(BuildContext context, CreateTourPlanViewModel viewModel) {
    final d = viewModel.fuelData;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildDropdownField(
                label: 'Vehicle Type',
                value: d.vehicleType.value,
                options: const ["Two Wheeler", "Four Wheeler"],
                onChanged: (val) => d.vehicleType.value = val ?? '',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildInputField(
                label: 'Vehicle Number',
                hint: 'Vehicle Number',
                initialValue: d.vehicleNumber.value,
                onChanged: (val) => d.vehicleNumber.value = val,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildDropdownField(
                label: 'Fuel Type',
                value: d.fuelType.value,
                options: const ["Petrol", "Diesel", "CNG", "EV Charging"],
                onChanged: (val) => d.fuelType.value = val ?? '',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Obx(
                () => _buildCategoryDateField(
                  context: context,
                  label: 'Expense Date',
                  date: d.date.value,
                  viewModel: viewModel,
                  onTap: () => viewModel.selectBoundedDate(context, d.date),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildInputField(
                label: 'Quantity (Litres / Units)',
                hint: '0',
                keyboardType: TextInputType.number,
                initialValue: d.quantity.value,
                onChanged: (val) => d.quantity.value = val,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildInputField(
                label: 'Rate per Litre / Unit (₹)',
                hint: '0',
                keyboardType: TextInputType.number,
                initialValue: d.ratePerUnit.value,
                onChanged: (val) => d.ratePerUnit.value = val,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Obx(
          () => _buildCalcDisplayField(
            label: 'Total Fuel Amount',
            value: d.calculatedTotal > 0
                ? viewModel.formatCurrency(d.calculatedTotal)
                : 'Auto-calculated',
          ),
        ),
      ],
    );
  }

  // 6. Local Conveyance Form
  Widget _buildLocalConveyanceForm(BuildContext context, CreateTourPlanViewModel viewModel) {
    final d = viewModel.localData;
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildDropdownField(
                label: 'Travel Mode',
                value: d.mode.value,
                options: const ["Auto", "Taxi", "Bus", "Metro", "Other"],
                onChanged: (val) => d.mode.value = val ?? '',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Obx(
                () => _buildCategoryDateField(
                  context: context,
                  label: 'Travel Date',
                  date: d.date.value,
                  viewModel: viewModel,
                  onTap: () => viewModel.selectBoundedDate(context, d.date),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildInputField(
                label: 'From Location',
                hint: 'From location',
                initialValue: d.from.value,
                onChanged: (val) => d.from.value = val,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildInputField(
                label: 'To Location',
                hint: 'To location',
                initialValue: d.to.value,
                onChanged: (val) => d.to.value = val,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _buildInputField(
          label: 'Amount (₹)',
          hint: '0',
          keyboardType: TextInputType.number,
          initialValue: d.amount.value,
          onChanged: (val) => d.amount.value = val,
        ),
      ],
    );
  }

  // 7. Other Expenses Form
  Widget _buildOtherExpensesForm(BuildContext context, CreateTourPlanViewModel viewModel) {
    final d = viewModel.otherData;
    return Column(
      children: [
        _buildInputField(
          label: 'Expense Title',
          hint: 'Expense Title',
          initialValue: d.title.value,
          onChanged: (val) => d.title.value = val,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: Obx(
                () => _buildCategoryDateField(
                  context: context,
                  label: 'Expense Date',
                  date: d.date.value,
                  viewModel: viewModel,
                  onTap: () => viewModel.selectBoundedDate(context, d.date),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildInputField(
                label: 'Amount (₹)',
                hint: '0',
                keyboardType: TextInputType.number,
                initialValue: d.amount.value,
                onChanged: (val) => d.amount.value = val,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        _buildInputField(
          label: 'Description / Purpose',
          hint: 'Enter description / purpose…',
          maxLines: 2,
          initialValue: d.description.value,
          onChanged: (val) => d.description.value = val,
        ),
      ],
    );
  }

  // --- Utility Input Building Helpers ---
  Widget _buildInputField({
    required String label,
    required String hint,
    required ValueChanged<String> onChanged,
    bool isRequired = true,
    String? initialValue,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel(label, isRequired: isRequired),
        const SizedBox(height: 4),
        TextFormField(
          initialValue: initialValue,
          onChanged: onChanged,
          keyboardType: keyboardType,
          maxLines: maxLines,
          style: const TextStyle(fontSize: 13, color: primaryNavy),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: secondaryTextColor, fontSize: 12.5),
            fillColor: fieldBgColor,
            filled: true,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: cardBorderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: cardBorderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: primaryBlue),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
    bool isRequired = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel(label, isRequired: isRequired),
        const SizedBox(height: 4),
        DropdownButtonFormField<String>(
          isExpanded: true,
          initialValue: value.isNotEmpty ? value : null,
          items: options
              .map((opt) => DropdownMenuItem(
                    value: opt,
                    child: Text(
                      opt,
                      style: const TextStyle(fontSize: 12.5, color: primaryNavy),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ))
              .toList(),
          onChanged: onChanged,
          isDense: true,
          style: const TextStyle(fontSize: 12.5, color: primaryNavy),
          decoration: InputDecoration(
            hintText: 'Select',
            hintStyle: const TextStyle(color: secondaryTextColor, fontSize: 12),
            fillColor: fieldBgColor,
            filled: true,
            contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: cardBorderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: cardBorderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: primaryBlue),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryDateField({
    required BuildContext context,
    required String label,
    required DateTime? date,
    required CreateTourPlanViewModel viewModel,
    required VoidCallback onTap,
    DateTime? minDate,
    bool isRequired = true,
  }) {
    final text = date != null ? viewModel.formatDate(date) : 'Select';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel(label, isRequired: isRequired),
        const SizedBox(height: 4),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            decoration: BoxDecoration(
              color: fieldBgColor,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: cardBorderColor),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: date != null ? primaryNavy : secondaryTextColor,
                      fontWeight: date != null ? FontWeight.w600 : FontWeight.normal,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.calendar_today_outlined, size: 14, color: primaryBlue),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCalcDisplayField({
    required String label,
    required String value,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel(label, isRequired: false),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: softBlue,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: primaryBlue.withAlpha(80), style: BorderStyle.solid),
          ),
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: primaryBlue,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFieldLabel(String label, {bool isRequired = true}) {
    return RichText(
      text: TextSpan(
        text: label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: primaryNavy,
        ),
        children: isRequired
            ? const [TextSpan(text: ' *', style: TextStyle(color: errorRed))]
            : [],
      ),
    );
  }

  void _previewFile(BuildContext context, PlatformFile file, int sizeKb) {
    final ext = file.extension?.toLowerCase() ?? '';
    final isImage = ['jpg', 'jpeg', 'png'].contains(ext);

    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      file.name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: primaryNavy,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Get.back(),
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
              Text(
                'Size: $sizeKb KB | Format: ${ext.toUpperCase()}',
                style: const TextStyle(fontSize: 12, color: secondaryTextColor),
              ),
              const SizedBox(height: 12),
              if (isImage && file.path != null && File(file.path!).existsSync())
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 250),
                    child: Image.file(
                      File(file.path!),
                      width: double.infinity,
                      fit: BoxFit.contain,
                    ),
                  ),
                )
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: softBlue,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: const [
                      Icon(Icons.picture_as_pdf_rounded, size: 44, color: primaryBlue),
                      SizedBox(height: 8),
                      Text(
                        'Document Preview Ready',
                        style: TextStyle(fontWeight: FontWeight.bold, color: primaryNavy),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Get.back(),
                  child: const Text('Close', style: TextStyle(color: primaryBlue, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlaceInputRow extends StatefulWidget {
  final int index;
  final String initialValue;
  final ValueChanged<String> onChanged;
  final VoidCallback onRemove;
  final bool showRemove;
  final bool isError;

  const _PlaceInputRow({
    required this.index,
    required this.initialValue,
    required this.onChanged,
    required this.onRemove,
    required this.showRemove,
    this.isError = false,
  });

  @override
  State<_PlaceInputRow> createState() => _PlaceInputRowState();
}

class _PlaceInputRowState extends State<_PlaceInputRow> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void didUpdateWidget(covariant _PlaceInputRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialValue != _controller.text) {
      _controller.text = widget.initialValue;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container();
  }
}
