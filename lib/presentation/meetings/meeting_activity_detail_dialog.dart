import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/utils/date_time_utils.dart';
import '../../data/models/meeting_activity_models.dart';
import 'meeting_activity_viewmodel.dart';

class MeetingActivityDetailDialog extends StatefulWidget {
  final MeetingActivityItem initialItem;

  const MeetingActivityDetailDialog({super.key, required this.initialItem});

  static void show(BuildContext context, MeetingActivityItem item) {
    showDialog(
      context: context,
      builder: (context) => MeetingActivityDetailDialog(initialItem: item),
    );
  }

  @override
  State<MeetingActivityDetailDialog> createState() => _MeetingActivityDetailDialogState();
}

class _MeetingActivityDetailDialogState extends State<MeetingActivityDetailDialog> {
  late final MeetingActivityViewModel viewModel;

  static const Color primaryBlue = Color(0xFF555ABC);
  static const Color primaryDarkBlue = Color(0xFF17193F);
  static const Color cardBorderColor = Color(0xFFE6E8F0);
  static const Color secondaryTextColor = Color(0xFF5B6478);

  @override
  void initState() {
    super.initState();
    viewModel = Get.find<MeetingActivityViewModel>();
    if (widget.initialItem.id.isNotEmpty) {
      viewModel.fetchMeetingDetail(widget.initialItem.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Dialog Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [primaryDarkBlue, primaryBlue],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.event_note_rounded, color: Colors.white, size: 22),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Meeting Details',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    child: const Icon(Icons.close_rounded, color: Colors.white, size: 22),
                  ),
                ],
              ),
            ),

            // Dialog Content Area
            Flexible(
              child: Obx(() {
                if (viewModel.isLoadingDetail.value) {
                  return const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(
                      child: CircularProgressIndicator(color: primaryBlue),
                    ),
                  );
                }

                if (viewModel.detailError.value.isNotEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline_rounded, color: Colors.red, size: 36),
                        const SizedBox(height: 10),
                        Text(
                          viewModel.detailError.value,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.red, fontSize: 13),
                        ),
                      ],
                    ),
                  );
                }

                final item = viewModel.selectedDetail.value ?? widget.initialItem;
                final formattedDate = DateTimeUtils.formatDisplayDate(item.meetingDate);
                final formattedCreated = (item.createdAtLocal != null && item.createdAtLocal!.trim().isNotEmpty)
                    ? item.createdAtLocal!.trim()
                    : DateTimeUtils.formatDisplayDateTime(item.createdAt);

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Subject Header & Mode Badge
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              item.subject,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: primaryDarkBlue,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _buildModeBadge(item.mode, item.modeLabel),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Divider(color: cardBorderColor, height: 1),
                      const SizedBox(height: 16),

                      // Grid Info Details
                      _buildDetailRow(
                        icon: Icons.calendar_month_rounded,
                        label: 'Meeting Date',
                        value: formattedDate.isNotEmpty ? formattedDate : 'Today',
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: _buildDetailRow(
                              icon: Icons.access_time_rounded,
                              label: 'Start Time',
                              value: item.startTime,
                            ),
                          ),
                          Expanded(
                            child: _buildDetailRow(
                              icon: Icons.update_rounded,
                              label: 'End Time',
                              value: item.endTime,
                            ),
                          ),
                        ],
                      ),
                      if (item.durationMinutes != null && item.durationMinutes! > 0) ...[
                        const SizedBox(height: 12),
                        _buildDetailRow(
                          icon: Icons.timer_outlined,
                          label: 'Duration',
                          value: '${item.durationMinutes} Minutes',
                        ),
                      ],
                      const SizedBox(height: 16),
                      const Divider(color: cardBorderColor, height: 1),
                      const SizedBox(height: 16),

                      // Remarks / Description Section
                      const Text(
                        'Remarks / Description',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color: secondaryTextColor,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: cardBorderColor),
                        ),
                        child: Text(
                          (item.description != null && item.description!.trim().isNotEmpty)
                              ? item.description!
                              : 'No additional remarks provided.',
                          style: TextStyle(
                            fontSize: 13,
                            color: (item.description != null && item.description!.trim().isNotEmpty)
                                ? primaryDarkBlue
                                : secondaryTextColor,
                            height: 1.4,
                          ),
                        ),
                      ),

                      if (formattedCreated.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text(
                          'Created At: $formattedCreated',
                          style: const TextStyle(
                            fontSize: 11,
                            color: secondaryTextColor,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }),
            ),

            // Read-Only Footer
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: const BoxDecoration(
                color: Color(0xFFF8FAFC),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.lock_outline_rounded, size: 14, color: secondaryTextColor),
                      SizedBox(width: 4),
                      Text(
                        'Read-Only Record',
                        style: TextStyle(fontSize: 11, color: secondaryTextColor),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: TextButton.styleFrom(
                      foregroundColor: primaryBlue,
                    ),
                    child: const Text('Close', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 18, color: primaryBlue),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 10.5,
                color: secondaryTextColor,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: primaryDarkBlue,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildModeBadge(String mode, String label) {
    Color bg;
    Color fg;
    switch (mode.toUpperCase()) {
      case 'ONLINE':
        bg = const Color(0xFFEFF6FF);
        fg = const Color(0xFF1D4ED8);
        break;
      case 'OTHER':
        bg = const Color(0xFFFFFBEB);
        fg = const Color(0xFFB45309);
        break;
      case 'OFFICE':
      default:
        bg = const Color(0xFFECFDF5);
        fg = const Color(0xFF047857);
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: fg,
        ),
      ),
    );
  }
}
