import '../../data/models/leave_models.dart';

abstract class LeaveRepository {
  Future<List<LeaveType>> getLeaveTypes();
  Future<LeaveBalance> getLeaveBalance();
  Future<LeaveRequestData> submitLeaveRequest(LeaveRequestPayload request);
  Future<LeaveHistoryPaginatedResponse> getLeaveHistory({int page = 0, int size = 20});
  Future<LeaveRequestData> getLeaveRequestDetails(String requestUuid);
  Future<LeaveRequestData> cancelLeaveRequest(String requestUuid, {String? reason});
}
