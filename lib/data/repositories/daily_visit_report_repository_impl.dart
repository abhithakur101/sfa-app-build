import '../../domain/repositories/daily_visit_report_repository.dart';
import '../datasource/remote/daily_visit_report_api_service.dart';
import '../models/daily_visit_report_models.dart';

class DailyVisitReportRepositoryImpl implements DailyVisitReportRepository {
  final DailyVisitReportApiService _apiService;

  DailyVisitReportRepositoryImpl({DailyVisitReportApiService? apiService})
      : _apiService = apiService ?? DailyVisitReportApiService();

  @override
  Future<DailyVisitSummaryResponse> getSummary({
    required String from,
    required String to,
  }) {
    return _apiService.getSummary(from: from, to: to);
  }

  @override
  Future<DailyVisitCustomersResponse> getCustomers({
    required String from,
    required String to,
    String? classification,
    String? status,
    String? customerType,
    int page = 0,
    int size = 20,
  }) {
    return _apiService.getCustomers(
      from: from,
      to: to,
      classification: classification,
      status: status,
      customerType: customerType,
      page: page,
      size: size,
    );
  }

  @override
  Future<DailyVisitComparisonResponse> getComparison({
    required String compare,
    required String date,
  }) {
    return _apiService.getComparison(compare: compare, date: date);
  }
}
