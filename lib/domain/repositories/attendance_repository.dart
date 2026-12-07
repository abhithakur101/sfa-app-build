import '../../data/models/attendance_request.dart';
import '../../data/models/attendance_response.dart';
import '../../data/models/attendance_history_response.dart';
import '../../data/models/attendance_calendar_response.dart';
import '../../data/models/day_status_response.dart';
import '../../data/models/attendance_correction_models.dart';
import '../../data/models/today_attendance_response.dart';
import '../../data/models/regularization_request.dart';
import '../../data/models/regularization_status_response.dart';

abstract class AttendanceRepository {
  Future<AttendanceResponse> checkIn(AttendanceRequest request);
  Future<AttendanceResponse> checkOut(AttendanceRequest request);
  Future<AttendanceHistoryResponse> getHistory(int page, int size);
  Future<AttendanceCalendarResponse> getAttendanceCalendar(String month);
  Future<DayStatusResponse> getDayStatus(String date);
  Future<TodayAttendanceResponse> getTodayAttendance();
  Future<RegularizationStatusResponse> applyRegularization(RegularizationRequest request);
  Future<AttendanceCorrectionResponse> submitAttendanceCorrection(AttendanceCorrectionRequest request);
  Future<RegularizationStatusResponse> getRegularizationStatus(String requestId);
}
