import '../../data/models/daily_visit_report_models.dart';

abstract class DailyVisitReportRepository {
  Future<DailyVisitSummaryResponse> getSummary({
    required String from,
    required String to,
  });

  Future<DailyVisitCustomersResponse> getCustomers({
    required String from,
    required String to,
    String? classification,
    String? status,
    String? customerType,
    int page = 0,
    int size = 20,
  });

  Future<DailyVisitComparisonResponse> getComparison({
    required String compare,
    required String date,
  });
}
