import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../routes/route_names.dart';
import '../dashboard/dashboard_viewmodel.dart';
import '../explore/widgets/shop_camera_preview_screen.dart';
import 'visit_check_in_controller.dart';
import 'widgets/evisit_map_widget.dart';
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
            // Integrated Live Photo Top Screen Header
            _buildLivePhotoTopHeader(controller),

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
                              _buildLocationSection(controller),
                              const SizedBox(height: 14),
                              _buildDistributorInfoCard(controller),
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
                  if (Get.isRegistered<DashboardViewModel>()) {
                    Get.find<DashboardViewModel>().changeTabIndex(0);
                  }
                  Get.offAllNamed(RoutesName.dashboard_view);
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

  // --- Integrated Live Photo Top Screen Header ---
  Widget _buildLivePhotoTopHeader(VisitCheckInController controller) {
    final outlet = controller.outlet.value;
    final shopName = outlet?.firmName.isNotEmpty == true
        ? outlet!.firmName
        : ((outlet?.firstName.isNotEmpty == true)
            ? '${outlet!.firstName} ${outlet.lastName}'.trim()
            : 'Shop');

    const primaryPurple = Color(0xFF555ABC);
    const primaryDarkBlue = Color(0xFF17193F);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [primaryDarkBlue, primaryPurple],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: primaryPurple.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top Navigation Bar: Back Button, Title & Step Badge
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              children: [
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                  onPressed: () => Get.back(),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Visit In Progress',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      shadows: [
                        Shadow(color: Colors.black38, blurRadius: 4, offset: Offset(0, 1)),
                      ],
                    ),
                  ),
                ),
                Obx(() {
                  final taken = controller.isPhotoTaken.value;
                  if (taken) {
                    return _buildBadge('✓ Captured', color: const Color(0xFF1B6B2F), bg: const Color(0xFFE3F4E7));
                  }
                  return controller.isPhotoRequired
                      ? _buildBadge('Step 1 of 2', color: primaryPurple, bg: Colors.white)
                      : _buildBadge('Optional', color: primaryPurple, bg: Colors.white);
                }),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Integrated Live Photo Capture / Edge-To-Edge Preview Panel
          Obx(() {
            final taken = controller.isPhotoTaken.value;
            final path = controller.capturedPhotoPath.value;

            if (!taken || path == null) {
              return Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.camera_alt_outlined,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              controller.isPhotoRequired
                                  ? 'Capture Live Shop Photo (Mandatory)'
                                  : 'Capture Live Shop Photo (Optional)',
                              style: const TextStyle(
                                fontSize: 14.5,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 3),
                            const Row(
                              children: [
                                Icon(Icons.lock_outline, size: 11, color: Colors.white70),
                                SizedBox(width: 3),
                                Expanded(
                                  child: Text(
                                    'Gallery uploads are not allowed',
                                    style: TextStyle(fontSize: 11.5, color: Colors.white70),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Camera Icon Button (No "Capture Photo" text)
                      InkWell(
                        onTap: () async {
                          final String? result = await Get.to(() => const ShopCameraPreviewScreen());
                          if (result != null && result.isNotEmpty) {
                            controller.setCapturedPhoto(result);
                          }
                        },
                        borderRadius: BorderRadius.circular(14),
                        child: Tooltip(
                          message: 'Capture Live Photo',
                          child: Container(
                            width: 46,
                            height: 46,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.2),
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              color: primaryPurple,
                              size: 23,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            // Captured Photo Preview spanning full left, right, and bottom edges of header
            return Container(
              height: 155,
              width: double.infinity,
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(24),
                  bottomRight: Radius.circular(24),
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.file(
                    File(path),
                    fit: BoxFit.cover,
                  ),
                  // Bottom Overlay with Shop Name & Live photo label
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.transparent,
                            primaryDarkBlue.withValues(alpha: 0.9),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              shopName,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                shadows: [
                                  Shadow(color: Colors.black54, blurRadius: 4, offset: Offset(0, 1)),
                                ],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              'Live photo',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11.0,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Retake Option Button Top Right
                  Positioned(
                    top: 8,
                    right: 12,
                    child: InkWell(
                      onTap: controller.retakePhoto,
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: primaryDarkBlue.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white54, width: 1),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.25),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.refresh_rounded, color: Colors.white, size: 14),
                            SizedBox(width: 4),
                            Text(
                              'Retake',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // --- Location Section ---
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
          const SizedBox(height: 12),

          // Google Maps displaying Employee Location & Customer Location
          Obx(() {
            final empLat = controller.latitude.value;
            final empLng = controller.longitude.value;
            final outlet = controller.outlet.value;
            final custLat = outlet?.latitude;
            final custLng = outlet?.longitude;
            final custName = outlet?.firmName.isNotEmpty == true
                ? outlet!.firmName
                : (outlet != null ? '${outlet.firstName} ${outlet.lastName}'.trim() : 'Customer');

            return EVisitMapWidget(
              employeeLat: empLat,
              employeeLng: empLng,
              customerLat: custLat,
              customerLng: custLng,
              customerName: custName,
              allowedRadiusM: controller.allowedRadiusM.value,
              height: 170,
              borderRadius: 14,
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
                            employeeLat: controller.latitude.value,
                            employeeLng: controller.longitude.value,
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

            final msg = controller.statusMessage.value;
            final isError = st == CheckInState.errorWeakGps ||
                st == CheckInState.errorPermissionDenied ||
                st == CheckInState.errorServer ||
                st == CheckInState.outsideRadius ||
                (msg.isNotEmpty &&
                    !msg.startsWith('Location fixed') &&
                    !msg.startsWith('Validating location') &&
                    !msg.startsWith('Fetching fresh'));

            if (isError && msg.isNotEmpty) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFCE8E6),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline_rounded, color: Colors.red, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        msg,
                        style: const TextStyle(fontSize: 12, color: Colors.red, fontWeight: FontWeight.w600),
                      ),
                    ),
                    if (st == CheckInState.errorWeakGps ||
                        st == CheckInState.errorPermissionDenied ||
                        st == CheckInState.errorServer) ...[
                      const SizedBox(width: 8),
                      TextButton.icon(
                        onPressed: controller.retryLocation,
                        icon: const Icon(Icons.refresh, size: 14, color: Color(0xFF555ABC)),
                        label: const Text('Retry',
                            style: TextStyle(
                                color: Color(0xFF555ABC),
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ],
                ),
              );
            }

            return const SizedBox.shrink();
          }),
        ],
      ),
    );
  }

  // --- Distributor Info Card ---
  Widget _buildDistributorInfoCard(VisitCheckInController controller) {
    const primaryBlue = Color(0xFF555ABC);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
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
          const Text(
            'Distributor info',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF17193F),
            ),
          ),
          const SizedBox(height: 6),

          // Detail Rows with subtle dividers
          _buildDistributorRowItem('Credit limit', '₹10,00,000'),
          _buildDistributorRowItem('Outstanding', '₹2,45,000'),
          _buildDistributorRowItem('Last billing', '18 Oct · ₹3.1L'),
          _buildDistributorRowItem('Stock days', '14', showDivider: false),

          const SizedBox(height: 10),

          // Bottom 3 Metric Columns inside a clean rounded panel
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFF6F8FD),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0), width: 0.8),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    children: const [
                      Text(
                        '₹950000',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: primaryBlue,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Avg L3M',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF5B6478),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(height: 24, width: 1, color: const Color(0xFFCBD5E1)),
                Expanded(
                  child: Column(
                    children: const [
                      Text(
                        '₹310000',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: primaryBlue,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'MTD',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF5B6478),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(height: 24, width: 1, color: const Color(0xFFCBD5E1)),
                Expanded(
                  child: Column(
                    children: const [
                      Text(
                        'APlus',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: primaryBlue,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Class',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF5B6478),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDistributorRowItem(String label, String value, {bool showDivider = true}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: showDivider
          ? const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFFEEF0F5), width: 1),
              ),
            )
          : null,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF4B5563),
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.bold,
              color: Color(0xFF17193F),
            ),
          ),
        ],
      ),
    );
  }

  // --- Footer Action Bar ---
  Widget _buildFooterAction(VisitCheckInController controller) {
    return Obx(() {
      final st = controller.state.value;
      final isPhotoTaken = controller.isPhotoTaken.value;
      final isSubmitting = controller.isSubmitting.value;
      final isPhotoRequired = controller.isPhotoRequired;

      final isLocOk = st == CheckInState.locationFixed ||
          st == CheckInState.readyToCapturePhoto ||
          st == CheckInState.submitting;

      // Photo validation & location OK condition
      final canCheckIn = (!isPhotoRequired || isPhotoTaken) && isLocOk && !isSubmitting;

      String footerNote = 'Location is required to check in';
      if (isSubmitting) {
        footerNote = 'Submitting visit check-in...';
      } else if (canCheckIn) {
        if (isPhotoTaken) {
          footerNote = 'Live photo captured. Tap to mark your visit';
        } else {
          footerNote = 'Photo is optional. Tap to mark visit';
        }
      } else if (!isPhotoTaken && isPhotoRequired) {
        footerNote = 'Mandatory photo is required to check in';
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
