import 'package:flutter_practice_sr_level/data/models/visit_check_in_models.dart';
import 'package:flutter_practice_sr_level/data/models/active_visit_response.dart';
import 'package:flutter_practice_sr_level/domain/entities/outlet.dart';
import 'package:flutter_practice_sr_level/domain/entities/paginated_outlets.dart';

abstract class TicketRepository {
  Future<ActiveVisitResponse> getActiveVisit();

  Future<List<Outlet>> getPlannedTickets({
    String? customerType,
    String? searchQuery,
  });

  Future<PaginatedOutlets> getUnplannedTickets({
    String? customerType,
    required String date,
    int page = 0,
    String planType = 'LOCAL',
    String? searchQuery,
    int size = 20,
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
    String? photoPath,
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
    String? photoPath,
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
