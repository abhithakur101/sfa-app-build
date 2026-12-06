import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';

import '../../data/datasource/remote/visit_api_service.dart';
import '../../data/datasource/remote/visit_plans_api_service.dart';
import '../../data/models/visit_check_in_models.dart';
import '../../data/models/visit_details_models.dart';
import '../../data/repositories/ticket_repository_impl.dart';
import '../../domain/entities/outlet.dart';
import '../../domain/repositories/ticket_repository.dart';
import '../account/attendance_viewmodel.dart';
import '../home/home_viewmodel.dart';
import 'tickets_viewmodel.dart';

class VisitDetailsViewModel extends GetxController {
  late final TicketRepository _ticketRepository;
  final VisitApiService _visitApiService = VisitApiService();

  VisitDetailsViewModel([TicketRepository? repository]) {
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

  final isLoading = false.obs;
  final visitDetailsData = Rxn<VisitDetailsData>();
  final errorMessage = RxnString();

  final visitId = ''.obs;

  // Check-Out reactive state
  final isCheckingOut = false.obs;
  final isVisitCompleted = false.obs;
  final checkOutResponse = Rxn<VisitCheckOutData>();
  final checkOutError = RxnString();

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args != null) {
      if (args is String) {
        visitId.value = args;
      } else if (args is Map) {
        if (args.containsKey('visitId') && args['visitId'] != null) {
          visitId.value = args['visitId'].toString();
        } else if (args['outlet'] is Outlet) {
          final out = args['outlet'] as Outlet;
          if (out.id != null && out.id!.isNotEmpty) {
            visitId.value = out.id!;
          }
        }
      } else if (args is Outlet) {
        if (args.id != null && args.id!.isNotEmpty) {
          visitId.value = args.id!;
        }
      }
    }

    if (visitId.value.isNotEmpty) {
      fetchVisitDetails(visitId.value);
    }
  }

  Future<void> fetchVisitDetails(String id) async {
    if (id.isEmpty) return;
    visitId.value = id;
    isLoading.value = true;
    errorMessage.value = null;

    try {
      final response = await _visitApiService.getVisitDetails(id);
      if (response.success && response.data != null) {
        visitDetailsData.value = response.data;
        if (response.data?.visitDetails?.status?.toUpperCase() == 'COMPLETED') {
          isVisitCompleted.value = true;
        }
      } else {
        errorMessage.value = response.message ?? 'Failed to load visit details';
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error fetching visit details: $e");
      }
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  /// Perform API Check-Out call
  Future<bool> performCheckOut({
    required List<String> photoPaths,
    String? notes,
  }) async {
    if (visitId.value.isEmpty) {
      checkOutError.value = 'Visit ID is missing. Cannot check out.';
      return false;
    }

    if (photoPaths.isEmpty) {
      checkOutError.value = 'Please select at least 1 visit photo.';
      return false;
    }

    if (photoPaths.length > 3) {
      checkOutError.value = 'Maximum 3 photos are allowed.';
      return false;
    }

    // Validate photo existence and size limit (<= 5 MB per photo)
    for (int i = 0; i < photoPaths.length; i++) {
      final file = File(photoPaths[i]);
      if (!file.existsSync()) {
        checkOutError.value = 'Selected photo #${i + 1} does not exist.';
        return false;
      }
      final sizeInBytes = file.lengthSync();
      if (sizeInBytes > 5 * 1024 * 1024) {
        checkOutError.value =
            'Photo #${i + 1} size (${(sizeInBytes / (1024 * 1024)).toStringAsFixed(1)} MB) exceeds 5 MB limit.';
        return false;
      }
    }

    isCheckingOut.value = true;
    checkOutError.value = null;

    try {
      // 1. Check Location Permission and Services
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        checkOutError.value = 'Location services are disabled. Please enable GPS.';
        isCheckingOut.value = false;
        return false;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          checkOutError.value = 'Location permissions are denied.';
          isCheckingOut.value = false;
          return false;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        checkOutError.value =
            'Location permissions are permanently denied. Please enable them in app settings.';
        isCheckingOut.value = false;
        return false;
      }

      // 2. Capture fresh GPS Location & Timestamp
      Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );

      DateTime gpsTimestamp = position.timestamp;
      final DateTime now = DateTime.now();
      final int ageInSeconds = now.difference(gpsTimestamp).inSeconds;

      // Re-capture if location timestamp is older than 60 seconds
      if (ageInSeconds.abs() > 60) {
        position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 15),
          ),
        );
        gpsTimestamp = position.timestamp;

        final int secondAgeInSeconds = DateTime.now().difference(gpsTimestamp).inSeconds;
        if (secondAgeInSeconds.abs() > 60) {
          checkOutError.value =
              'GPS location is stale (older than 60s). Please ensure GPS is enabled and try again.';
          isCheckingOut.value = false;
          return false;
        }
      }

      // Validate GPS accuracy constraint (must be 50 metres or better)
      if (position.accuracy > 50.0) {
        checkOutError.value =
            'GPS accuracy is low (${position.accuracy.toStringAsFixed(1)}m). Accuracy must be 50 meters or better. Please move to an open area and try again.';
        isCheckingOut.value = false;
        return false;
      }

      final lat = position.latitude;
      final lng = position.longitude;
      final acc = position.accuracy;
      final isMock = position.isMocked;

      // ISO-8601 UTC string with Z suffix representing the GPS fix capture time
      final capturedAtIso = gpsTimestamp.toUtc().toIso8601String();

      final response = await _ticketRepository.checkOutVisit(
        visitId: visitId.value,
        latitude: lat,
        longitude: lng,
        accuracy: acc,
        capturedAt: capturedAtIso,
        photoPaths: photoPaths,
        isMockLocation: isMock,
        notes: notes,
      );

      if (response.success && response.data != null) {
        checkOutResponse.value = response.data;
        isVisitCompleted.value = true;

        // 1. Refresh active visit status in TicketsViewModel
        if (Get.isRegistered<TicketsViewModel>()) {
          Get.find<TicketsViewModel>().fetchTickets();
        }

        // 2. Refresh HomeViewModel active visit & KPIs
        if (Get.isRegistered<HomeViewModel>()) {
          Get.find<HomeViewModel>().refreshHome();
        }

        // 3. Refresh AttendanceViewModel / Account history
        if (Get.isRegistered<AttendanceViewModel>()) {
          Get.find<AttendanceViewModel>().fetchHistory(isRefresh: true);
        }

        return true;
      } else {
        checkOutError.value = response.message.isNotEmpty ? response.message : 'Failed to check out visit.';
        return false;
      }
    } on VisitApiException catch (e) {
      checkOutError.value = e.message;
      return false;
    } catch (e) {
      checkOutError.value = e.toString();
      return false;
    } finally {
      isCheckingOut.value = false;
    }
  }

  void retry() {
    if (visitId.value.isNotEmpty) {
      fetchVisitDetails(visitId.value);
    }
  }
}
