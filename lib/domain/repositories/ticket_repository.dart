import 'package:flutter_practice_sr_level/data/models/visit_check_in_models.dart';
import 'package:flutter_practice_sr_level/data/models/active_visit_response.dart';
import '../entities/outlet.dart';
import '../entities/paginated_outlets.dart';

abstract class TicketRepository {
  ///developer by sagaar panse
  Future<ActiveVisitResponse> getActiveVisit();

  Future<List<Outlet>> getPlannedTickets();

  Future<PaginatedOutlets> getUnplannedTickets({
    required String date,
    int page = 0,
    int size = 20,
    String planType = 'LOCAL',
    String? searchQuery,
  });

  Future<ValidateLocationResponse> validateCustomerLocation(
      ValidateLocationRequest request);

  Future<VisitCheckInResponse> firstTimeCustomerCheckIn({
    required String customerId,
    required String visitType,
    String? visitPlanId,
    required double latitude,
    required double longitude,
    required double accuracy,
    required String photoPath,
    required String photoCapturedAt,
    bool isMockLocation = false,
    String? deviceId,
  });

  Future<VisitCheckInResponse> normalCustomerCheckIn({
    required String customerId,
    required String visitType,
    String? visitPlanId,
    required double latitude,
    required double longitude,
    required double accuracy,
    required String photoPath,
    required String photoCapturedAt,
    bool isMockLocation = false,
    String? deviceId,
  });

  Future<VisitCheckOutResponse> checkOutVisit({
    required String visitId,
    required double latitude,
    required double longitude,
    required double accuracy,
    required String capturedAt,
    required List<String> photoPaths,
    bool isMockLocation = false,
    String? notes,
  });
}
