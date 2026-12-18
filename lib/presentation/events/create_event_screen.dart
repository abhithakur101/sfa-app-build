import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'create_event_viewmodel.dart';

class CreateEventScreen extends StatelessWidget {
  const CreateEventScreen({super.key});

  static const Color primaryBlue = Color(0xFF555ABC);
  static const Color primaryDarkBlue = Color(0xFF17193F);
  static const Color primaryLightBlue = Color(0xFFEFF6FF);
  static const Color cardBorderColor = Color(0xFFE6E8F0);
  static const Color secondaryTextColor = Color(0xFF5B6478);
  static const Color pageBgColor = Color(0xFFF4F3F9);

  @override
  Widget build(BuildContext context) {
    final viewModel = Get.find<CreateEventViewModel>();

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
                    // Event Date
                    _buildField(
                      label: 'Event Date',
                      hint: 'Select event date',
                      suffixIcon: Icons.calendar_month_outlined,
                      onTap: () async {
                        final date = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now(),
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2100),
                          builder: (context, child) {
                            return Theme(
                              data: Theme.of(context).copyWith(
                                colorScheme: const ColorScheme.light(
                                  primary: primaryBlue,
                                  onPrimary: Colors.white,
                                  onSurface: primaryDarkBlue,
                                ),
                              ),
                              child: child!,
                            );
                          },
                        );
                        if (date != null) viewModel.setDate(date);
                      },
                      controller: TextEditingController(text: viewModel.formattedDate),
                      readOnly: true,
                    ),
                    const SizedBox(height: 10),

                    // Event Type
                    _buildField(
                      label: 'Event Type',
                      hint: 'Select event type',
                      suffixIcon: Icons.keyboard_arrow_down_rounded,
                    ),
                    const SizedBox(height: 10),

                    // Search Partner
                    _buildField(
                      label: 'Partner / Customer',
                      hint: 'Search partner / customer...',
                      suffixIcon: Icons.search_rounded,
                    ),
                    const SizedBox(height: 10),

                    // Venue
                    _buildField(
                      label: 'Venue',
                      hint: 'Enter event venue location',
                    ),
                    const SizedBox(height: 10),

                    // Remark
                    _buildField(
                      label: 'Remark *',
                      hint: 'Enter remarks or notes',
                      maxLines: 2,
                      suffixIcon: Icons.mic_none_outlined,
                    ),
                    const SizedBox(height: 10),

                    // Expected Invitees
                    _buildField(
                      label: 'Expected invitees *',
                      hint: 'Expected number of invitees',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 10),

                    // Budget
                    _buildField(
                      label: '₹ Budget per invitee *',
                      hint: 'Budget per invitee (₹)',
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 12),

                    // Shared with partner Switch Card
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: cardBorderColor),
                        boxShadow: const [
                          BoxShadow(
                            color: Color.fromRGBO(106, 63, 214, 0.04),
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Shared with partner',
                            style: TextStyle(
                              fontSize: 13.5,
                              color: primaryDarkBlue,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Obx(
                            () => Transform.scale(
                              scale: 0.85,
                              child: Switch(
                                value: viewModel.isSharedWithPartner.value,
                                onChanged: viewModel.toggleSharedWithPartner,
                                activeTrackColor: primaryBlue,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Event Photos
                    const Text(
                      'Event Photos',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        color: primaryDarkBlue,
                      ),
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: () {
                        // Photo picker logic
                      },
                      child: Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: primaryLightBlue,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: primaryBlue.withValues(alpha: 0.6), width: 1.2),
                        ),
                        child: const Icon(Icons.add_a_photo_outlined, color: primaryBlue, size: 22),
                      ),
                    ),

                    const SizedBox(height: 18),

                    // Submit Button
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () {
                          Get.back();
                          Get.snackbar('Success', 'Event created successfully!');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryBlue,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Submit Event',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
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
                  'Create Event',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 1),
                Text(
                  'Fill details to plan a meeting or exhibition',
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

  Widget _buildField({
    required String label,
    required String hint,
    IconData? suffixIcon,
    VoidCallback? onTap,
    TextEditingController? controller,
    bool readOnly = false,
    int maxLines = 1,
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.bold,
            color: primaryDarkBlue,
          ),
        ),
        const SizedBox(height: 5),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: cardBorderColor),
          ),
          child: TextField(
            controller: controller,
            readOnly: readOnly,
            onTap: onTap,
            maxLines: maxLines,
            keyboardType: keyboardType,
            style: const TextStyle(fontSize: 13.5, color: primaryDarkBlue),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: secondaryTextColor, fontSize: 13),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              border: InputBorder.none,
              isDense: true,
              suffixIcon: suffixIcon != null
                  ? Icon(suffixIcon, color: primaryBlue, size: 20)
                  : null,
            ),
          ),
        ),
      ],
    );
  }
}
