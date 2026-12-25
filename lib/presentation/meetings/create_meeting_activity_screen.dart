import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'meeting_activity_viewmodel.dart';

class CreateMeetingActivityScreen extends StatefulWidget {
  const CreateMeetingActivityScreen({super.key});

  @override
  State<CreateMeetingActivityScreen> createState() => _CreateMeetingActivityScreenState();
}

class _CreateMeetingActivityScreenState extends State<CreateMeetingActivityScreen> {
  late final MeetingActivityViewModel viewModel;
  late final TextEditingController subjectController;
  late final TextEditingController descriptionController;

  static const Color primaryBlue = Color(0xFF555ABC);
  static const Color primaryDarkBlue = Color(0xFF17193F);
  static const Color cardBorderColor = Color(0xFFE6E8F0);
  static const Color secondaryTextColor = Color(0xFF5B6478);
  static const Color pageBgColor = Color(0xFFF4F3F9);

  @override
  void initState() {
    super.initState();
    viewModel = Get.find<MeetingActivityViewModel>();
    viewModel.resetForm();
    subjectController = TextEditingController();
    descriptionController = TextEditingController();
  }

  @override
  void dispose() {
    subjectController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBgColor,
      body: SafeArea(
        child: Column(
          children: [
            // 1. Top Screen Header Bar
            _buildTopHeader(),

            // 2. Form Body
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Attendance Warning Banner
                    Obx(() {
                      if (viewModel.attendanceWarningMessage.value.isNotEmpty) {
                        return Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFEF2F2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFFCA5A5)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 24),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  viewModel.attendanceWarningMessage.value,
                                  style: const TextStyle(
                                    color: Colors.red,
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    }),

                    // Form Container Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: cardBorderColor),
                        boxShadow: const [
                          BoxShadow(
                            color: Color.fromRGBO(0, 0, 0, 0.02),
                            blurRadius: 8,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Read-Only Meeting Date Field
                          _buildFieldLabel('Meeting Date (Today)', isRequired: true),
                          const SizedBox(height: 6),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3F4F6),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: cardBorderColor),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Obx(() => Text(
                                      viewModel.todayDateStr.value,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.bold,
                                        color: primaryDarkBlue,
                                      ),
                                    )),
                                const Icon(Icons.lock_outline_rounded, size: 16, color: secondaryTextColor),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Start Time & End Time Pickers
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildFieldLabel('Start Time (HH:mm)', isRequired: true),
                                    const SizedBox(height: 6),
                                    Obx(() => _buildTimePickerBox(
                                          context: context,
                                          time: viewModel.startTime.value,
                                          placeholder: 'Select Time',
                                          onTimePicked: (t) => viewModel.setStartTime(t),
                                        )),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildFieldLabel('End Time (HH:mm)', isRequired: true),
                                    const SizedBox(height: 6),
                                    Obx(() => _buildTimePickerBox(
                                          context: context,
                                          time: viewModel.endTime.value,
                                          placeholder: 'Select Time',
                                          onTimePicked: (t) => viewModel.setEndTime(t),
                                        )),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Meeting Mode Choice
                          _buildFieldLabel('Meeting Mode', isRequired: true),
                          const SizedBox(height: 8),
                          Obx(() => Row(
                                children: [
                                  Expanded(
                                    child: _buildModeChoiceChip(
                                      'Office',
                                      'OFFICE',
                                      viewModel.selectedMode.value == 'OFFICE',
                                      () => viewModel.setMode('OFFICE'),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: _buildModeChoiceChip(
                                      'Online',
                                      'ONLINE',
                                      viewModel.selectedMode.value == 'ONLINE',
                                      () => viewModel.setMode('ONLINE'),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: _buildModeChoiceChip(
                                      'Other',
                                      'OTHER',
                                      viewModel.selectedMode.value == 'OTHER',
                                      () => viewModel.setMode('OTHER'),
                                    ),
                                  ),
                                ],
                              )),
                          const SizedBox(height: 16),

                          // Subject Field
                          _buildFieldLabel('Subject', isRequired: true),
                          const SizedBox(height: 6),
                          TextField(
                            controller: subjectController,
                            onChanged: (val) => viewModel.subject.value = val,
                            maxLength: 150,
                            decoration: InputDecoration(
                              hintText: 'Enter meeting subject / title',
                              hintStyle: const TextStyle(fontSize: 12.5, color: secondaryTextColor),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
                          const SizedBox(height: 12),

                          // Remarks / Description Field
                          _buildFieldLabel('Remarks / Description', isRequired: false),
                          const SizedBox(height: 6),
                          TextField(
                            controller: descriptionController,
                            onChanged: (val) => viewModel.description.value = val,
                            maxLength: 1000,
                            maxLines: 4,
                            decoration: InputDecoration(
                              hintText: 'Enter optional meeting remarks or notes',
                              hintStyle: const TextStyle(fontSize: 12.5, color: secondaryTextColor),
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
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Validation Error Banner
                    Obx(() {
                      if (viewModel.formValidationError.value.isNotEmpty) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFEF2F2),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFFFCA5A5)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline_rounded, color: Colors.red, size: 20),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    viewModel.formValidationError.value,
                                    style: const TextStyle(color: Colors.red, fontSize: 12.5, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }
                      return const SizedBox.shrink();
                    }),

                    // Action Buttons (Save Meeting / Cancel)
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              viewModel.resetForm();
                              Get.back();
                            },
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              side: const BorderSide(color: cardBorderColor),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text(
                              'Cancel',
                              style: TextStyle(color: secondaryTextColor, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: Obx(() {
                            final canSave = viewModel.canCreateMeeting.value && !viewModel.isSaving.value;
                            return ElevatedButton(
                              onPressed: canSave
                                  ? () async {
                                      final success = await viewModel.submitCreateMeetingForm();
                                      if (success) {
                                        Get.back();
                                        Get.snackbar(
                                          'Meeting Saved',
                                          'Meeting activity was recorded successfully.',
                                          backgroundColor: const Color(0xFF059669),
                                          colorText: Colors.white,
                                          margin: const EdgeInsets.all(12),
                                          borderRadius: 10,
                                        );
                                      }
                                    }
                                  : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryBlue,
                                disabledBackgroundColor: Colors.grey.shade300,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              child: viewModel.isSaving.value
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                    )
                                  : const Text(
                                      'Save Meeting',
                                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                                    ),
                            );
                          }),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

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
            onTap: () {
              viewModel.resetForm();
              Get.back();
            },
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
                  'Record Meeting Activity',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 1),
                Text(
                  'Record internal meeting details',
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

  Widget _buildFieldLabel(String label, {bool isRequired = false}) {
    return Row(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.bold,
            color: primaryDarkBlue,
          ),
        ),
        if (isRequired)
          const Text(
            ' *',
            style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
          ),
      ],
    );
  }

  Widget _buildTimePickerBox({
    required BuildContext context,
    required TimeOfDay? time,
    required String placeholder,
    required ValueChanged<TimeOfDay> onTimePicked,
  }) {
    final String timeStr;
    if (time != null) {
      final hour = time.hour.toString().padLeft(2, '0');
      final minute = time.minute.toString().padLeft(2, '0');
      timeStr = '$hour:$minute';
    } else {
      timeStr = placeholder;
    }

    return GestureDetector(
      onTap: () async {
        final picked = await showTimePicker(
          context: context,
          initialTime: time ?? TimeOfDay.now(),
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
              child: child!,
            );
          },
        );
        if (picked != null) {
          onTimePicked(picked);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: cardBorderColor),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              timeStr,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: time != null ? FontWeight.bold : FontWeight.w500,
                color: time != null ? primaryDarkBlue : secondaryTextColor,
              ),
            ),
            const Icon(Icons.access_time_rounded, size: 18, color: primaryBlue),
          ],
        ),
      ),
    );
  }

  Widget _buildModeChoiceChip(
    String label,
    String modeCode,
    bool isSelected,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? primaryBlue : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? primaryBlue : cardBorderColor,
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              color: isSelected ? Colors.white : secondaryTextColor,
            ),
          ),
        ),
      ),
    );
  }
}
