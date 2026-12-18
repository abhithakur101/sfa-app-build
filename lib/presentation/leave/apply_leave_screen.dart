import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'apply_leave_viewmodel.dart';
import '../../data/models/leave_models.dart';

class ApplyLeaveScreen extends StatelessWidget {
  const ApplyLeaveScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = Get.find<ApplyLeaveViewModel>();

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
              child: const Icon(Icons.arrow_back_ios_new, color: Colors.black, size: 14),
            ),
            onPressed: () => Get.back(),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Apply Leave',
              style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 17),
            ),
            Text(
              'New leave request',
              style: TextStyle(color: Colors.grey, fontSize: 11),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Leave Type Dropdown (Dynamic)
            const Text('Leave type', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
            const SizedBox(height: 5),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Obx(() {
                if (viewModel.isFetchingLeaveTypes.value) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12.0),
                    child: Center(
                      child: SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF555ABC)),
                      ),
                    ),
                  );
                }

                if (viewModel.leaveTypesList.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12.0),
                    child: Text('No leave types available', style: TextStyle(color: Colors.grey, fontSize: 13.5)),
                  );
                }

                return DropdownButtonHideUnderline(
                  child: DropdownButton<LeaveType>(
                    value: viewModel.selectedLeaveType.value,
                    isExpanded: true,
                    icon: const Icon(Icons.keyboard_arrow_down, color: Colors.grey, size: 20),
                    style: const TextStyle(color: Colors.black, fontSize: 13.5),
                    items: viewModel.leaveTypesList.map((LeaveType type) {
                      return DropdownMenuItem<LeaveType>(
                        value: type,
                        child: Row(
                          children: [
                            Text(type.name, style: const TextStyle(fontWeight: FontWeight.w500)),
                            if (!type.isPaid)
                              Container(
                                margin: const EdgeInsets.only(left: 6),
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                decoration: BoxDecoration(
                                  color: Colors.orange.shade50,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: const Text(
                                  'Unpaid',
                                  style: TextStyle(color: Colors.orange, fontSize: 10, fontWeight: FontWeight.bold),
                                ),
                              ),
                          ],
                        ),
                      );
                    }).toList(),
                    onChanged: (LeaveType? newValue) {
                      if (newValue != null) {
                        viewModel.selectedLeaveType.value = newValue;
                      }
                    },
                  ),
                );
              }),
            ),
            const SizedBox(height: 10),

            // Dates
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('From date', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
                      const SizedBox(height: 5),
                      GestureDetector(
                        onTap: () => viewModel.selectFromDate(context),
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Obx(() => Text(
                                viewModel.fromDate.value == null
                                    ? 'Select'
                                    : DateFormat('dd MMM yyyy').format(viewModel.fromDate.value!),
                                style: TextStyle(color: viewModel.fromDate.value == null ? Colors.grey : Colors.black, fontSize: 13.5),
                              )),
                              const Icon(Icons.calendar_today_outlined, color: Colors.grey, size: 16),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('To date', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
                      const SizedBox(height: 5),
                      GestureDetector(
                        onTap: () => viewModel.selectToDate(context),
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Obx(() => Text(
                                viewModel.toDate.value == null
                                    ? 'Select'
                                    : DateFormat('dd MMM yyyy').format(viewModel.toDate.value!),
                                style: TextStyle(color: viewModel.toDate.value == null ? Colors.grey : Colors.black, fontSize: 13.5),
                              )),
                              const Icon(Icons.calendar_today_outlined, color: Colors.grey, size: 16),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Duration
            const Text('Duration', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
            const SizedBox(height: 5),
            Row(
              children: [
                Expanded(child: _buildDurationOption(viewModel, 'Full Day')),
                const SizedBox(width: 6),
                Expanded(child: _buildDurationOption(viewModel, 'First Half')),
                const SizedBox(width: 6),
                Expanded(child: _buildDurationOption(viewModel, 'Second Half')),
              ],
            ),
            const SizedBox(height: 10),

            // Reason
            const Text('Reason', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
            const SizedBox(height: 5),
            TextField(
              maxLines: 3,
              onChanged: (val) => viewModel.reason.value = val,
              style: const TextStyle(fontSize: 13.5),
              decoration: InputDecoration(
                hintText: 'Enter reason for leave...',
                hintStyle: const TextStyle(color: Colors.grey, fontSize: 12.5),
                contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
              ),
            ),
            const SizedBox(height: 10),

            // Attachment
            const Text('Attachment (optional)', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
            const SizedBox(height: 5),
            GestureDetector(
              onTap: () {
                if (viewModel.attachmentName.value.isEmpty) {
                  viewModel.pickAttachment();
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFC7D2FE), width: 1, style: BorderStyle.solid),
                  color: Colors.white,
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3F4F6),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(Icons.description_outlined, color: Colors.grey, size: 18),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Obx(() => Text(
                            viewModel.attachmentName.value.isEmpty ? 'Upload document' : viewModel.attachmentName.value,
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          )),
                          const SizedBox(height: 1),
                          Obx(() => Text(
                            viewModel.attachmentName.value.isEmpty
                                ? 'PDF, JPG or PNG · Max 5 MB'
                                : viewModel.attachmentSize.value,
                            style: const TextStyle(color: Colors.grey, fontSize: 10.5),
                          )),
                        ],
                      ),
                    ),
                    Obx(() => viewModel.attachmentName.value.isEmpty
                      ? const Icon(Icons.add, color: Color(0xFF555ABC), size: 18)
                      : GestureDetector(
                          onTap: () => viewModel.removeAttachment(),
                          child: const Icon(Icons.close, color: Colors.red, size: 18),
                        ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Summary Card
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F3FF),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Requested Duration', style: TextStyle(color: Colors.grey, fontSize: 11.5)),
                        const SizedBox(height: 2),
                        Obx(() => Text(
                          viewModel.requestedDurationString.isEmpty ? 'Select dates' : viewModel.requestedDurationString,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5),
                          overflow: TextOverflow.ellipsis,
                        )),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Submit Button
            SizedBox(
              width: double.infinity,
              child: Obx(() => ElevatedButton(
                onPressed: viewModel.isLoading.value ? null : () => viewModel.submit(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF555ABC),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  elevation: 0,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: viewModel.isLoading.value
                    ? const SizedBox(height: 18, width: 18, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Text(
                        'Submit Leave Request',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13.5),
                      ),
              )),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  Widget _buildDurationOption(ApplyLeaveViewModel viewModel, String label) {
    return GestureDetector(
      onTap: () => viewModel.updateDuration(label),
      child: Obx(() {
        final isSelected = viewModel.duration.value == label;
        return Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFEFF6FF) : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: isSelected ? const Color(0xFF555ABC) : Colors.grey.shade300),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? const Color(0xFF555ABC) : Colors.grey,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              fontSize: 11.5,
            ),
          ),
        );
      }),
    );
  }
}
