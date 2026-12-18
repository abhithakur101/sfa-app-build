import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'apply_regularization_viewmodel.dart';

class ApplyRegularizationScreen extends StatelessWidget {
  const ApplyRegularizationScreen({super.key});

  static const Color primaryBlue = Color(0xFF555ABC);
  static const Color primaryDarkBlue = Color(0xFF17193F);
  static const Color primaryLightBlue = Color(0xFFEFF6FF);
  static const Color cardBorderColor = Color(0xFFE6E8F0);
  static const Color secondaryTextColor = Color(0xFF5B6478);
  static const Color pageBgColor = Color(0xFFF4F3F9);

  @override
  Widget build(BuildContext context) {
    final viewModel = Get.find<ApplyRegularizationViewModel>();

    return Scaffold(
      backgroundColor: pageBgColor,
      body: SafeArea(
        child: Column(
          children: [
            // 1. Top Screen Header Bar
            _buildTopHeader(),

            // 2. Main Scrollable Body
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(14),
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Selected Date Card (Tap to pick date)
                    _buildSelectedDateCard(viewModel, context),
                    const SizedBox(height: 12),

                    // Reason Selector
                    const Text('Reason', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: primaryDarkBlue)),
                    const SizedBox(height: 6),
                    _buildReasonDropdown(viewModel),
                    const SizedBox(height: 12),

                    // Correct Login / Logout Time Selectors
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Correct login', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: primaryDarkBlue)),
                              const SizedBox(height: 6),
                              GestureDetector(
                                onTap: () => viewModel.selectLoginTime(context),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8FAFC),
                                    border: Border.all(color: cardBorderColor),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Obx(() => Text(
                                        viewModel.correctLogin.value.isEmpty ? 'Select time' : viewModel.correctLogin.value,
                                        style: TextStyle(
                                          color: viewModel.correctLogin.value.isEmpty ? secondaryTextColor : primaryDarkBlue,
                                          fontWeight: viewModel.correctLogin.value.isEmpty ? FontWeight.normal : FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      )),
                                      const Icon(Icons.access_time_rounded, color: primaryBlue, size: 18),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Correct logout', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: primaryDarkBlue)),
                              const SizedBox(height: 6),
                              GestureDetector(
                                onTap: () => viewModel.selectLogoutTime(context),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8FAFC),
                                    border: Border.all(color: cardBorderColor),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Obx(() => Text(
                                        viewModel.correctLogout.value.isEmpty ? 'Select time' : viewModel.correctLogout.value,
                                        style: TextStyle(
                                          color: viewModel.correctLogout.value.isEmpty ? secondaryTextColor : primaryDarkBlue,
                                          fontWeight: viewModel.correctLogout.value.isEmpty ? FontWeight.normal : FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      )),
                                      const Icon(Icons.access_time_rounded, color: primaryBlue, size: 18),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Note (optional)
                    const Text('Note (optional)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: primaryDarkBlue)),
                    const SizedBox(height: 6),
                    TextField(
                      maxLines: 3,
                      style: const TextStyle(fontSize: 13, color: primaryDarkBlue),
                      onChanged: (val) => viewModel.note.value = val,
                      decoration: InputDecoration(
                        hintText: 'Add supporting details...',
                        hintStyle: const TextStyle(color: secondaryTextColor, fontSize: 13),
                        contentPadding: const EdgeInsets.all(12),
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
                          borderSide: const BorderSide(color: primaryBlue, width: 1.5),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Warning Box
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF4D6),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFFFE082)),
                      ),
                      child: Row(
                        children: const [
                          Icon(Icons.info_outline_rounded, color: Color(0xFF8A5D00), size: 18),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Your manager will review this correction. Submitted details cannot be edited.',
                              style: TextStyle(color: Color(0xFF8A5D00), fontSize: 11.5, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Submit Button
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: Obx(() => ElevatedButton(
                        onPressed: viewModel.isLoading.value ? null : () => viewModel.submitRequest(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryBlue,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: viewModel.isLoading.value
                            ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : const Text(
                                'Submit Request',
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                              ),
                      )),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- 1. Top Screen Header Bar ---
  Widget _buildTopHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [primaryDarkBlue, primaryBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () => Get.back(),
            child: const Icon(
              Icons.chevron_left_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: const [
                Text(
                  'Regularize Attendance',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 1),
                Text(
                  'Correct a missed or incorrect entry',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 11.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedDateCard(ApplyRegularizationViewModel viewModel, BuildContext context) {
    return GestureDetector(
      onTap: () => viewModel.selectDate(context),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: primaryLightBlue,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: cardBorderColor),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.calendar_today_outlined, color: primaryBlue, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Selected date', style: TextStyle(color: secondaryTextColor, fontSize: 11)),
                  const SizedBox(height: 1),
                  Obx(() => Text(
                    viewModel.date.value,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5, color: primaryDarkBlue),
                  )),
                ],
              ),
            ),
            const Icon(Icons.edit_calendar_outlined, color: primaryBlue, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildReasonDropdown(ApplyRegularizationViewModel viewModel) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        border: Border.all(color: cardBorderColor),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Obx(() => DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: viewModel.reason.value,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: primaryBlue, size: 22),
          items: viewModel.reasonsList.map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(
                value,
                style: const TextStyle(fontSize: 13.5, color: primaryDarkBlue, fontWeight: FontWeight.w500),
              ),
            );
          }).toList(),
          onChanged: (String? newValue) {
            if (newValue != null) viewModel.reason.value = newValue;
          },
        ),
      )),
    );
  }
}
