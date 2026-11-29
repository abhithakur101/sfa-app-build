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
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(22),
          topRight: Radius.circular(22),
        ),
      ),
      child: SingleChildScrollView(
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

            // Tabs Switcher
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
            const SizedBox(height: 12),

            // Date Selection Row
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
            const SizedBox(height: 10),

            // Travel Purpose
            _buildInputField(
              hint: 'Travel purpose',
              maxLines: 2,
              onChanged: (val) => viewModel.travelPurpose.value = val,
            ),
            const SizedBox(height: 10),

            // Outstation Specific: Places to Visit
            Obx(
              () => viewModel.selectedTabIndex.value == 1
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Places to Visit',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                            color: primaryDarkBlue,
                          ),
                        ),
                        const SizedBox(height: 5),
                        _buildInputField(
                          hint: 'Tap to select cities...',
                          icon: Icons.keyboard_arrow_down_rounded,
                          onTap: () {
                            // Logic for city selection
                          },
                        ),
                        const SizedBox(height: 10),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),

            // Create Plan Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () => viewModel.createPlan(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Create Plan',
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
                                hint.contains('purpose')
                            ? secondaryTextColor
                            : primaryDarkBlue,
                        fontSize: 13,
                        fontWeight: hint.contains('date') || hint.contains('select')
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
