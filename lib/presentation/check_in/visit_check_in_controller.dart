import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

import '../../data/datasource/remote/attendance_api_service.dart';
import '../../data/datasource/remote/visit_plans_api_service.dart';
import '../../data/datasource/remote/visit_api_service.dart';
import '../../data/repositories/ticket_repository_impl.dart';
import '../../data/models/visit_check_in_models.dart';
import '../../domain/entities/outlet.dart';
import '../../domain/repositories/ticket_repository.dart';
import '../tickets/tickets_viewmodel.dart';

// Top-level function for background isolate check-in photo compression
Future<Uint8List?> _compressCheckInImageInIsolate(Uint8List originalBytes) async {
  final decoded = img.decodeImage(originalBytes);
  if (decoded == null) return null;
  return Uint8List.fromList(img.encodeJpg(decoded, quality: 80));
}

enum CheckInState {
  initial,
  checkingAttendance,
  attendanceBlocked,
  fetchingLocation,
  validatingLocation,
  outsideRadius,
  locationFixed,
  readyToCapturePhoto,
  submitting,
  success,
  errorPermissionDenied,
  errorWeakGps,
  errorServer,
}

class VisitCheckInController extends GetxController {
  late final TicketRepository _ticketRepository;
  final AttendanceApiService _attendanceApiService = AttendanceApiService();

  VisitCheckInController([TicketRepository? repository]) {
    if (repository != null) {
      _ticketRepository = repository;
    } else if (Get.isRegistered<TicketRepository>()) {
      _ticketRepository = Get.find<TicketRepository>();
    } else {
      _ticketRepository = TicketRepositoryImpl(
        VisitPlansApiService(),
        VisitApiService(),
      );
    }
  }

  final outlet = Rxn<Outlet>();
  final visitType = 'UNPLANNED'.obs; // 'PLANNED' or 'UNPLANNED'
  final visitPlanId = RxnString();

  final state = CheckInState.initial.obs;
  final statusMessage = ''.obs;

  // Photo state
  final isPhotoTaken = false.obs;
  final userCapturedPhoto = false.obs;
  final capturedPhotoPath = RxnString();
  DateTime? photoCapturedAtTime;
  String photoCapturedAtIso = '';

  // Location state
  final latitude = RxnDouble();
  final longitude = RxnDouble();
  final accuracy = RxnDouble();
  final isMockLocation = false.obs;

  // Location validation API response values
  final withinRange = true.obs;
  final distanceM = 0.0.obs;
  final allowedRadiusM = 100.0.obs;
  final isFirstTimeCheckIn = true.obs;

  /// Photo requirement as declared by backend (outlet.photoRequired).
  bool get isPhotoRequired {
    return outlet.value?.photoRequired == true;
  }

  // Success API response values
  final visitId = ''.obs;
  final checkInTime = ''.obs;
  final photoUrl = ''.obs;

  // Header UI state
  final isHeaderExpanded = false.obs;
  final isSubmitting = false.obs;

  void toggleHeaderExpanded() {
    isHeaderExpanded.value = !isHeaderExpanded.value;
  }

  @override
  void onInit() {
    super.onInit();

    isPhotoTaken.value = false;
    userCapturedPhoto.value = false;
    capturedPhotoPath.value = null;

    // Parse arguments
    if (Get.arguments != null) {
      if (Get.arguments is Outlet) {
        outlet.value = Get.arguments as Outlet;
        if (outlet.value?.planned == true) {
          visitType.value = 'PLANNED';
          visitPlanId.value = outlet.value?.planId;
        } else {
          visitType.value = 'UNPLANNED';
          visitPlanId.value = null;
        }
      } else if (Get.arguments is Map) {
        final map = Get.arguments as Map;
        if (map['outlet'] is Outlet) {
          outlet.value = map['outlet'] as Outlet;
        }
        if (map['visitType'] != null) {
          visitType.value = map['visitType'].toString();
        } else if (outlet.value?.planned == true) {
          visitType.value = 'PLANNED';
        }
        if (map['visitPlanId'] != null) {
          visitPlanId.value = map['visitPlanId'].toString();
        } else if (visitType.value == 'PLANNED' &&
            outlet.value?.planId != null &&
            outlet.value!.planId!.trim().isNotEmpty) {
          visitPlanId.value = outlet.value!.planId;
        }
      }
    }

    if (outlet.value?.alreadyVisited == true) {
      isFirstTimeCheckIn.value = false;
    } else {
      isFirstTimeCheckIn.value = true;
    }

    checkAttendanceAndFetchLocation();
  }

  /// 1. Attendance Pre-Check Rule
  Future<bool> verifyAttendance() async {
    try {
      state.value = CheckInState.checkingAttendance;
      final todayAtt = await _attendanceApiService.getTodayAttendance();

      if (!todayAtt.success || todayAtt.data == null) {
        state.value = CheckInState.attendanceBlocked;
        statusMessage.value = 'Please check in your attendance before starting a customer visit.';
        return false;
      }

      final status = todayAtt.data!.status;
      if (status != 'CHECKED_IN') {
        state.value = CheckInState.attendanceBlocked;
        if (status == 'OLD_OPEN' || status == 'OPEN_PAST') {
          statusMessage.value = 'Please complete your previous day\'s attendance by checking out first.';
        } else {
          statusMessage.value = 'Please check in your attendance before starting a customer visit.';
        }
        return false;
      }

      return true;
    } catch (e) {
      // If error occurs, fallback check
      if (kDebugMode) {
        print("Attendance pre-check note: $e");
      }
      return true;
    }
  }

  Future<void> checkAttendanceAndFetchLocation() async {
    final passedAttendance = await verifyAttendance();
    if (!passedAttendance) return;

    await fetchGPSLocationAndValidate();
  }

  /// 2. Fetch Fresh GPS Location & Check Accuracy
  Future<bool> fetchGPSLocationAndValidate() async {
    state.value = CheckInState.fetchingLocation;
    statusMessage.value = 'Fetching fresh GPS coordinates...';

    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          state.value = CheckInState.errorPermissionDenied;
          statusMessage.value = 'Location permission denied. Please grant location access.';
          return false;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        state.value = CheckInState.errorPermissionDenied;
        statusMessage.value = 'Location permission is permanently denied. Enable it in device settings.';
        return false;
      }

      final bool isGpsEnabled = await Geolocator.isLocationServiceEnabled();
      if (!isGpsEnabled) {
        state.value = CheckInState.errorWeakGps;
        statusMessage.value = 'GPS is disabled. Please turn on location services on your device.';
        return false;
      }

      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );

      latitude.value = position.latitude;
      longitude.value = position.longitude;
      accuracy.value = position.accuracy;
      isMockLocation.value = position.isMocked;
      _updateGpsTimestamp(position.timestamp);

      // Accuracy check (must be <= 50 metres)
      if (position.accuracy > 50.0) {
        state.value = CheckInState.errorWeakGps;
        statusMessage.value = 'GPS accuracy is ${position.accuracy.round()}m. Accuracy of 50m or better is required.';
        return false;
      }

      // Always validate location with server first to let backend dictate whether this customer has a saved location / repeat visit
      return await _validateLocationWithServer();
    } catch (e) {
      if (kDebugMode) {
        print("Error fetching location: $e");
      }
      state.value = CheckInState.errorWeakGps;
      statusMessage.value = 'Failed to fetch location. Please ensure GPS is enabled and try again.';
      return false;
    }
  }

  void _updateGpsTimestamp(DateTime timestamp) {
    photoCapturedAtTime = timestamp;
    photoCapturedAtIso = timestamp.toUtc().toIso8601String();
  }

  /// 3. Call Validate Location API (API 1)
  Future<bool> _validateLocationWithServer() async {
    final customerId = outlet.value?.id;
    if (customerId == null || customerId.isEmpty) {
      state.value = CheckInState.locationFixed;
      return true;
    }

    state.value = CheckInState.validatingLocation;
    statusMessage.value = 'Validating location with server...';

    try {
      final req = ValidateLocationRequest(
        customerId: customerId,
        latitude: latitude.value ?? 0.0,
        longitude: longitude.value ?? 0.0,
        accuracy: accuracy.value ?? 0.0,
        isMockLocation: isMockLocation.value,
      );

      final res = await _ticketRepository.validateCustomerLocation(req);

      if (outlet.value?.alreadyVisited == true) {
        isFirstTimeCheckIn.value = false;
      }

      if (res.data != null) {
        withinRange.value = res.data!.withinRange;
        distanceM.value = res.data!.distanceM;
        allowedRadiusM.value = res.data!.allowedRadiusM;

        if (!withinRange.value) {
          state.value = CheckInState.outsideRadius;
          statusMessage.value = res.message.isNotEmpty ? res.message : 'You are outside the allowed radius.';
          return false;
        } else {
          state.value = CheckInState.locationFixed;
          statusMessage.value = 'Location fixed. You are within range.';
          return true;
        }
      }
      return true;
    } catch (e) {
      if (e is VisitApiException) {
        if (e.code == '404' || e.code == 'CUSTOMER_LOCATION_NOT_FOUND') {
          // Switch to first time check in flow
          isFirstTimeCheckIn.value = true;
          withinRange.value = true;
          distanceM.value = 0.0;
          allowedRadiusM.value = 100.0;
          state.value = CheckInState.locationFixed;
          statusMessage.value = 'Customer has no saved location. Using First-Time Check-In.';
          return true;
        } else if (e.code == 'DAY_CHECKIN_REQUIRED') {
          state.value = CheckInState.attendanceBlocked;
          statusMessage.value = e.message;
          return false;
        }
      }
      state.value = CheckInState.errorServer;
      statusMessage.value = e.toString().replaceAll('Exception: ', '');
      return false;
    }
  }

  void retryLocation() {
    fetchGPSLocationAndValidate();
  }

  /// 4. Live Photo Capture Handling
  void setCapturedPhoto(String rawPath) async {
    final file = File(rawPath);
    if (!await file.exists()) return;

    final int bytes = await file.length();
    String finalPath = rawPath;

    // Compress image if file size > 5 MB using background isolate compute()
    if (bytes > 5 * 1024 * 1024) {
      try {
        final imageBytes = await file.readAsBytes();
        final compressed = await compute(_compressCheckInImageInIsolate, imageBytes);
        if (compressed != null) {
          final tempDir = await getTemporaryDirectory();
          final targetFile = File('${tempDir.path}/shop_compressed_${DateTime.now().millisecondsSinceEpoch}.jpg');
          await targetFile.writeAsBytes(compressed);
          finalPath = targetFile.path;
        }
      } catch (e) {
        if (kDebugMode) {
          debugPrint("Compression error: $e");
        }
      }
    }

    final finalFile = File(finalPath);
    if (!await finalFile.exists()) {
      _showErrorSnackbar('Photo Error', 'Captured photo file is missing or unavailable.');
      return;
    }

    final int finalBytes = await finalFile.length();
    if (finalBytes > 5 * 1024 * 1024) {
      _showErrorSnackbar('Photo Error', 'Photo size exceeds 5 MB limit. Please capture a smaller photo.');
      return;
    }

    capturedPhotoPath.value = finalPath;
    isPhotoTaken.value = true;
    userCapturedPhoto.value = true;
  }

  void retakePhoto() {
    isPhotoTaken.value = false;
    userCapturedPhoto.value = false;
    capturedPhotoPath.value = null;
  }

  bool _hasRetriedLocationStale = false;
  bool _hasRetriedRegularCheckIn = false;

  void _showErrorSnackbar(String title, String message, {Color? backgroundColor, Duration? duration}) {
    statusMessage.value = message;

    final context = Get.context;
    if (context != null) {
      try {
        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline_rounded, color: Colors.white, size: 24),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (title.isNotEmpty)
                        Text(
                          title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      Text(
                        message.isNotEmpty ? message : title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            backgroundColor: backgroundColor ?? const Color(0xFFC62828),
            duration: duration ?? const Duration(seconds: 4),
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.all(12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
        return;
      } catch (_) {}
    }

    try {
      if (Get.isSnackbarOpen) {
        Get.closeCurrentSnackbar();
      }
    } catch (_) {

    }

    Get.rawSnackbar(
      titleText: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 15,
          fontWeight: FontWeight.bold,
        ),
      ),
      messageText: Text(
        message,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13.5,
        ),
      ),
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: backgroundColor ?? const Color(0xFFC62828),
      duration: duration ?? const Duration(seconds: 4),
      margin: const EdgeInsets.all(12),
      borderRadius: 12,
      icon: const Icon(Icons.error_outline_rounded, color: Colors.white, size: 28),
    );
  }

  /// 5. Submit Check-In (API 2 or API 3)
  Future<void> markVisit() async {
    if (isSubmitting.value) return;

    // Automatic GPS Freshness Check (< 45 seconds) for ALL customers (PLANNED / UNPLANNED, First-Time / Repeat)
    bool needsGpsRefresh = latitude.value == null ||
        longitude.value == null ||
        photoCapturedAtTime == null ||
        photoCapturedAtIso.isEmpty;

    if (!needsGpsRefresh && photoCapturedAtTime != null) {
      final diffInSeconds = DateTime.now().difference(photoCapturedAtTime!).inSeconds;
      if (diffInSeconds > 45 || diffInSeconds < -5) {
        needsGpsRefresh = true;
      }
    }

    if (needsGpsRefresh) {
      statusMessage.value = 'Refreshing GPS location for check-in...';
      final bool gpsOk = await fetchGPSLocationAndValidate();
      if (!gpsOk) {
        _showErrorSnackbar(
          'Location Error',
          statusMessage.value.isNotEmpty ? statusMessage.value : 'Failed to obtain fresh GPS location for check-in.',
        );
        return;
      }
    }

    // Verify location checks after refresh
    if (!withinRange.value || state.value == CheckInState.outsideRadius) {
      _showErrorSnackbar(
        'Outside Radius',
        'You are outside the allowed customer radius. Cannot proceed with check-in.',
      );
      return;
    }

    if (accuracy.value != null && accuracy.value! > 50.0) {
      _showErrorSnackbar(
        'Weak GPS',
        'GPS accuracy (${accuracy.value!.round()}m) exceeds the permitted 50m limit. Cannot proceed with check-in.',
      );
      return;
    }

    final customerId = outlet.value?.id;
    if (customerId == null || customerId.isEmpty) {
      _showErrorSnackbar('Error', 'Invalid customer identifier.');
      return;
    }

    if (visitType.value == 'PLANNED') {
      final effectivePlanId = (visitPlanId.value != null && visitPlanId.value!.trim().isNotEmpty)
          ? visitPlanId.value!.trim()
          : (outlet.value?.planId != null && outlet.value!.planId!.trim().isNotEmpty
              ? outlet.value!.planId!.trim()
              : null);

      if (effectivePlanId == null || effectivePlanId.isEmpty) {
        _showErrorSnackbar(
          'Validation Error',
          'Visit plan ID is missing for planned visit. Cannot proceed with check-in.',
        );
        return;
      }
      visitPlanId.value = effectivePlanId;
    } else {
      visitPlanId.value = null;
    }

    if (isPhotoRequired && (!userCapturedPhoto.value || !isPhotoTaken.value)) {
      _showErrorSnackbar(
        'Photo Required',
        'Check-in to this customer requires a live shop photo. Please capture a live photo to complete check-in.',
      );
      return;
    }

    isSubmitting.value = true;
    state.value = CheckInState.submitting;

    try {
      VisitCheckInResponse response;
      final String? photoPath = (userCapturedPhoto.value &&
              isPhotoTaken.value &&
              capturedPhotoPath.value != null &&
              File(capturedPhotoPath.value!).existsSync())
          ? capturedPhotoPath.value
          : null;

      if (isFirstTimeCheckIn.value) {
        response = await _ticketRepository.firstTimeCustomerCheckIn(
          customerId: customerId,
          visitType: visitType.value,
          visitPlanId: visitType.value == 'PLANNED' ? visitPlanId.value : null,
          latitude: latitude.value!,
          longitude: longitude.value!,
          accuracy: accuracy.value!,
          photoPath: photoPath,
          photoCapturedAt: photoCapturedAtIso,
          isMockLocation: isMockLocation.value,
        );
      } else {
        response = await _ticketRepository.normalCustomerCheckIn(
          customerId: customerId,
          visitType: visitType.value,
          visitPlanId: visitType.value == 'PLANNED' ? visitPlanId.value : null,
          latitude: latitude.value!,
          longitude: longitude.value!,
          accuracy: accuracy.value!,
          photoPath: photoPath,
          photoCapturedAt: photoCapturedAtIso,
          isMockLocation: isMockLocation.value,
        );
      }

      if (!response.success || response.data == null) {
        throw VisitApiException(
          code: response.code.isNotEmpty ? response.code : 'CHECKIN_FAILED',
          message: response.message.isNotEmpty ? response.message : 'Check-in failed on server.',
          statusCode: 200,
        );
      }

      visitId.value = response.data!.visitId;
      checkInTime.value = response.data!.formattedLocalCheckInTime;
      photoUrl.value = response.data!.photoUrl ?? '';
      distanceM.value = response.data!.distanceM;
      allowedRadiusM.value = response.data!.allowedRadiusM;

      state.value = CheckInState.success;
      Get.rawSnackbar(
        titleText: const Text('Success', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        messageText: const Text('Visit marked successfully!', style: TextStyle(color: Colors.white)),
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade800,
        duration: const Duration(seconds: 3),
        margin: const EdgeInsets.all(12),
        borderRadius: 12,
        icon: const Icon(Icons.check_circle_outline_rounded, color: Colors.white, size: 28),
      );
    } catch (e) {
      if (e is VisitApiException) {
        // 1. Handle VISIT_ALREADY_MARKED (HTTP 409)
        if (e.code == 'VISIT_ALREADY_MARKED' ||
            (e.statusCode == 409 &&
                (e.message.toLowerCase().contains('already visited') ||
                    e.message.toLowerCase().contains('already marked')))) {
          _showErrorSnackbar('Already Visited', e.message, backgroundColor: Colors.orange.shade900,
            duration: const Duration(seconds: 3),);
          isSubmitting.value = false;
          if (Get.isRegistered<TicketsViewModel>()) {
            Get.find<TicketsViewModel>().fetchTickets();
          }
        //  Get.back(result: true);
          return;
        }

        // 2. Handle LOCATION_STALE (HTTP 422) - Automatic GPS Refresh & Retry Once
        if ((e.code == 'LOCATION_STALE' ||
                (e.statusCode == 422 && e.message.toLowerCase().contains('stale'))) &&
            !_hasRetriedLocationStale) {
          _hasRetriedLocationStale = true;
          isSubmitting.value = false;
          statusMessage.value = 'Location data is stale. Fetching fresh GPS coordinates...';
          final bool gpsOk = await fetchGPSLocationAndValidate();
          if (gpsOk && withinRange.value && state.value != CheckInState.outsideRadius) {
            await markVisit();
            return;
          } else {
            _showErrorSnackbar(
              'Location Error',
              statusMessage.value.isNotEmpty
                  ? statusMessage.value
                  : 'Failed to obtain fresh GPS location for check-in.',
            );
            state.value = CheckInState.locationFixed;
            return;
          }
        }

        // 3. Handle CUSTOMER_LOCATION_ALREADY_EXISTS (HTTP 409 fallback to regular check-in)
        if ((e.code == 'CUSTOMER_LOCATION_ALREADY_EXISTS' ||
                e.code == 'LOCATION_ALREADY_EXISTS' ||
                (e.statusCode == 409 && e.message.toLowerCase().contains('already exist'))) &&
            !_hasRetriedRegularCheckIn) {
          _hasRetriedRegularCheckIn = true;
          isFirstTimeCheckIn.value = false;
          isSubmitting.value = false;
          await markVisit();
          return;
        }

        // 4. Handle OUT_OF_RADIUS
        if (e.code == 'OUT_OF_RADIUS') {
          withinRange.value = false;
          if (e.distanceM != null) distanceM.value = e.distanceM!;
          if (e.allowedRadiusM != null) allowedRadiusM.value = e.allowedRadiusM!;
          state.value = CheckInState.outsideRadius;
          statusMessage.value = e.message;
          _showErrorSnackbar('Outside Radius', e.message);
          isSubmitting.value = false;
          return;
        }

        // 5. Handle DAY_CHECKIN_REQUIRED
        if (e.code == 'DAY_CHECKIN_REQUIRED') {
          state.value = CheckInState.attendanceBlocked;
          statusMessage.value = e.message.isNotEmpty ? e.message : 'Check in for the day first';
          _showErrorSnackbar('Attendance Required', statusMessage.value);
          isSubmitting.value = false;
          return;
        }

        _showErrorSnackbar(
          'Check-In Failed',
          e.message.trim().isNotEmpty ? e.message : 'Check-in failed. Please try again.',
        );
      } else {
        _showErrorSnackbar('Check-In Failed',
          e.toString().replaceAll('Exception: ', ''),
        );
      }
      state.value = CheckInState.locationFixed;
    } finally {
      isSubmitting.value = false;
    }
  }

  void finishCheckIn() {
    Get.offNamed(
      '/visit_details_view',
      arguments: {
        'visitId': visitId.value,
        'outlet': outlet.value,
      },
    );
  }
}
