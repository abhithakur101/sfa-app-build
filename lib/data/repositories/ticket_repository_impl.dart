import 'package:flutter_practice_sr_level/data/datasource/remote/visit_api_service.dart';
import 'package:flutter_practice_sr_level/data/datasource/remote/visit_plans_api_service.dart';
import 'package:flutter_practice_sr_level/data/models/visit_check_in_models.dart';
import 'package:flutter_practice_sr_level/data/models/active_visit_response.dart';
import 'package:flutter_practice_sr_level/domain/entities/outlet.dart';
import 'package:flutter_practice_sr_level/domain/entities/paginated_outlets.dart';
import 'package:flutter_practice_sr_level/domain/repositories/ticket_repository.dart';
import 'package:intl/intl.dart';

class TicketRepositoryImpl implements TicketRepository {
  final VisitPlansApiService apiService;
  final VisitApiService visitApiService;

  TicketRepositoryImpl(this.apiService, [VisitApiService? visitApiService])
      : visitApiService = visitApiService ?? VisitApiService();

  @override
  Future<ActiveVisitResponse> getActiveVisit() {
    return visitApiService.getActiveVisit();
  }

  @override
  Future<List<Outlet>> getPlannedTickets({
    String? customerType,
    String? searchQuery,
  }) async {
    final dateStr = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final typeParam = (customerType != null &&
            customerType.trim().isNotEmpty &&
            customerType.trim().toUpperCase() != 'ALL')
        ? customerType.trim().toUpperCase()
        : 'ALL';

    final response = await apiService.getCustomers(
      planType: 'LOCAL',
      planned: true,
      type: typeParam,
      date: dateStr,
      search: searchQuery,
      page: 0,
      size: 50,
    );

    if (!response.success && response.message.isNotEmpty) {
      throw Exception(response.message);
    }

    if (response.data == null) return [];

    return response.data!.content.map((c) {
      final name = c.shopName?.isNotEmpty == true ? c.shopName! : 'Not Available';
      return Outlet(
        id: c.uuid,
        customerType: c.customerTypeCode,
        firstName: name,
        lastName: '',
        firmName: name,
        mobileNumber: c.customerCode ?? '',
        email: '',
        address: '',
        state: '',
        district: '',
        city: c.city ?? '',
        pinCode: '',
        photos: [],
        area: c.area,
        latitude: c.latitude,
        longitude: c.longitude,
        alreadyVisited: c.isAlreadyVisited,
        planned: c.planned ?? true,
        planId: c.planUuid,
        photoRequired: c.isPhotoRequired,
      );
    }).toList();
  }

  @override
  Future<PaginatedOutlets> getUnplannedTickets({
    String? customerType,
    required String date,
    int page = 0,
    String planType = 'LOCAL',
    String? searchQuery,
    int size = 20,
  }) async {
    final typeParam = (customerType != null &&
            customerType.trim().isNotEmpty &&
            customerType.trim().toUpperCase() != 'ALL')
        ? customerType.trim().toUpperCase()
        : 'ALL';

    final response = await apiService.getCustomers(
      planType: planType,
      planned: false,
      type: typeParam,
      date: date,
      page: page,
      size: size,
      search: searchQuery,
    );

    if (!response.success && response.message.isNotEmpty) {
      throw Exception(response.message);
    }

    if (response.data == null) {
      return PaginatedOutlets(
        outlets: [],
        page: 0,
        size: size,
        totalElements: 0,
        totalPages: 0,
      );
    }

    final customers = response.data!.content;

    final outlets = customers.map((c) {
      final name = c.shopName?.isNotEmpty == true ? c.shopName! : 'Not Available';
      return Outlet(
        id: c.uuid,
        customerType: c.customerTypeCode,
        firstName: name,
        lastName: '',
        firmName: name,
        mobileNumber: c.customerCode ?? '',
        email: '',
        address: '',
        state: '',
        district: '',
        city: c.city ?? '',
        pinCode: '',
        photos: [],
        area: c.area,
        latitude: c.latitude,
        longitude: c.longitude,
        alreadyVisited: c.isAlreadyVisited,
        planned: c.planned ?? false,
        planId: c.planUuid,
        photoRequired: c.isPhotoRequired,
      );
    }).toList();

    return PaginatedOutlets(
      outlets: outlets,
      page: response.data!.page,
      size: response.data!.size,
      totalElements: response.data!.totalElements,
      totalPages: response.data!.totalPages,
    );
  }

  @override
  Future<ValidateLocationResponse> validateCustomerLocation(
      ValidateLocationRequest request) {
    return visitApiService.validateLocation(request);
  }

  @override
  Future<VisitCheckInResponse> firstTimeCustomerCheckIn({
    required String customerId,
    required String visitType,
    String? visitPlanId,
    required double latitude,
    required double longitude,
    required double accuracy,
    String? photoPath,
    required String photoCapturedAt,
    bool isMockLocation = false,
    String? deviceId,
  }) {
    return visitApiService.firstTimeCheckIn(
      customerId: customerId,
      visitType: visitType,
      visitPlanId: visitPlanId,
      latitude: latitude,
      longitude: longitude,
      accuracy: accuracy,
      photoPath: photoPath,
      photoCapturedAt: photoCapturedAt,
      isMockLocation: isMockLocation,
      deviceId: deviceId,
    );
  }

  @override
  Future<VisitCheckInResponse> normalCustomerCheckIn({
    required String customerId,
    required String visitType,
    String? visitPlanId,
    required double latitude,
    required double longitude,
    required double accuracy,
    String? photoPath,
    required String photoCapturedAt,
    bool isMockLocation = false,
    String? deviceId,
  }) {
    return visitApiService.normalCheckIn(
      customerId: customerId,
      visitType: visitType,
      visitPlanId: visitPlanId,
      latitude: latitude,
      longitude: longitude,
      accuracy: accuracy,
      photoPath: photoPath,
      photoCapturedAt: photoCapturedAt,
      isMockLocation: isMockLocation,
      deviceId: deviceId,
    );
  }

  @override
  Future<VisitCheckOutResponse> checkOutVisit({
    required String visitId,
    required double latitude,
    required double longitude,
    required double accuracy,
    required String capturedAt,
    required List<String> photoPaths,
    bool isMockLocation = false,
    String? notes,
  }) {
    return visitApiService.checkOutVisit(
      visitId: visitId,
      latitude: latitude,
      longitude: longitude,
      accuracy: accuracy,
      capturedAt: capturedAt,
      photoPaths: photoPaths,
      isMockLocation: isMockLocation,
      notes: notes,
    );
  }
}
