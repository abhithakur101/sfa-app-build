import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/colors/app_colors.dart';
import 'create_event_viewmodel.dart';

class CreateEventScreen extends StatelessWidget {
  const CreateEventScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = Get.find<CreateEventViewModel>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leadingWidth: 48,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            icon: Container(
              padding: const EdgeInsets.all(7),
              decoration: const BoxDecoration(
                color: Color(0xFFF3F4F6),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.arrow_back_ios_new, color: AppColors.textPrimary, size: 14),
            ),
            onPressed: () => Get.back(),
          ),
        ),
        titleSpacing: 0,
        title: const Text(
          'Create Event',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(2),
          child: Container(color: AppColors.sfaBlue, height: 2),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Event Date
            _buildField(
              label: 'Event Date',
              hint: 'Event Date',
              suffixIcon: Icons.calendar_month_outlined,
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime(2100),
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
              hint: 'Event Type',
              suffixIcon: Icons.keyboard_arrow_down,
            ),
            const SizedBox(height: 10),

            // Search Partner
            _buildField(
              label: 'Search partner / customer...',
              hint: 'Search partner / customer...',
            ),
            const SizedBox(height: 10),

            // Venue
            _buildField(label: 'Venue', hint: 'Venue'),
            const SizedBox(height: 10),

            // Remark
            _buildField(
              label: 'Remark *',
              hint: 'Remark *',
              maxLines: 2,
              suffixIcon: Icons.mic_none_outlined,
              isRemark: true,
            ),
            const SizedBox(height: 10),

            // Expected Invitees
            _buildField(
              label: 'Expected invitees *',
              hint: 'Expected invitees *',
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 10),

            // Budget
            _buildField(
              label: '₹ Budget per invitee *',
              hint: '₹ Budget per invitee *',
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),

            // Shared with partner Switch
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Shared with partner',
                    style: TextStyle(
                      fontSize: 13.5,
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Obx(
                    () => Transform.scale(
                      scale: 0.85,
                      child: Switch(
                        value: viewModel.isSharedWithPartner.value,
                        onChanged: viewModel.toggleSharedWithPartner,
                        activeThumbColor: AppColors.sfaBlue,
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
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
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
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade300),
                ),
                child: const Icon(Icons.add, color: Colors.grey, size: 22),
              ),
            ),

            const SizedBox(height: 20),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 42,
              child: ElevatedButton(
                onPressed: () {
                  // Submit logic
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.sfaBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text(
                  'Submit Event',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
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
    bool isRemark = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: TextField(
            controller: controller,
            readOnly: readOnly,
            onTap: onTap,
            maxLines: maxLines,
            keyboardType: keyboardType,
            style: const TextStyle(fontSize: 13.5),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13.5),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 8,
              ),
              border: InputBorder.none,
              isDense: true,
              suffixIcon: suffixIcon != null
                  ? Icon(suffixIcon, color: Colors.grey.shade400, size: 18)
                  : null,
            ),
          ),
        ),
      ],
    );
  }
}
