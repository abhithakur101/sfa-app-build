import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import '../../core/utils/shared_prefs_manager.dart';
import '../../domain/repositories/attendance_repository.dart';
import '../../data/models/attendance_request.dart';
import '../../data/datasource/remote/dashboard_api_service.dart';
import '../../data/datasource/remote/visit_api_service.dart';
import '../../routes/route_names.dart';
import '../controllers/employee_profile_controller.dart';
import '../../data/models/employee_profile_model.dart';
import '../dashboard/dashboard_viewmodel.dart';

// Top-level function for background isolate image processing
Future<Uint8List?> _compressImageInIsolate(Uint8List originalBytes) async {
  img.Image? decodedImage = img.decodeImage(originalBytes);
  if (decodedImage == null) return null;

  img.Image resizedImage = decodedImage;
  if (decodedImage.width > 1280 || decodedImage.height > 1280) {
    if (decodedImage.width > decodedImage.height) {
      resizedImage = img.copyResize(
        decodedImage,
        width: 1280,
        interpolation: img.Interpolation.linear,
      );
    } else {
      resizedImage = img.copyResize(
        decodedImage,
        height: 1280,
        interpolation: img.Interpolation.linear,
      );
    }
  }
  return img.encodeJpg(resizedImage, quality: 75);
}

enum AttendanceLoaderState {
  hidden,
  loading,
  success,
  failure,
}

class HomeViewModel extends GetxController {
  final AttendanceRepository _attendanceRepository;
  final DashboardApiService _dashboardApiService = DashboardApiService();

  HomeViewModel(this._attendanceRepository);

  final userName = 'User'.obs;
  final role = 'Field User'.obs;
  final currentDate = 'SAT 22 AUG'.obs;

  // SFA Dashboard API Observables
  final employeeCode = ''.obs;
  final designation = ''.obs;
  final beatName = ''.obs;

  final canCheckIn = RxnBool();
  final canCheckOut = RxnBool();
  final staleOpenFromPreviousDay = false.obs;

  // Summary Counters
  final plannedVisitsCount = RxnNum();
  final completedVisitsCount = RxnNum();
  final inProgressVisitsCount = RxnNum();
  final pendingVisitsCount = RxnNum();
  final unplannedVisitsCount = RxnNum();
  final ordersCountVal = RxnNum();
  final ordersValueVal = RxnNum();

  // Dynamic Lists & Data Objects
  final todayBusinessItems = <TodayBusinessItem>[].obs;
  final journeyItems = <JourneyItem>[].obs;
  final journeySummary = Rxn<JourneySummary>();
  final targetKpisData = Rxn<TargetKpisInfo>();

  // Coverage Metrics
  final coveragePlanned = RxnNum();
  final coverageVisited = RxnNum();
  final coverageProductive = RxnNum();
  final coveragePercentVal = RxnNum();
  final productivityPercentVal = RxnNum();

  // Performance Metrics
  final salesCurrentVal = RxnNum();
  final salesPreviousVal = RxnNum();
  final salesChangePercentVal = RxnNum();
  final coverageCurrentVal = RxnNum();
  final coveragePreviousVal = RxnNum();
  final coverageChangePercentVal = RxnNum();
  final productivityCurrentVal = RxnNum();
  final productivityPreviousVal = RxnNum();
  final productivityChangePercentVal = RxnNum();
  final collectionVal = RxnNum();
  final newBusinessVal = RxnNum();
  final rankVal = RxnNum();

  // Data Availability Flags
  final ordersAvailable = true.obs;
  final collectionAvailable = false.obs;
  final newBusinessAvailable = false.obs;
  final rankAvailable = false.obs;
  final lateStatusAvailable = true.obs;
  final targetsAvailable = false.obs;

  // SFA Data Observables
  final revenue = '14,715'.obs;
  final targetRevenue = '0.0'.obs;
  final revenueProgress = 0.0.obs;

  final visitsCount = '0/0'.obs;
  final orderedCount = '0'.obs;
  final newCustCount = '0'.obs;
  final distanceKM = '0.0'.obs;

  final presentStatus = 'All in'.obs;
  final auditsCount = '3 tickets'.obs;
  final beatPlanProgress = '0/0'.obs;

  // Loyalty Data Observables
  final scannedCoupons = '0'.obs;
  final loyaltyPoints = '0'.obs;
  final invoiceCount = '0'.obs;
  final invoiceQty = '0'.obs;
  final invoiceValue = '₹0.0'.obs;

  final isDayStarted = false.obs;
  final attendanceStatus = ''.obs; // CHECKED_IN, CHECKED_OUT
  final attendanceUuid = RxnString();
  final isAttendanceLoading = false.obs;
  final isFetchingAttendanceStatus = false.obs;

  // Loader Overlay Observables
  final loaderState = AttendanceLoaderState.hidden.obs;
  final loaderTitleText = 'Marking Attendance'.obs;
  final loaderStepText = 'Fetching your location...'.obs;
  final loaderSuccessTitleText = 'Attendance Marked'.obs;
  final loaderSuccessMessageText = 'Your attendance has been recorded successfully.'.obs;
  final loaderErrorMessage = ''.obs;

  // Top Tab Navigation
  final selectedTopTabIndex = 0.obs;

  // Period Selector Logic
  final selectedPeriod = 'Today'.obs;

  void changeTopTabIndex(int index) {
    selectedTopTabIndex.value = index;
  }

  void changePeriod(String period) {
    selectedPeriod.value = period;
    updateMetricsForPeriod(period);
  }

  void updateMetricsForPeriod(String period) {
    // Simulating dynamic data updates based on period
    switch (period) {
      case 'Today':
        revenue.value = '14,715';
        targetRevenue.value = '25,000';
        visitsCount.value = '1/5';
        orderedCount.value = '1';
        newCustCount.value = '0';
        distanceKM.value = '12.5';
        beatPlanProgress.value = '1/5';

        // Loyalty
        scannedCoupons.value = '2';
        loyaltyPoints.value = '50';
        invoiceCount.value = '1';
        invoiceQty.value = '5';
        invoiceValue.value = '₹12,400';
        break;
      case 'Week':
        revenue.value = '84,250';
        targetRevenue.value = '1,50,000';
        visitsCount.value = '12/35';
        orderedCount.value = '8';
        newCustCount.value = '3';
        distanceKM.value = '145.8';
        beatPlanProgress.value = '12/35';

        // Loyalty
        scannedCoupons.value = '15';
        loyaltyPoints.value = '450';
        invoiceCount.value = '8';
        invoiceQty.value = '42';
        invoiceValue.value = '₹68,500';
        break;
      case 'Month':
        revenue.value = '3,20,400';
        targetRevenue.value = '5,00,000';
        visitsCount.value = '45/150';
        orderedCount.value = '32';
        newCustCount.value = '12';
        distanceKM.value = '620.0';
        beatPlanProgress.value = '45/150';

        // Loyalty
        scannedCoupons.value = '58';
        loyaltyPoints.value = '1,850';
        invoiceCount.value = '32';
        invoiceQty.value = '185';
        invoiceValue.value = '₹2,95,000';
        break;
    }
  }

  @override
  void onInit() {
    super.onInit();
    try {
      currentDate.value = DateFormat('EEE d MMM').format(DateTime.now()).toUpperCase();
    } catch (_) {}
    loadUserData();
    updateMetricsForPeriod('Today');
    fetchTodayAttendanceStatus();
    fetchDashboardHomeApi();
  }

  Future<void> fetchDashboardHomeApi() async {
    try {
      final response = await _dashboardApiService.getDashboardHome();
      if (response.success && response.data != null) {
        final data = response.data!;

        // date
        if (data.date != null && data.date!.isNotEmpty) {
          try {
            final parsed = DateTime.parse(data.date!);
            currentDate.value = DateFormat('EEE d MMM').format(parsed).toUpperCase();
          } catch (_) {
            currentDate.value = data.date!;
          }
        }

        // employee
        if (data.employee != null) {
          if (data.employee!.name != null && data.employee!.name!.isNotEmpty) {
            userName.value = data.employee!.name!;
          }
          if (data.employee!.employeeCode != null) {
            employeeCode.value = data.employee!.employeeCode!;
          }
          if (data.employee!.designation != null) {
            designation.value = data.employee!.designation!;
            role.value = data.employee!.designation!;
          }
        }

        // beat
        if (data.beat != null && data.beat!.name != null && data.beat!.name!.isNotEmpty) {
          beatName.value = data.beat!.name!;
        }

        // attendance
        if (data.attendance != null) {
          if (data.attendance!.status != null && data.attendance!.status!.isNotEmpty) {
            final rawStatus = data.attendance!.status!.toUpperCase().trim();
            attendanceStatus.value = rawStatus;
            if (rawStatus == 'CHECKED_IN' ||
                rawStatus == 'MARKED' ||
                rawStatus == 'PRESENT' ||
                rawStatus == 'OPEN' ||
                rawStatus == 'ACTIVE' ||
                rawStatus == 'IN_PROGRESS') {
              isDayStarted.value = true;
              presentStatus.value = 'Marked';
            } else if (rawStatus == 'NOT_MARKED') {
              isDayStarted.value = false;
              presentStatus.value = 'Not Marked';
            } else if (rawStatus == 'CHECKED_OUT' ||
                rawStatus == 'COMPLETED' ||
                rawStatus == 'CLOSED') {
              isDayStarted.value = false;
              presentStatus.value = 'Checked Out';
            }
          }
          canCheckIn.value = data.attendance!.canCheckIn;
          canCheckOut.value = data.attendance!.canCheckOut;
          staleOpenFromPreviousDay.value = data.attendance!.staleOpenFromPreviousDay ?? false;
        }

        // todaySummary
        if (data.todaySummary != null) {
          plannedVisitsCount.value = data.todaySummary!.plannedVisits;
          completedVisitsCount.value = data.todaySummary!.completedVisits;
          inProgressVisitsCount.value = data.todaySummary!.inProgressVisits;
          pendingVisitsCount.value = data.todaySummary!.pendingVisits;
          unplannedVisitsCount.value = data.todaySummary!.unplannedVisits;
          ordersCountVal.value = data.todaySummary!.ordersCount;
          ordersValueVal.value = data.todaySummary!.ordersValue;

          if (plannedVisitsCount.value != null) {
            final done = completedVisitsCount.value ?? 0;
            visitsCount.value = '$done/${plannedVisitsCount.value}';
          }
          if (ordersCountVal.value != null) {
            orderedCount.value = ordersCountVal.value.toString();
          }
        }

        // todayBusiness
        if (data.todayBusiness != null) {
          todayBusinessItems.assignAll(data.todayBusiness!);
        }

        // journey
        if (data.journey != null) {
          journeyItems.assignAll(data.journey!);
        }
        if (data.journeySummary != null) {
          journeySummary.value = data.journeySummary;
        }

        // targetKpis
        if (data.targetKpis != null) {
          targetKpisData.value = data.targetKpis;
        }

        // coverage
        if (data.coverage != null) {
          coveragePlanned.value = data.coverage!.plannedVisits;
          coverageVisited.value = data.coverage!.visited;
          coverageProductive.value = data.coverage!.productive;
          coveragePercentVal.value = data.coverage!.coveragePercent;
          productivityPercentVal.value = data.coverage!.productivityPercent;
        }

        // performance
        if (data.performance != null) {
          salesCurrentVal.value = data.performance!.sales?.current;
          salesPreviousVal.value = data.performance!.sales?.previous;
          salesChangePercentVal.value = data.performance!.sales?.changePercent;

          if (salesCurrentVal.value != null) {
            revenue.value = salesCurrentVal.value!.round().toString();
          }

          coverageCurrentVal.value = data.performance!.coverage?.current;
          coveragePreviousVal.value = data.performance!.coverage?.previous;
          coverageChangePercentVal.value = data.performance!.coverage?.changePercent;

          productivityCurrentVal.value = data.performance!.productivity?.current;
          productivityPreviousVal.value = data.performance!.productivity?.previous;
          productivityChangePercentVal.value = data.performance!.productivity?.changePercent;

          collectionVal.value = data.performance!.collection;
          newBusinessVal.value = data.performance!.newBusiness;
          rankVal.value = data.performance!.rank;
        }

        // dataAvailability
        if (data.dataAvailability != null) {
          ordersAvailable.value = data.dataAvailability!.orders;
          collectionAvailable.value = data.dataAvailability!.collection;
          newBusinessAvailable.value = data.dataAvailability!.newBusiness;
          rankAvailable.value = data.dataAvailability!.rank;
          lateStatusAvailable.value = data.dataAvailability!.lateStatus;
          targetsAvailable.value = data.dataAvailability!.targets;
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error in fetchDashboardHomeApi: $e");
      }
    }
  }

  Future<void> fetchTodayAttendanceStatus() async {
    try {
      isFetchingAttendanceStatus.value = true;
      final response = await _attendanceRepository.getTodayAttendance();
      if (response.success && response.data != null) {
        final rawStatus = response.data!.status.toUpperCase().trim();
        attendanceStatus.value = rawStatus;

        if (rawStatus == 'CHECKED_IN' ||
            rawStatus == 'MARKED' ||
            rawStatus == 'PRESENT' ||
            rawStatus == 'OPEN' ||
            rawStatus == 'ACTIVE' ||
            rawStatus == 'IN_PROGRESS') {
          isDayStarted.value = true;
          presentStatus.value = 'Marked';
        } else if (rawStatus == 'CHECKED_OUT' ||
            rawStatus == 'COMPLETED' ||
            rawStatus == 'CLOSED') {
          isDayStarted.value = false;
          presentStatus.value = 'Checked Out';
        } else {
          isDayStarted.value = false;
          presentStatus.value = 'Not Marked';
        }
      } else {
        if (attendanceStatus.value.isEmpty) {
          attendanceStatus.value = 'NOT_MARKED';
          isDayStarted.value = false;
          presentStatus.value = 'Not Marked';
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[HomeViewModel] fetchTodayAttendanceStatus warning: $e');
      }
    } finally {
      isFetchingAttendanceStatus.value = false;
    }
  }

  void loadUserData() {
    final savedName = SharedPrefsManager.getName();
    if (savedName != null && savedName.isNotEmpty) {
      userName.value = savedName;
    }

    final savedRoles = SharedPrefsManager.getRoles();
    if (savedRoles.isNotEmpty) {
      role.value = savedRoles.join(', ');
    }

    // Sync from centralized EmployeeProfileController
    final profileCtrl = EmployeeProfileController.instance;
    ever(profileCtrl.profile, (EmployeeProfile? p) {
      if (p != null) {
        _applyProfileToHome(p);
      }
    });
    if (profileCtrl.profile.value != null) {
      _applyProfileToHome(profileCtrl.profile.value!);
    }
  }

  void _applyProfileToHome(EmployeeProfile p) {
    if (p.effectiveName.isNotEmpty && p.effectiveName != '-') {
      userName.value = p.effectiveName;
    }
    if (p.formattedDesignation != '-') {
      designation.value = p.formattedDesignation;
      role.value = p.formattedDesignation;
    }
    if (p.formattedEmployeeCode != '-') {
      employeeCode.value = p.formattedEmployeeCode;
    }
  }

  Future<void> performAttendance(String imagePath, bool isCheckIn) async {
    if (isAttendanceLoading.value) {
      debugPrint('[HomeViewModel] Attendance operation already in progress. Ignoring duplicate trigger.');
      return;
    }

    isAttendanceLoading.value = true;
    loaderErrorMessage.value = '';
    loaderStepText.value = 'Fetching your location...';

    if (isCheckIn) {
      loaderTitleText.value = 'Marking Attendance';
      loaderSuccessTitleText.value = 'Attendance Marked';
      loaderSuccessMessageText.value = 'Your attendance has been recorded successfully.';
    } else {
      loaderTitleText.value = 'Ending Your Day';
      loaderSuccessTitleText.value = 'Checked Out Successfully!';
      loaderSuccessMessageText.value = 'Your day has been successfully ended.';
    }

    loaderState.value = AttendanceLoaderState.loading;
    String? createdTempPath;
    bool success = false;
    String? failureErrorMessage;

    try {
      // 1. Get Location with Service check & Timeout Limit
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Location services (GPS) are disabled on your device. Please turn on Location in settings and try again.');
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Location permission denied. Please grant location permission to proceed.');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception('Location permissions are permanently denied. Please enable location permissions in system settings.');
      }

      Position? position;
      try {
        position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 12),
          ),
        );
      } catch (locErr) {
        if (kDebugMode) {
          debugPrint('[HomeViewModel] GPS current position timeout/error ($locErr). Fetching last known position...');
        }
        position = await Geolocator.getLastKnownPosition();
        if (position == null) {
          throw Exception('Unable to acquire current GPS location. Please ensure location services are active and try again.');
        }
      }

      // 2. Prepare Selfie - Resize, Compress, and Detailed Size Diagnostics
      loaderStepText.value = 'Verifying your location...';

      final File imageFile = File(imagePath);
      if (!await imageFile.exists()) {
        throw Exception("Captured selfie image file not found.");
      }

      final Uint8List originalBytes = await imageFile.readAsBytes();
      final double originalSizeMB = originalBytes.length / (1024 * 1024);

      img.Image? decodedOriginal = img.decodeImage(originalBytes);
      final int origWidth = decodedOriginal?.width ?? 0;
      final int origHeight = decodedOriginal?.height ?? 0;

      // Perform Compression and Resizing
      final Uint8List? compressedBytes = await compute(_compressImageInIsolate, originalBytes);
      if (compressedBytes == null) {
        throw Exception("Failed to process captured image.");
      }

      final double compressedSizeMB = compressedBytes.length / (1024 * 1024);
      img.Image? decodedCompressed = img.decodeImage(compressedBytes);
      final int compWidth = decodedCompressed?.width ?? 0;
      final int compHeight = decodedCompressed?.height ?? 0;
      final double savedPercent = originalBytes.length > 0
          ? ((originalBytes.length - compressedBytes.length) / originalBytes.length) * 100
          : 0;

      if (kDebugMode) {
        final buffer = StringBuffer();
        buffer.writeln("\n========== PROFILE / SELFIE IMAGE OPTIMIZATION REPORT ==========");
        buffer.writeln("Original Image Size    : ${originalSizeMB.toStringAsFixed(2)} MB (${(originalBytes.length / 1024).toStringAsFixed(1)} KB)");
        buffer.writeln("Original Dimensions    : ${origWidth}x${origHeight} px");
        buffer.writeln("Compressed Image Size  : ${compressedSizeMB.toStringAsFixed(2)} MB (${(compressedBytes.length / 1024).toStringAsFixed(1)} KB)");
        buffer.writeln("Compressed Dimensions  : ${compWidth}x${compHeight} px");
        buffer.writeln("Storage/Network Saved  : ${savedPercent.toStringAsFixed(1)}%");
        buffer.writeln("=================================================================\n");
        debugPrint(buffer.toString());
      }

      final tempDir = await getTemporaryDirectory();
      createdTempPath = '${tempDir.path}/selfie_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final compressedFile = File(createdTempPath);
      await compressedFile.writeAsBytes(compressedBytes);

      // 3. Create Request with standardized data
      loaderStepText.value = isCheckIn ? 'Marking your attendance...' : 'Ending your day...';

      final now = DateTime.now().toUtc();
      final capturedAt = "${now.toIso8601String().split('.').first}.000Z";

      final request = AttendanceRequest(
        selfie: createdTempPath,
        latitude: double.parse(position.latitude.toStringAsFixed(6)),
        longitude: double.parse(position.longitude.toStringAsFixed(6)),
        accuracyMeters: position.accuracy,
        capturedAt: capturedAt,
      );

      // 4. Call API
      if (isCheckIn) {
        final response = await _attendanceRepository.checkIn(request);
        if (response.success && response.data != null) {
          attendanceUuid.value = response.data!.attendanceUuid;
          attendanceStatus.value = response.data!.status;
          isDayStarted.value = true;
          presentStatus.value = 'Marked';
          canCheckIn.value = false;
          canCheckOut.value = true;

          loaderState.value = AttendanceLoaderState.success;
          success = true;
          await Future.delayed(const Duration(milliseconds: 1400));
        } else {
          final errStr = response.message.isNotEmpty
              ? response.message
              : 'Attendance was not confirmed. Please try again.';
          throw Exception(errStr);
        }
      } else {
        final response = await _attendanceRepository.checkOut(request);
        if (response.success && response.data != null) {
          attendanceStatus.value = response.data!.status;
          isDayStarted.value = false;
          canCheckIn.value = false;
          canCheckOut.value = false;

          loaderState.value = AttendanceLoaderState.success;
          success = true;
          await Future.delayed(const Duration(milliseconds: 1400));
        } else {
          final errStr = response.message.isNotEmpty
              ? response.message
              : 'Check-out was not confirmed. Please try again.';
          throw Exception(errStr);
        }
      }
    } catch (e) {
      final msg = e.toString().replaceAll('Exception: ', '');
      loaderErrorMessage.value = msg;
      failureErrorMessage = msg;
      loaderState.value = AttendanceLoaderState.failure;
      await Future.delayed(const Duration(milliseconds: 2000));
    } finally {
      // 5. Cleanup temporary selfie files
      if (createdTempPath != null) {
        try {
          final fileToDelete = File(createdTempPath);
          if (await fileToDelete.exists()) {
            await fileToDelete.delete();
            if (kDebugMode) {
              debugPrint("[HomeViewModel] Cleaned up temp compressed selfie file: $createdTempPath");
            }
          }
        } catch (cleanupErr) {
          if (kDebugMode) {
            debugPrint("[HomeViewModel] Temp file cleanup warning: $cleanupErr");
          }
        }
      }
      try {
        final origFile = File(imagePath);
        if (await origFile.exists() && origFile.path.contains('cache')) {
          await origFile.delete();
        }
      } catch (_) {}

      loaderState.value = AttendanceLoaderState.hidden;
      isAttendanceLoading.value = false;

      // Always sync state from backend
      fetchTodayAttendanceStatus();
      fetchDashboardHomeApi();
    }

    if (!success && failureErrorMessage != null) {
      _showAttendanceErrorDialog(
        title: isCheckIn ? 'Mark Attendance Failed' : 'End Day Failed',
        message: failureErrorMessage,
        imagePath: imagePath,
        isCheckIn: isCheckIn,
      );
    }
  }

  void _showAttendanceErrorDialog({
    required String title,
    required String message,
    required String imagePath,
    required bool isCheckIn,
  }) {
    final bool isUnauthorized = message.toLowerCase().contains('session expired') ||
        message.toLowerCase().contains('unauthorized') ||
        message.toLowerCase().contains('login again');

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.error_outline_rounded, color: Colors.redAccent, size: 28),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Text(
          message,
          style: const TextStyle(fontSize: 14, color: Colors.black87),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Close', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w600)),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              if (isUnauthorized) {
                Get.toNamed(RoutesName.attendance_camera_view, arguments: {'isCheckIn': isCheckIn});
              } else {
                performAttendance(imagePath, isCheckIn);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3B3F94),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text(
              isUnauthorized ? 'Re-open Camera' : 'Retry',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }

  void startDay(String proofPath) {
    // This method is now replaced by performAttendance
    performAttendance(proofPath, true);
  }

  Future<void> refreshHome() async {
    loadUserData();
    await fetchTodayAttendanceStatus();
    await fetchDashboardHomeApi();
  }

  /// Handles Order Quick Action click with visit validation.
  /// Scenario A: If user has an active visit, navigate directly to Order screen preserving visit context.
  /// Scenario B: If no active visit exists, display dialog prompting user to start a visit.
  Future<void> handleOrderQuickAction() async {
    Get.dialog(
      const Center(
        child: CircularProgressIndicator(
          color: Color(0xFF555ABC),
        ),
      ),
      barrierDismissible: false,
    );

    try {
      final visitApiService = Get.isRegistered<VisitApiService>()
          ? Get.find<VisitApiService>()
          : VisitApiService();

      final activeRes = await visitApiService.getActiveVisit();

      if (Get.isDialogOpen == true) {
        Get.back();
      }

      if (activeRes.hasActiveVisit && activeRes.activeVisit != null) {
        final active = activeRes.activeVisit!;
        Get.toNamed(
          RoutesName.order_view,
          arguments: {
            'customerUuid': active.customerUuid,
            'customerName': active.customerName,
            'visitId': active.visitId,
            'activeVisit': active,
          },
        );
      } else {
        _showNoActiveVisitDialog();
      }
    } catch (e) {
      if (Get.isDialogOpen == true) {
        Get.back();
      }
      Get.dialog(
        AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Row(
            children: const [
              Icon(Icons.warning_amber_rounded, color: Colors.orangeAccent, size: 28),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Visit Check Error',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          content: Text(
            'Unable to check active visit status: ${e.toString().replaceAll('Exception: ', '')}',
            style: const TextStyle(fontSize: 14, color: Colors.black87),
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: const Text('OK', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF555ABC))),
            ),
          ],
        ),
      );
    }
  }

  void _showNoActiveVisitDialog() {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        elevation: 10,
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: Color(0xFFEFF6FF),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.storefront_outlined,
                  color: Color(0xFF555ABC),
                  size: 38,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Active Visit Required',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF17193F),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              const Text(
                'Please start a customer visit before creating an order.',
                style: TextStyle(
                  fontSize: 13.5,
                  color: Color(0xFF6B6F93),
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: BorderSide(color: Colors.grey.shade300),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          color: Color(0xFF6B6F93),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back();
                        if (Get.isRegistered<DashboardViewModel>()) {
                          Get.find<DashboardViewModel>().changeTabIndex(2);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF555ABC),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Start Visit',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
