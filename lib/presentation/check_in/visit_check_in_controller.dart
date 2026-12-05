import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:image/image.dart' as img;
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';

import '../../data/datasource/remote/attendance_api_service.dart';
import '../../data/datasource/remote/visit_plans_api_service.dart';
import '../../data/datasource/remote/visit_api_service.dart';
import '../../data/repositories/ticket_repository_impl.dart';
import '../../data/models/visit_check_in_models.dart';
import '../../domain/entities/outlet.dart';
import '../../domain/repositories/ticket_repository.dart';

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
  final isFirstTimeCheckIn = false.obs;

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

    // Parse arguments
    if (Get.arguments != null) {
      if (Get.arguments is Outlet) {
        outlet.value = Get.arguments as Outlet;
      } else if (Get.arguments is Map) {
        final map = Get.arguments as Map;
        if (map['outlet'] is Outlet) {
          outlet.value = map['outlet'] as Outlet;
        }
        if (map['visitType'] != null) {
          visitType.value = map['visitType'].toString();
        }
        if (map['visitPlanId'] != null) {
          visitPlanId.value = map['visitPlanId'].toString();
        }
      }
    }

    if (outlet.value?.alreadyVisited == true) {
      _setupAlreadyVisitedPhoto();
    }

    checkAttendanceAndFetchLocation();
  }

  Future<void> _setupAlreadyVisitedPhoto() async {
    try {
      final tempDir = await getTemporaryDirectory();
      final tempFile = File('${tempDir.path}/saved_shop_${outlet.value?.id ?? "customer"}.jpg');
      if (!await tempFile.exists()) {
        final dummyJpgBytes = Uint8List.fromList([
          0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10, 0x4A, 0x46, 0x49, 0x46, 0x00, 0x01,
          0x01, 0x01, 0x00, 0x48, 0x00, 0x48, 0x00, 0x00, 0xFF, 0xDB, 0x00, 0x43,
          0x00, 0xFF, 0xC0, 0x00, 0x0B, 0x08, 0x00, 0x01, 0x00, 0x01, 0x01, 0x01,
          0x11, 0x00, 0xFF, 0xC4, 0x00, 0x1F, 0x00, 0x00, 0x01, 0x05, 0x01, 0x01,
          0x01, 0x01, 0x01, 0x01, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
          0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07, 0x08, 0x09, 0x0A, 0x0B, 0xFF,
          0xDA, 0x00, 0x08, 0x01, 0x01, 0x00, 0x00, 0x3F, 0x00, 0xBF, 0x00, 0xFF, 0xD9
        ]);
        await tempFile.writeAsBytes(dummyJpgBytes);
      }
      capturedPhotoPath.value = tempFile.path;
      isPhotoTaken.value = true;
      photoCapturedAtTime = DateTime.now();

      final now = photoCapturedAtTime!;
      final offsetHours = now.timeZoneOffset.inHours.toString().padLeft(2, '0');
      final offsetMins = (now.timeZoneOffset.inMinutes % 60).toString().padLeft(2, '0');
      final sign = now.timeZoneOffset.isNegative ? '-' : '+';
      final tzString = "$sign$offsetHours:$offsetMins";

      final baseIso = DateFormat("yyyy-MM-dd'T'HH:mm:ss").format(now);
      photoCapturedAtIso = "$baseIso$tzString";
    } catch (e) {
      if (kDebugMode) {
        print("Error setting up already visited photo: $e");
      }
    }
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
  Future<void> fetchGPSLocationAndValidate() async {
    state.value = CheckInState.fetchingLocation;
    statusMessage.value = 'Fetching fresh GPS coordinates...';

    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          state.value = CheckInState.errorPermissionDenied;
          statusMessage.value = 'Location permission denied. Please grant location access.';
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        state.value = CheckInState.errorPermissionDenied;
        statusMessage.value = 'Location permission is permanently denied. Enable it in device settings.';
        return;
      }

      final bool isGpsEnabled = await Geolocator.isLocationServiceEnabled();
      if (!isGpsEnabled) {
        state.value = CheckInState.errorWeakGps;
        statusMessage.value = 'GPS is disabled. Please turn on location services on your device.';
        return;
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
      _updateGpsTimestamp(position.timestamp ?? DateTime.now());

      // Accuracy check (must be <= 50 metres)
      if (position.accuracy > 50.0) {
        state.value = CheckInState.errorWeakGps;
        statusMessage.value = 'GPS accuracy is ${position.accuracy.round()}m. Accuracy of 50m or better is required.';
        return;
      }

      // Always validate location with server first to let backend dictate whether this customer has a saved location / repeat visit
      await _validateLocationWithServer();
    } catch (e) {
      if (kDebugMode) {
        print("Error fetching location: $e");
      }
      state.value = CheckInState.errorWeakGps;
      statusMessage.value = 'Failed to fetch location. Please ensure GPS is enabled and try again.';
    }
  }

  void _updateGpsTimestamp(DateTime timestamp) {
    photoCapturedAtTime = timestamp;
    final offsetHours = timestamp.timeZoneOffset.inHours.abs().toString().padLeft(2, '0');
    final offsetMins = (timestamp.timeZoneOffset.inMinutes.abs() % 60).toString().padLeft(2, '0');
    final sign = timestamp.timeZoneOffset.isNegative ? '-' : '+';
    final tzString = "$sign$offsetHours:$offsetMins";

    final baseIso = DateFormat("yyyy-MM-dd'T'HH:mm:ss").format(timestamp);
    photoCapturedAtIso = "$baseIso$tzString";
  }

  /// 3. Call Validate Location API (API 1)
  Future<void> _validateLocationWithServer() async {
    final customerId = outlet.value?.id;
    if (customerId == null || customerId.isEmpty) {
      state.value = CheckInState.locationFixed;
      return;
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

      isFirstTimeCheckIn.value = false; // Server validated location exists -> repeat visit

      if (res.data != null) {
        withinRange.value = res.data!.withinRange;
        distanceM.value = res.data!.distanceM;
        allowedRadiusM.value = res.data!.allowedRadiusM;

        if (!withinRange.value) {
          state.value = CheckInState.outsideRadius;
          statusMessage.value = res.message.isNotEmpty ? res.message : 'You are outside the allowed radius.';
        } else {
          state.value = CheckInState.locationFixed;
          statusMessage.value = 'Location fixed. You are within range.';
        }
      }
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
          return;
        } else if (e.code == 'DAY_CHECKIN_REQUIRED') {
          state.value = CheckInState.attendanceBlocked;
          statusMessage.value = e.message;
          return;
        }
      }
      state.value = CheckInState.errorServer;
      statusMessage.value = e.toString().replaceAll('Exception: ', '');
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

    // Compress image if file size > 5 MB
    if (bytes > 5 * 1024 * 1024) {
      try {
        final imageBytes = await file.readAsBytes();
        final decoded = img.decodeImage(imageBytes);
        if (decoded != null) {
          final compressed = img.encodeJpg(decoded, quality: 80);
          final tempDir = await getTemporaryDirectory();
          final targetFile = File('${tempDir.path}/shop_compressed_${DateTime.now().millisecondsSinceEpoch}.jpg');
          await targetFile.writeAsBytes(compressed);
          finalPath = targetFile.path;
        }
      } catch (e) {
        if (kDebugMode) {
          print("Compression error: $e");
        }
      }
    }

    capturedPhotoPath.value = finalPath;
    _updateGpsTimestamp(DateTime.now());
    isPhotoTaken.value = true;
  }

  void retakePhoto() {
    isPhotoTaken.value = false;
    capturedPhotoPath.value = null;
  }

  bool _hasRetriedRegularCheckIn = false;

  /// 5. Submit Check-In (API 2 or API 3)
  Future<void> markVisit() async {
    if (isSubmitting.value) return;

    // Ensure GPS timestamp is set
    if (photoCapturedAtIso.isEmpty) {
      _updateGpsTimestamp(photoCapturedAtTime ?? DateTime.now());
    }

    // Verify photo / GPS timestamp freshness (< 60 seconds)
    if (outlet.value?.alreadyVisited != true && photoCapturedAtTime != null) {
      final diff = DateTime.now().difference(photoCapturedAtTime!);
      if (diff.inSeconds > 60 || diff.inSeconds < -5) {
        Get.snackbar('Location Stale', 'GPS location timestamp is older than 60 seconds. Please refresh your location.');
        return;
      }
    }

    final customerId = outlet.value?.id;
    if (customerId == null || customerId.isEmpty) {
      Get.snackbar('Error', 'Invalid customer identifier.');
      return;
    }

    isSubmitting.value = true;
    state.value = CheckInState.submitting;

    try {
      VisitCheckInResponse response;
      final String? photoPath = isPhotoTaken.value ? capturedPhotoPath.value : null;

      if (isFirstTimeCheckIn.value) {
        response = await _ticketRepository.firstTimeCustomerCheckIn(
          customerId: customerId,
          visitType: visitType.value,
          visitPlanId: visitType.value == 'PLANNED' ? visitPlanId.value : null,
          latitude: latitude.value ?? 0.0,
          longitude: longitude.value ?? 0.0,
          accuracy: accuracy.value ?? 0.0,
          photoPath: photoPath,
          photoCapturedAt: photoCapturedAtIso,
          isMockLocation: isMockLocation.value,
        );
      } else {
        response = await _ticketRepository.normalCustomerCheckIn(
          customerId: customerId,
          visitType: visitType.value,
          visitPlanId: visitType.value == 'PLANNED' ? visitPlanId.value : null,
          latitude: latitude.value ?? 0.0,
          longitude: longitude.value ?? 0.0,
          accuracy: accuracy.value ?? 0.0,
          photoPath: photoPath,
          photoCapturedAt: photoCapturedAtIso,
          isMockLocation: isMockLocation.value,
        );
      }

      if (response.data != null) {
        visitId.value = response.data!.visitId;
        checkInTime.value = response.data!.formattedLocalCheckInTime;
        photoUrl.value = response.data!.photoUrl ?? '';
        distanceM.value = response.data!.distanceM;
        allowedRadiusM.value = response.data!.allowedRadiusM;
      }

      state.value = CheckInState.success;
      Get.snackbar('Success', 'Visit marked successfully!');
    } catch (e) {
      if (e is VisitApiException) {
        if ((e.code == 'CUSTOMER_LOCATION_ALREADY_EXISTS' ||
            e.code == 'LOCATION_ALREADY_EXISTS' ||
            e.code == '409' ||
            e.message.toLowerCase().contains('already exist')) &&
            !_hasRetriedRegularCheckIn) {
          _hasRetriedRegularCheckIn = true;
          isFirstTimeCheckIn.value = false;
          isSubmitting.value = false;
          await markVisit();
          return;
        } else if (e.code == 'OUT_OF_RADIUS') {
          withinRange.value = false;
          if (e.distanceM != null) distanceM.value = e.distanceM!;
          if (e.allowedRadiusM != null) allowedRadiusM.value = e.allowedRadiusM!;
          state.value = CheckInState.outsideRadius;
          statusMessage.value = e.message;
          isSubmitting.value = false;
          return;
        } else if (e.code == 'DAY_CHECKIN_REQUIRED') {
          state.value = CheckInState.attendanceBlocked;
          statusMessage.value = 'Check in for the day first';
          isSubmitting.value = false;
          return;
        } else if (e.code == 'PHOTO_REQUIRED' || e.code == 'FIRST_VISIT_PHOTO_REQUIRED' || e.message.toLowerCase().contains('photo')) {
          Get.snackbar(
            'Photo Required',
            'First visit to this customer requires a check-in photo. Please capture a live photo to complete check-in.',
            snackPosition: SnackPosition.BOTTOM,
            duration: const Duration(seconds: 4),
          );
          isSubmitting.value = false;
          state.value = CheckInState.locationFixed;
          return;
        }

        Get.snackbar('Check-In Failed', e.message);
      } else {
        Get.snackbar('Check-In Failed', e.toString().replaceAll('Exception: ', ''));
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
