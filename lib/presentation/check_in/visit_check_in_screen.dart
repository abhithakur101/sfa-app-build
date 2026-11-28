import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../routes/route_names.dart';
import '../explore/widgets/shop_camera_preview_screen.dart';
import '../tickets/widgets/app_header_bar.dart';
import 'visit_check_in_controller.dart';
import 'widgets/dashed_rect.dart';
import 'widgets/outside_radius_bottom_sheet.dart';

class VisitCheckInScreen extends StatelessWidget {
  const VisitCheckInScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<VisitCheckInController>();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F3F9),
      body: SafeArea(
        child: Column(
          children: [
            // Top Header Bar reusing shared AppHeaderBar
            AppHeaderBar(
              title: 'Visit Check-In',
              onBackPressed: () => Get.back(),
            ),

            // Body Content
            Expanded(
              child: Obx(() {
                if (controller.state.value == CheckInState.success) {
                  return _buildSuccessState(controller);
                }

                if (controller.state.value == CheckInState.attendanceBlocked) {
                  return _buildAttendanceBlockedState(controller);
                }

                return Stack(
                  children: [
                    Column(
                      children: [
                        Expanded(
                          child: ListView(
                            padding: const EdgeInsets.all(16),
                            children: [
                              _buildCustomerHeader(controller),
                              const SizedBox(height: 14),
                              _buildLivePhotoSection(controller),
                              const SizedBox(height: 14),
                              _buildLocationSection(controller),
                              const SizedBox(height: 110), // Spacing for sticky bottom footer
                            ],
                          ),
                        ),
                      ],
                    ),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: _buildFooterAction(controller),
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  // --- Attendance Blocked State View ---
  Widget _buildAttendanceBlockedState(VisitCheckInController controller) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFFFCE8E6),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person_off_outlined,
                color: Colors.red,
                size: 48,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Attendance Required',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              controller.statusMessage.value.isNotEmpty
                  ? controller.statusMessage.value
                  : 'Please check in your attendance before starting a customer visit.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF5B6478),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () {
                  Get.toNamed(RoutesName.attendance_list_view);
                },
                icon: const Icon(Icons.touch_app_rounded, color: Colors.white),
                label: const Text(
                  'Go to Attendance Check-In',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF555ABC),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                onPressed: controller.checkAttendanceAndFetchLocation,
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF1F2937),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Refresh Status',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- 1. Customer Info Header & Collapsible Details ---
  Widget _buildCustomerHeader(VisitCheckInController controller) {
    final outlet = controller.outlet.value;
    final name = (outlet?.firmName.isNotEmpty == true)
        ? outlet!.firmName
        : ((outlet?.firstName.isNotEmpty == true)
            ? '${outlet!.firstName} ${outlet.lastName}'.trim()
            : 'AGRAWAL AUTO SPARES');

    String customerId = '';
    if (outlet?.mobileNumber.isNotEmpty == true && outlet!.mobileNumber != 'Not Available') {
      customerId = outlet.mobileNumber;
    } else if (outlet?.id?.isNotEmpty == true && outlet!.id != 'Not Available') {
      customerId = outlet.id!;
    } else {
      customerId = 'CUS000023';
    }

    final area = (outlet?.area?.isNotEmpty == true)
        ? outlet!.area!
        : ((outlet?.city.isNotEmpty == true) ? outlet!.city : 'Vijay Nagar');

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.white, Color(0xFFEFF6FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE6E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF17193F), Color(0xFF555ABC)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.storefront_outlined, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: name,
                            style: const TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                          if (customerId.isNotEmpty)
                            TextSpan(
                              text: ' (ID: $customerId)',
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF555ABC),
                              ),
                            ),
                        ],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _buildBadge(
                          controller.isFirstTimeCheckIn.value ? 'First visit' : 'Saved Location',
                          color: const Color(0xFF555ABC),
                          bg: const Color(0xFFEFF6FF),
                        ),
                        _buildBadge('Beat: $area', color: const Color(0xFF4B5563), bg: const Color(0xFFECEEF3), isBold: false),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Collapsible Details
          Obx(() {
            if (!controller.isHeaderExpanded.value) return const SizedBox.shrink();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE6E8F0)),
                  ),
                  child: Column(
                    children: [
                      _buildRowItem('Zone', area.toUpperCase(), showDivider: false),
                      _buildRowItem('Visit Type', controller.visitType.value),
                      _buildRowItem('Customer Type', outlet?.customerType ?? 'Retailer'),
                      _buildRowItem('City', outlet?.city.isNotEmpty == true ? outlet!.city : 'Indore'),
                    ],
                  ),
                ),
              ],
            );
          }),

          const SizedBox(height: 10),
          Center(
            child: Obx(() {
              final expanded = controller.isHeaderExpanded.value;
              return InkWell(
                onTap: controller.toggleHeaderExpanded,
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  height: 32,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF6FF),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        expanded ? 'View less' : 'View more',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF555ABC),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        expanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                        color: const Color(0xFF555ABC),
                        size: 18,
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // --- 2. Live Photo Section ---
  Widget _buildLivePhotoSection(VisitCheckInController controller) {
    final outlet = controller.outlet.value;
    final shopName = outlet?.firmName.isNotEmpty == true ? outlet!.firmName : 'Shop';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE6E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(106, 63, 214, 0.04),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'LIVE PHOTO',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                  color: Color(0xFF5B6478),
                ),
              ),
              Obx(() {
                final taken = controller.isPhotoTaken.value;
                return taken
                    ? _buildBadge('✓ Captured', color: const Color(0xFF1B6B2F), bg: const Color(0xFFE3F4E7))
                    : _buildBadge('Step 1 of 2', color: const Color(0xFF555ABC), bg: const Color(0xFFEFF6FF));
              }),
            ],
          ),
          const SizedBox(height: 12),

          // Photo Box / Dashed Box
          Obx(() {
            final taken = controller.isPhotoTaken.value;
            final path = controller.capturedPhotoPath.value;

            if (!taken || path == null) {
              return DashedRect(
                color: const Color(0xFF555ABC).withValues(alpha: 0.4),
                strokeWidth: 1.8,
                gap: 6,
                child: Container(
                  height: 115,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F3F9),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: Color(0xFFEFF6FF),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.camera_alt_outlined,
                          color: Color(0xFF555ABC),
                          size: 20,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Capture a live photo of the shop',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF17193F)),
                      ),
                      const SizedBox(height: 3),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.lock_outline, size: 12, color: Color(0xFF6B6F93)),
                          SizedBox(width: 4),
                          Text(
                            'Gallery uploads are not allowed',
                            style: TextStyle(fontSize: 11.5, color: Color(0xFF6B6F93)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }

            return Container(
              height: 140,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF555ABC), width: 1.5),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.file(
                      File(path),
                      fit: BoxFit.cover,
                    ),
                    Positioned(
                      left: 10,
                      bottom: 8,
                      right: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0xFF17193F).withValues(alpha: 0.75),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                shopName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'Live photo',
                              style: TextStyle(color: Colors.white70, fontSize: 11.0, fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 12),

          // Capture / Retake Button
          Obx(() {
            final taken = controller.isPhotoTaken.value;
            return InkWell(
              onTap: () async {
                if (taken) {
                  controller.retakePhoto();
                } else {
                  final String? result = await Get.to(() => const ShopCameraPreviewScreen());
                  if (result != null && result.isNotEmpty) {
                    controller.setCapturedPhoto(result);
                  }
                }
              },
              borderRadius: BorderRadius.circular(10),
              child: Container(
                height: 40,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF17193F), Color(0xFF555ABC)],
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                  ),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF555ABC).withValues(alpha: 0.25),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3.5),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        taken ? Icons.refresh_rounded : Icons.camera_alt_rounded,
                        color: const Color(0xFF555ABC),
                        size: 13,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      taken ? 'Retake Photo' : 'Capture Photo',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // --- 3. Location Section ---
  Widget _buildLocationSection(VisitCheckInController controller) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE6E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'LOCATION',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.8,
                  color: Color(0xFF5B6478),
                ),
              ),
              Obx(() {
                final st = controller.state.value;
                String status = 'Fetching…';
                Color statusBgColor = const Color(0xFFE8EDFD);
                Color statusTextColor = const Color(0xFF7A1FD3);

                if (st == CheckInState.locationFixed || st == CheckInState.readyToCapturePhoto || st == CheckInState.submitting) {
                  status = '✓ Location fixed';
                  statusBgColor = const Color(0xFFE3F4E7);
                  statusTextColor = const Color(0xFF1B6B2F);
                } else if (st == CheckInState.outsideRadius) {
                  status = 'Outside radius';
                  statusBgColor = const Color(0xFFFCE8E6);
                  statusTextColor = Colors.red.shade700;
                } else if (st == CheckInState.errorPermissionDenied) {
                  status = 'Blocked';
                  statusBgColor = const Color(0xFFFCE8E6);
                  statusTextColor = Colors.red.shade700;
                } else if (st == CheckInState.errorWeakGps) {
                  status = 'Weak signal';
                  statusBgColor = const Color(0xFFFEF7E0);
                  statusTextColor = Colors.orange.shade800;
                }

                return _buildBadge(status, color: statusTextColor, bg: statusBgColor);
              }),
            ],
          ),
          const SizedBox(height: 12),
          Obx(() {
            final latVal = controller.latitude.value;
            final lngVal = controller.longitude.value;
            final accVal = controller.accuracy.value;

            final latStr = latVal != null ? '${latVal.toStringAsFixed(4)}° N' : '—';
            final lngStr = lngVal != null ? '${lngVal.toStringAsFixed(4)}° E' : '—';
            final accStr = accVal != null ? '±${accVal.round()} m' : '—';

            final isGoodAcc = accVal != null && accVal <= 50.0;

            return Row(
              children: [
                Expanded(child: _buildLocationGridCell('Latitude', latStr)),
                const SizedBox(width: 8),
                Expanded(child: _buildLocationGridCell('Longitude', lngStr)),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildLocationGridCell(
                    'Accuracy',
                    accStr,
                    bgColor: isGoodAcc ? const Color(0xFFEAF6EC) : const Color(0xFFFEF7E0),
                    valColor: isGoodAcc ? const Color(0xFF2E7D32) : Colors.orange.shade900,
                  ),
                ),
              ],
            );
          }),
          const SizedBox(height: 10),

          // Action Row / Status Notice / Refresh Location Button
          Obx(() {
            final st = controller.state.value;

            if (st == CheckInState.outsideRadius) {
              return Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFCE8E6),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'You are ${controller.distanceM.value.round()}m away from the customer. Allowed radius: ${controller.allowedRadiusM.value.round()}m.',
                      style: TextStyle(color: Colors.red.shade800, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    height: 36,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Get.bottomSheet(
                          OutsideRadiusBottomSheet(
                            outlet: controller.outlet.value!,
                            isInside: false,
                            distanceM: controller.distanceM.value,
                            allowedRadiusM: controller.allowedRadiusM.value,
                            onRefreshLocation: controller.retryLocation,
                          ),
                          isScrollControlled: true,
                        );
                      },
                      icon: const Icon(Icons.map_outlined, size: 16, color: Color(0xFF555ABC)),
                      label: const Text('View Radius Map', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF555ABC))),
                    ),
                  ),
                ],
              );
            }

            if (st == CheckInState.errorWeakGps || st == CheckInState.errorPermissionDenied || st == CheckInState.errorServer) {
              return Row(
                children: [
                  Expanded(
                    child: Text(
                      controller.statusMessage.value,
                      style: const TextStyle(fontSize: 11.5, color: Colors.red, fontWeight: FontWeight.w500),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: controller.retryLocation,
                    icon: const Icon(Icons.refresh, size: 16, color: Color(0xFF555ABC)),
                    label: const Text('Retry', style: TextStyle(color: Color(0xFF555ABC), fontWeight: FontWeight.bold)),
                  ),
                ],
              );
            }

            return const SizedBox.shrink();
          }),
        ],
      ),
    );
  }

  // --- 4. Footer Action Bar ---
  Widget _buildFooterAction(VisitCheckInController controller) {
    return Obx(() {
      final st = controller.state.value;
      final isPhotoTaken = controller.isPhotoTaken.value;
      final isSubmitting = controller.isSubmitting.value;

      final isLocOk = st == CheckInState.locationFixed ||
          st == CheckInState.readyToCapturePhoto ||
          st == CheckInState.submitting;

      final canCheckIn = isPhotoTaken && isLocOk && !isSubmitting;

      String footerNote = 'Photo and location are required to check in';
      if (isSubmitting) {
        footerNote = 'Submitting visit check-in...';
      } else if (canCheckIn) {
        footerNote = 'All set. Tap to mark your visit';
      } else if (!isPhotoTaken) {
        footerNote = 'Step 1: Capture live photo of the shop';
      }

      return Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
        decoration: const BoxDecoration(
          color: Color(0xFFF4F5F8),
          border: Border(top: BorderSide(color: Color(0xFFE1E4EB))),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                footerNote,
                style: const TextStyle(fontSize: 12.5, color: Color(0xFF4B5563)),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: canCheckIn ? controller.markVisit : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: canCheckIn ? const Color(0xFF555ABC) : const Color(0xFFB4C3E3),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(0xFFB4C3E3),
                    disabledForegroundColor: Colors.white,
                    elevation: canCheckIn ? 2 : 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: isSubmitting
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Text(
                          'Check In / Mark Visit',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  // --- Success State View ---
  Widget _buildSuccessState(VisitCheckInController controller) {
    final outlet = controller.outlet.value;
    final name = outlet?.firmName.isNotEmpty == true ? outlet!.firmName : 'AGRAWAL AUTO SPARES';

    final latVal = controller.latitude.value;
    final lngVal = controller.longitude.value;
    final accVal = controller.accuracy.value;
    final timeStr = controller.checkInTime.value.isNotEmpty ? controller.checkInTime.value : 'Just now';

    return Container(
      color: Colors.white,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.green.withValues(alpha: 0.1)),
                  ),
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.green.withValues(alpha: 0.2)),
                  ),
                  Container(
                    width: 54,
                    height: 54,
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF2E7D32)),
                    child: const Icon(Icons.check, color: Colors.white, size: 32),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                'Visit marked successfully',
                style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: Color(0xFF1F2937)),
              ),
              const SizedBox(height: 6),
              Text(
                '$name · $timeStr',
                style: const TextStyle(fontSize: 15, color: Color(0xFF5B6478)),
              ),
              const SizedBox(height: 36),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE6E8F0)),
                ),
                child: Column(
                  children: [
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Photo', style: TextStyle(color: Color(0xFF5B6478), fontSize: 14.5)),
                        Text('Uploaded', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5, color: Color(0xFF2E7D32))),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Location', style: TextStyle(color: Color(0xFF5B6478), fontSize: 14.5)),
                        Text(
                          latVal != null && lngVal != null
                              ? '${latVal.toStringAsFixed(4)}° N, ${lngVal.toStringAsFixed(4)}° E'
                              : 'Location captured',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5, color: Color(0xFF1F2937)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Accuracy', style: TextStyle(color: Color(0xFF5B6478), fontSize: 14.5)),
                        Text(
                          accVal != null ? '±${accVal.round()} m' : '±18 m',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14.5, color: Color(0xFF2E7D32)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: controller.finishCheckIn,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF555ABC),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Done', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  // --- Helpers ---
  Widget _buildBadge(String label, {required Color color, required Color bg, bool isBold = true}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
          color: color,
        ),
      ),
    );
  }

  Widget _buildRowItem(String label, String value, {bool showDivider = true}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: showDivider
          ? const BoxDecoration(border: Border(top: BorderSide(color: Color(0xFFE6E8F0))))
          : null,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 11.5, color: Color(0xFF6B7280))),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w500, color: Color(0xFF1F2937)),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationGridCell(String label, String value, {Color? bgColor, Color? valColor}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      decoration: BoxDecoration(
        color: bgColor ?? const Color(0xFFF6F7FB),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11.5, color: Color(0xFF5B6478)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.bold,
                color: valColor ?? const Color(0xFF1F2937),
              ),
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }
}
