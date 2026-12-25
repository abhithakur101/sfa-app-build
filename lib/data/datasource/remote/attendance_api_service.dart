import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../config/api_config.dart';
import '../../../core/utils/shared_prefs_manager.dart';
import '../../models/attendance_request.dart';
import '../../models/attendance_response.dart';
import '../../models/attendance_history_response.dart';
import '../../models/attendance_calendar_response.dart';
import '../../models/day_status_response.dart';
import '../../models/attendance_correction_models.dart';
import '../../models/today_attendance_response.dart';
import '../../models/regularization_request.dart';
import '../../models/regularization_status_response.dart';

class AttendanceApiService {
  String get baseUrl => ApiConfig.baseUrl;

  late final Dio _dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 20),
      sendTimeout: const Duration(seconds: 20),
      headers: {"Accept": "application/json"},
      validateStatus: (status) => status != null,
    ),
  );

  Future<RegularizationStatusResponse> applyRegularization(RegularizationRequest request) async {
    // Simulated API Call
    await Future.delayed(const Duration(seconds: 1));
    return RegularizationStatusResponse(
      success: true,
      message: 'Request submitted successfully',
      data: RegularizationStatusData(
        requestId: 'REG-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}',
        attendanceDate: request.date,
        correctedTime: '${request.correctLogin} - ${request.correctLogout}',
        reason: request.reason,
        approverName: 'Manager',
        status: 'Pending',
      ),
    );
  }

  Future<RegularizationStatusResponse> getRegularizationStatus(String requestId) async {
    // Simulated API Call
    await Future.delayed(const Duration(seconds: 1));
    return RegularizationStatusResponse(
      success: true,
      message: 'Status fetched',
      data: RegularizationStatusData(
        requestId: requestId,
        attendanceDate: '2026-09-22',
        correctedTime: '09:00 AM - 06:00 PM',
        reason: 'Missed checkout',
        approverName: 'Neha Sharma',
        status: 'Pending',
      ),
    );
  }

  Future<AttendanceResponse> checkIn(AttendanceRequest request) async {
    return _sendRequest("/api/v1/sfa/attendance/check-in", request);
  }

  Future<AttendanceResponse> checkOut(AttendanceRequest request) async {
    return _sendRequest("/api/v1/sfa/attendance/check-out", request);
  }

  Future<AttendanceHistoryResponse> getHistory(int page, int size) async {
    final endpoint = "/api/v1/sfa/attendance/history";
    final token = SharedPrefsManager.getToken();
    if (token == null || token.isEmpty) {
      throw Exception("Authentication token not found. Please login again.");
    }

    try {
      final response = await _dio.get(
        endpoint,
        queryParameters: {'page': page, 'size': size},
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      debugPrint("=== RECENT HISTORY API RESPONSE ===");
      debugPrint(response.data.toString());

      try {
        final data = response.data;
        if (data == null) {
          throw Exception(
            "Server returned empty body (Status: ${response.statusCode})",
          );
        }

        final Map<String, dynamic> json = data is String
            ? Map<String, dynamic>.from(jsonDecode(data))
            : Map<String, dynamic>.from(data);

        final attendanceHistoryResponse = AttendanceHistoryResponse.fromJson(
          json,
        );

        if (response.statusCode != null &&
            response.statusCode! >= 200 &&
            response.statusCode! < 300) {
          if (attendanceHistoryResponse.success &&
              (attendanceHistoryResponse.code == "SUCCESS" ||
                  attendanceHistoryResponse.code == "200")) {
            return attendanceHistoryResponse;
          } else {
            String msg = attendanceHistoryResponse.message.isNotEmpty
                ? attendanceHistoryResponse.message
                : "Failed to fetch attendance history (Code: ${attendanceHistoryResponse.code})";
            throw Exception(msg);
          }
        } else {
          String errorMessage = attendanceHistoryResponse.message.isNotEmpty
              ? attendanceHistoryResponse.message
              : "Server Error: ${response.statusCode}";
          throw Exception(errorMessage);
        }
      } catch (e) {
        if (e is Exception) rethrow;
        throw Exception(
          "Failed to process server response: ${response.statusCode}",
        );
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception("Failed to connect to server: $e");
    }
  }

  Future<TodayAttendanceResponse> getTodayAttendance() async {
    final endpoint = "/api/v1/sfa/attendance/today";
    final token = SharedPrefsManager.getToken();
    if (token == null || token.isEmpty) {
      throw Exception("Authentication token not found. Please login again.");
    }

    try {
      final response = await _dio.get(
        endpoint,
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      final statusCode = response.statusCode ?? 500;
      if (statusCode == 401 || statusCode == 403) {
        throw Exception("Session expired or unauthorized (HTTP $statusCode). Please log in again.");
      }

      try {
        final data = response.data;
        if (data == null) {
          throw Exception(
            "Server returned empty body (Status: $statusCode)",
          );
        }

        Map<String, dynamic> json;
        if (data is String) {
          if (!data.trim().startsWith('{')) {
            throw Exception("Server Error: HTTP $statusCode");
          }
          json = Map<String, dynamic>.from(jsonDecode(data));
        } else if (data is Map) {
          json = Map<String, dynamic>.from(data);
        } else {
          throw Exception("Server Error: HTTP $statusCode");
        }

        final todayAttendanceResponse = TodayAttendanceResponse.fromJson(json);

        if (statusCode >= 200 && statusCode < 300) {
          if (todayAttendanceResponse.success &&
              (todayAttendanceResponse.code == "SUCCESS" ||
                  todayAttendanceResponse.code == "200")) {
            return todayAttendanceResponse;
          } else {
            String msg = todayAttendanceResponse.message.isNotEmpty
                ? todayAttendanceResponse.message
                : "Failed to fetch today attendance (Code: ${todayAttendanceResponse.code})";
            throw Exception(msg);
          }
        } else {
          String errorMessage = todayAttendanceResponse.message.isNotEmpty
              ? todayAttendanceResponse.message
              : "Server Error: $statusCode";
          throw Exception(errorMessage);
        }
      } catch (e) {
        if (e is Exception) rethrow;
        throw Exception(
          "Failed to process server response: $statusCode",
        );
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        throw Exception("Network request timed out. Please check your connection.");
      } else if (e.type == DioExceptionType.connectionError) {
        throw Exception("Network connection error. Please verify your internet connectivity.");
      }
      rethrow;
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception("Failed to connect to server: $e");
    }
  }

  Future<AttendanceCalendarResponse> getAttendanceCalendar(String month) async {
    final endpoint = "/api/v1/sfa/attendance/calendar";
    final token = SharedPrefsManager.getToken();
    if (token == null || token.isEmpty) {
      throw Exception("Authentication token not found. Please login again.");
    }

    try {
      final response = await _dio.get(
        endpoint,
        queryParameters: {'month': month},
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      try {
        final data = response.data;
        if (data == null) {
          throw Exception(
            "Server returned empty body (Status: ${response.statusCode})",
          );
        }

        final Map<String, dynamic> json = data is String
            ? Map<String, dynamic>.from(jsonDecode(data))
            : Map<String, dynamic>.from(data);

        final calendarResponse = AttendanceCalendarResponse.fromJson(json);

        if (response.statusCode != null &&
            response.statusCode! >= 200 &&
            response.statusCode! < 300) {
          if (calendarResponse.success &&
              (calendarResponse.code == "SUCCESS" ||
                  calendarResponse.code == "200")) {
            return calendarResponse;
          } else {
            String msg = calendarResponse.message.isNotEmpty
                ? calendarResponse.message
                : "Failed to fetch attendance calendar (Code: ${calendarResponse.code})";
            throw Exception(msg);
          }
        } else {
          String errorMessage = calendarResponse.message.isNotEmpty
              ? calendarResponse.message
              : "Server Error: ${response.statusCode}";
          throw Exception(errorMessage);
        }
      } catch (e) {
        if (e is Exception) rethrow;
        throw Exception(
          "Failed to process server response: ${response.statusCode}",
        );
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception("Failed to connect to server: $e");
    }
  }

  Future<DayStatusResponse> getDayStatus(String date) async {
    final endpoint = "/api/v1/sfa/attendance/day-status";
    final token = SharedPrefsManager.getToken();
    if (token == null || token.isEmpty) {
      throw Exception("Authentication token not found. Please login again.");
    }

    if (kDebugMode) {
      debugPrint("GET /api/v1/sfa/attendance/day-status?date=$date");
    }

    try {
      final response = await _dio.get(
        endpoint,
        queryParameters: {'date': date},
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      debugPrint("[8] API Response Status    : ${response.statusCode}");
      debugPrint("[9] Raw API Response Body  : ${response.data}");

      try {
        final data = response.data;
        if (data == null) {
          throw Exception(
            "Server returned empty body (Status: ${response.statusCode})",
          );
        }

        final Map<String, dynamic> json = data is String
            ? Map<String, dynamic>.from(jsonDecode(data))
            : Map<String, dynamic>.from(data);

        final dayStatusResponse = DayStatusResponse.fromJson(json);

        if (response.statusCode != null &&
            response.statusCode! >= 200 &&
            response.statusCode! < 300) {
          if (dayStatusResponse.success &&
              (dayStatusResponse.code == "SUCCESS" ||
                  dayStatusResponse.code == "200")) {
            return dayStatusResponse;
          } else {
            String msg = dayStatusResponse.message.isNotEmpty
                ? dayStatusResponse.message
                : "Failed to fetch day status (Code: ${dayStatusResponse.code})";
            throw Exception(msg);
          }
        } else {
          String errorMessage = dayStatusResponse.message.isNotEmpty
              ? dayStatusResponse.message
              : "Server Error: ${response.statusCode}";
          throw Exception(errorMessage);
        }
      } catch (e) {
        if (e is Exception) rethrow;
        throw Exception(
          "Failed to process server response: ${response.statusCode}",
        );
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception("Failed to connect to server: $e");
    }
  }

  Future<AttendanceCorrectionResponse> submitAttendanceCorrection(
    AttendanceCorrectionRequest request,
  ) async {
    final endpoint = "/api/v1/sfa/attendance/corrections";
    final token = SharedPrefsManager.getToken();
    if (token == null || token.isEmpty) {
      throw Exception("Authentication token not found. Please login again.");
    }

    try {
      final response = await _dio.post(
        endpoint,
        data: request.toJson(),
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      debugPrint("=== SUBMIT ATTENDANCE CORRECTION API RESPONSE ===");
      debugPrint("Status Code: ${response.statusCode}");
      debugPrint("Response Body: ${response.data}");

      final data = response.data;
      if (data == null) {
        throw Exception(
          "Server returned empty body (Status: ${response.statusCode})",
        );
      }

      final Map<String, dynamic> json = data is String
          ? Map<String, dynamic>.from(jsonDecode(data))
          : Map<String, dynamic>.from(data);

      final correctionResponse = AttendanceCorrectionResponse.fromJson(json);

      if (response.statusCode == 409 ||
          correctionResponse.code == "ATTENDANCE_CORRECTION_ALREADY_PENDING" ||
          correctionResponse.message.contains("ATTENDANCE_CORRECTION_ALREADY_PENDING")) {
        throw Exception("A correction request is already pending for the selected date.");
      }

      if (response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300) {
        if (correctionResponse.success &&
            (correctionResponse.code == "SUCCESS" ||
                correctionResponse.code == "200" ||
                correctionResponse.code == "CREATED")) {
          return correctionResponse;
        } else {
          String msg = correctionResponse.message.isNotEmpty
              ? correctionResponse.message
              : "Correction request failed (Code: ${correctionResponse.code})";
          throw Exception(msg);
        }
      } else {
        String errorMessage = correctionResponse.message.isNotEmpty
            ? correctionResponse.message
            : "Server Error: ${response.statusCode}";
        throw Exception(errorMessage);
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception("Failed to connect to server: $e");
    }
  }

  Future<AttendanceResponse> _sendRequest(
    String endpoint,
    AttendanceRequest request,
  ) async {
    final startTime = DateTime.now();
    final apiName = endpoint.contains("check-in")
        ? "Mark Attendance"
        : endpoint.contains("check-out")
            ? "End Day"
            : "Attendance Action";

    final token = SharedPrefsManager.getToken();
    if (token == null || token.isEmpty) {
      throw Exception("Authentication token not found. Please login again.");
    }

    final fullUrl = "$baseUrl$endpoint";
    final maskedToken = token.length > 12
        ? "Bearer ${token.substring(0, 6)}...***[MASKED]"
        : "Bearer ***[MASKED]";

    final requestHeaders = {
      "Accept": "application/json",
      "Authorization": maskedToken,
    };

    final payloadMap = {
      "selfie": request.selfie.split(Platform.pathSeparator).last,
      "latitude": request.latitude,
      "longitude": request.longitude,
      "accuracyMeters": request.accuracyMeters.round(),
      "capturedAt": request.capturedAt,
    };

    if (kDebugMode) {
      final buffer = StringBuffer();
      buffer.writeln("\n========== ATTENDANCE API REQUEST ==========");
      buffer.writeln("API: $apiName");
      buffer.writeln("Method: POST");
      buffer.writeln("URL: $fullUrl");
      buffer.writeln("Headers: ${jsonEncode(requestHeaders)}");
      buffer.writeln("Request Body: ${jsonEncode(payloadMap)}");
      buffer.writeln("Request Time: ${startTime.toIso8601String()}");
      buffer.writeln("=============================================\n");
      debugPrint(buffer.toString());
    }

    FormData formData;
    try {
      formData = FormData.fromMap({
        "selfie": await MultipartFile.fromFile(
          request.selfie,
          filename: "selfie.jpg",
          contentType: DioMediaType('image', 'jpeg'),
        ),
        "latitude": request.latitude,
        "longitude": request.longitude,
        "accuracyMeters": request.accuracyMeters.round(),
        "capturedAt": request.capturedAt,
      });
    } catch (e) {
      if (kDebugMode) {
        debugPrint("!!! ATTENDANCE REQUEST ERROR PREPARING FORM DATA: $e");
      }
      throw Exception("Failed to prepare selfie upload payload: $e");
    }

    Response? response;
    try {
      response = await _dio.post(
        endpoint,
        data: formData,
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      final endTime = DateTime.now();
      final executionTimeMs = endTime.difference(startTime).inMilliseconds;

      if (kDebugMode) {
        final buffer = StringBuffer();
        buffer.writeln("\n========== ATTENDANCE API RESPONSE ==========");
        buffer.writeln("Status Code: ${response.statusCode}");
        buffer.writeln("Response Body: ${response.data}");
        buffer.writeln("Response Time: $executionTimeMs ms");
        buffer.writeln("=============================================\n");
        debugPrint(buffer.toString());
      }

      if (response.statusCode == 401 || response.statusCode == 403) {
        throw Exception(
          "Session expired or unauthorized (HTTP ${response.statusCode}). Please log out and log in again to renew your session.",
        );
      }

      return _handleResponse(response);
    } on DioException catch (e) {
      final endTime = DateTime.now();
      final executionTimeMs = endTime.difference(startTime).inMilliseconds;

      if (kDebugMode) {
        final buffer = StringBuffer();
        buffer.writeln("\n========== ATTENDANCE API ERROR ==========");
        buffer.writeln("API: $apiName");
        buffer.writeln("DioException Type: ${e.type}");
        buffer.writeln("Execution Time: $executionTimeMs ms");
        buffer.writeln("Error Message: ${e.message}");
        buffer.writeln("Status Code: ${e.response?.statusCode}");
        buffer.writeln("Server Response Body: ${e.response?.data}");
        buffer.writeln("Stack Trace:\n${e.stackTrace}");
        buffer.writeln("===========================================\n");
        debugPrint(buffer.toString());
      }

      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        throw Exception("Network request timed out. Please check your connection and try again.");
      } else if (e.type == DioExceptionType.connectionError) {
        throw Exception("Network connection error. Please verify your internet connectivity.");
      }
      rethrow;
    } catch (e, stack) {
      final endTime = DateTime.now();
      final executionTimeMs = endTime.difference(startTime).inMilliseconds;

      if (kDebugMode && response == null) {
        final buffer = StringBuffer();
        buffer.writeln("\n========== ATTENDANCE API ERROR ==========");
        buffer.writeln("API: $apiName");
        buffer.writeln("Execution Time: $executionTimeMs ms");
        buffer.writeln("Exception Details: $e");
        buffer.writeln("Stack Trace:\n$stack");
        buffer.writeln("===========================================\n");
        debugPrint(buffer.toString());
      }
      if (e is Exception) rethrow;
      throw Exception("Failed to complete attendance request: $e");
    }
  }

  Future<AttendanceResponse> _handleResponse(Response response) async {
    final statusCode = response.statusCode ?? 500;
    if (statusCode == 401 || statusCode == 403) {
      throw Exception(
        "Session expired or unauthorized (HTTP $statusCode). Please log out and log in again to renew your session.",
      );
    }

    try {
      final data = response.data;
      if (data == null) {
        throw Exception(
          "Server returned empty body (Status: $statusCode)",
        );
      }

      Map<String, dynamic> json;
      if (data is String) {
        if (!data.trim().startsWith('{')) {
          throw Exception("Server Error (HTTP $statusCode). Please try again.");
        }
        json = Map<String, dynamic>.from(jsonDecode(data));
      } else if (data is Map) {
        json = Map<String, dynamic>.from(data);
      } else {
        throw Exception("Server Error (HTTP $statusCode). Please try again.");
      }

      final attendanceResponse = AttendanceResponse.fromJson(json);

      if (statusCode >= 200 && statusCode < 300) {
        if (attendanceResponse.success &&
            (attendanceResponse.code == "SUCCESS" ||
                attendanceResponse.code == "200")) {
          return attendanceResponse;
        } else {
          String msg = attendanceResponse.message.isNotEmpty
              ? attendanceResponse.message
              : "Attendance action failed (Code: ${attendanceResponse.code})";
          throw Exception(msg);
        }
      } else {
        String errorMessage = attendanceResponse.message.isNotEmpty
            ? attendanceResponse.message
            : "Server Error: $statusCode";

        if (attendanceResponse.correlationId != null) {
          errorMessage += " (Ref: ${attendanceResponse.correlationId})";
        }

        throw Exception(errorMessage);
      }
    } catch (e) {
      if (e is Exception) rethrow;
      debugPrint("Parsing Error: $e");
      throw Exception(
        "Failed to process server response: $statusCode",
      );
    }
  }
}
