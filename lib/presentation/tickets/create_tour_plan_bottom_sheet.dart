import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'create_tour_plan_viewmodel.dart';

class CreateTourPlanBottomSheet extends StatelessWidget {
  const CreateTourPlanBottomSheet({super.key});

  static const Color primaryBlue = Color(0xFF555ABC);
  static const Color primaryDarkBlue = Color(0xFF17193F);
  static const Color primaryLightBlue = Color(0xFFEFF6FF);
  static const Color cardBorderColor = Color(0xFFE6E8F0);
  static const Color secondaryTextColor = Color(0xFF5B6478);

  @override
  Widget build(BuildContext context) {
    final viewModel = Get.find<CreateTourPlanViewModel>();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(22),
          topRight: Radius.circular(22),
        ),
      ),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle bar
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: cardBorderColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Title
            const Text(
              'Create Tour Plan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: primaryDarkBlue,
              ),
            ),
            const SizedBox(height: 12),

            // Tabs Switcher (Local / Outstation)
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Obx(
                () => Row(
                  children: [
                    Expanded(
                      child: _buildTabItem(
                        title: 'Local',
                        isSelected: viewModel.selectedTabIndex.value == 0,
                        onTap: () => viewModel.setTab(0),
                      ),
                    ),
                    Expanded(
                      child: _buildTabItem(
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

            // Section: Dates
            _buildSectionLabel('Date Range *'),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Obx(
                    () => _buildInputField(
                      hint: viewModel.startDateText,
                      icon: Icons.calendar_today_outlined,
                      onTap: () => viewModel.selectStartDate(context),
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6),
                  child: Text('—', style: TextStyle(color: secondaryTextColor, fontWeight: FontWeight.bold)),
                ),
                Expanded(
                  child: Obx(
                    () => _buildInputField(
                      hint: viewModel.endDateText,
                      icon: Icons.calendar_today_outlined,
                      onTap: () => viewModel.selectEndDate(context),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Section: Expense Type (Multi-Select)
            _buildSectionLabel('Expense Type * (Select Multiple)'),
            const SizedBox(height: 6),
            Obx(
              () => Wrap(
                spacing: 8,
                runSpacing: 8,
                children: viewModel.availableExpenseTypes.map((type) {
                  final isSelected = viewModel.selectedExpenseTypes.contains(type);
                  return FilterChip(
                    label: Text(
                      type,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        color: isSelected ? Colors.white : primaryDarkBlue,
                      ),
                    ),
                    selected: isSelected,
                    onSelected: (_) => viewModel.toggleExpenseType(type),
                    backgroundColor: const Color(0xFFF8FAFC),
                    selectedColor: primaryBlue,
                    checkmarkColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: isSelected ? primaryBlue : cardBorderColor,
                      ),
                    ),
                    showCheckmark: true,
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 14),

            // Section: Places to Visit (Dynamic)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSectionLabel('Place to Visit *'),
                InkWell(
                  onTap: () => viewModel.addPlace(),
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.add_circle_outline_rounded, size: 16, color: primaryBlue),
                        SizedBox(width: 4),
                        Text(
                          'Add Place',
                          style: TextStyle(
                            fontSize: 12.5,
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
            Obx(
              () => Column(
                children: List.generate(viewModel.placesToVisit.length, (index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: _PlaceInputRow(
                      key: ValueKey('place_$index'),
                      index: index,
                      initialValue: viewModel.placesToVisit[index],
                      onChanged: (val) => viewModel.updatePlace(index, val),
                      onRemove: () => viewModel.removePlace(index),
                      showRemove: viewModel.placesToVisit.length > 1,
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 8),

            // Section: Travel Purpose
            _buildSectionLabel('Travel Purpose *'),
            const SizedBox(height: 6),
            _buildInputField(
              hint: 'Enter travel purpose...',
              maxLines: 2,
              onChanged: (val) => viewModel.travelPurpose.value = val,
            ),
            const SizedBox(height: 14),

            // Section: Document Attachment (Mandatory, Multiple Upload)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: _buildSectionLabel('Document Attachment * (Mandatory)'),
                ),
                InkWell(
                  onTap: () => viewModel.pickDocument(),
                  borderRadius: BorderRadius.circular(12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.upload_file_rounded, size: 16, color: primaryBlue),
                        SizedBox(width: 4),
                        Text(
                          '+ Upload',
                          style: TextStyle(
                            fontSize: 12.5,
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

            // Upload Box / File List
            Obx(() {
              if (viewModel.attachedFiles.isEmpty) {
                return InkWell(
                  onTap: () => viewModel.pickDocument(),
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: cardBorderColor,
                        style: BorderStyle.solid,
                      ),
                    ),
                    child: Column(
                      children: const [
                        Icon(Icons.cloud_upload_outlined, size: 28, color: primaryBlue),
                        SizedBox(height: 4),
                        Text(
                          'Tap to attach document(s) *',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: primaryDarkBlue,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'At least one document is required (PDF, JPG, PNG)',
                          style: TextStyle(fontSize: 11, color: secondaryTextColor),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return Column(
                children: [
                  ...List.generate(viewModel.attachedFiles.length, (index) {
                    final file = viewModel.attachedFiles[index];
                    int sizeInBytes = 0;
                    if (file.path != null) {
                      try {
                        sizeInBytes = File(file.path!).lengthSync();
                      } catch (_) {}
                    }
                    final sizeKb = (sizeInBytes / 1024).toStringAsFixed(1);
                    final ext = file.extension?.toLowerCase() ?? '';
                    final isImage = ['jpg', 'jpeg', 'png'].contains(ext);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: primaryLightBlue,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: primaryBlue.withAlpha(76)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: primaryBlue.withAlpha(30),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                isImage ? Icons.image_outlined : Icons.picture_as_pdf_outlined,
                                color: primaryBlue,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    file.name,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: primaryDarkBlue,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    '$sizeKb KB • ${ext.toUpperCase()}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: secondaryTextColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () => _previewFile(file, sizeKb, isImage),
                              icon: const Icon(Icons.visibility_outlined, size: 20, color: primaryBlue),
                              tooltip: 'Preview File',
                            ),
                            IconButton(
                              onPressed: () => viewModel.removeDocumentAt(index),
                              icon: const Icon(Icons.delete_outline_rounded, size: 20, color: Colors.red),
                              tooltip: 'Remove File',
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                  const SizedBox(height: 4),
                  OutlinedButton.icon(
                    onPressed: () => viewModel.pickDocument(),
                    icon: const Icon(Icons.add_rounded, size: 16),
                    label: const Text('Add Another Document', style: TextStyle(fontSize: 12.5)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: primaryBlue,
                      side: const BorderSide(color: primaryBlue),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                    ),
                  ),
                ],
              );
            }),
            const SizedBox(height: 20),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () => viewModel.createPlan(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryDarkBlue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Create Expense and Claim',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  void _previewFile(PlatformFile file, String sizeKb, bool isImage) {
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
                        color: primaryDarkBlue,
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
                'Size: $sizeKb KB | Format: ${file.extension?.toUpperCase() ?? 'N/A'}',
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
                    color: primaryLightBlue,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: const [
                      Icon(Icons.picture_as_pdf_rounded, size: 48, color: primaryBlue),
                      SizedBox(height: 8),
                      Text(
                        'Document Preview Ready',
                        style: TextStyle(fontWeight: FontWeight.bold, color: primaryDarkBlue),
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

  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.bold,
        color: primaryDarkBlue,
      ),
    );
  }

  Widget _buildTabItem({
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? primaryDarkBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
        ),
        alignment: Alignment.center,
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : secondaryTextColor,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            fontSize: 12.5,
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required String hint,
    IconData? icon,
    VoidCallback? onTap,
    int maxLines = 1,
    Function(String)? onChanged,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: cardBorderColor),
        ),
        child: Row(
          crossAxisAlignment: maxLines > 1
              ? CrossAxisAlignment.start
              : CrossAxisAlignment.center,
          children: [
            Expanded(
              child: maxLines == 1
                  ? Text(
                      hint,
                      style: TextStyle(
                        color:
                            hint.contains('date') ||
                                hint.contains('select') ||
                                hint.contains('purpose') ||
                                hint.contains('Enter')
                            ? secondaryTextColor
                            : primaryDarkBlue,
                        fontSize: 13,
                        fontWeight: hint.contains('date') || hint.contains('select') || hint.contains('Enter')
                            ? FontWeight.normal
                            : FontWeight.w500,
                      ),
                    )
                  : TextField(
                      maxLines: maxLines,
                      onChanged: onChanged,
                      style: const TextStyle(fontSize: 13, color: primaryDarkBlue),
                      decoration: InputDecoration(
                        hintText: hint,
                        hintStyle: const TextStyle(
                          color: secondaryTextColor,
                          fontSize: 13,
                        ),
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
            ),
            if (icon != null) ...[
              const SizedBox(width: 6),
              Icon(icon, size: 18, color: primaryBlue),
            ],
          ],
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

  const _PlaceInputRow({
    super.key,
    required this.index,
    required this.initialValue,
    required this.onChanged,
    required this.onRemove,
    required this.showRemove,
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: CreateTourPlanBottomSheet.cardBorderColor),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.location_on_outlined,
            size: 18,
            color: CreateTourPlanBottomSheet.primaryBlue,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _controller,
              onChanged: widget.onChanged,
              style: const TextStyle(
                fontSize: 13,
                color: CreateTourPlanBottomSheet.primaryDarkBlue,
              ),
              decoration: InputDecoration(
                hintText: 'Enter place name (e.g. City / Branch)...',
                hintStyle: const TextStyle(
                  color: CreateTourPlanBottomSheet.secondaryTextColor,
                  fontSize: 12.5,
                ),
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 6),
              ),
            ),
          ),
          if (widget.showRemove) ...[
            const SizedBox(width: 4),
            InkWell(
              onTap: widget.onRemove,
              borderRadius: BorderRadius.circular(12),
              child: const Padding(
                padding: EdgeInsets.all(4.0),
                child: Icon(
                  Icons.remove_circle_outline_rounded,
                  size: 18,
                  color: Colors.redAccent,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
