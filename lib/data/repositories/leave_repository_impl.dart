import '../../domain/repositories/leave_repository.dart';
import '../datasource/remote/leave_api_service.dart';
import '../models/leave_models.dart';

class LeaveRepositoryImpl implements LeaveRepository {
  final LeaveApiService _apiService;

  LeaveRepositoryImpl(this._apiService);

  @override
  Future<List<LeaveType>> getLeaveTypes() {
    return _apiService.getLeaveTypes();
  }

  @override
  Future<LeaveBalance> getLeaveBalance() {
    return _apiService.getLeaveBalance();
  }

  @override
  Future<LeaveRequestData> submitLeaveRequest(LeaveRequestPayload request) {
    return _apiService.submitLeaveRequest(request);
  }

  @override
  Future<LeaveHistoryPaginatedResponse> getLeaveHistory({int page = 0, int size = 20}) {
    return _apiService.getLeaveHistory(page: page, size: size);
  }

  @override
  Future<LeaveRequestData> getLeaveRequestDetails(String requestUuid) {
    return _apiService.getLeaveRequestDetails(requestUuid);
  }

  @override
  Future<LeaveRequestData> cancelLeaveRequest(String requestUuid, {String? reason}) {
    return _apiService.cancelLeaveRequest(requestUuid, reason: reason);
  }
}
