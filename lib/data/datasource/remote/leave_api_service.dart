import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../../../config/api_config.dart';
import '../../../core/utils/shared_prefs_manager.dart';
import '../../models/leave_models.dart';

class LeaveApiService {
  String get baseUrl => ApiConfig.baseUrl;

  late final Dio _dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      headers: {"Accept": "application/json"},
      validateStatus: (status) => status != null,
    ),
  );

  String _getMaskedAuthHeader(String? token) {
    if (token == null || token.isEmpty) return "Bearer ***EMPTY***";
    if (token.length > 10) {
      return "Bearer ${token.substring(0, 6)}...***";
    }
    return "Bearer ***MASKED***";
  }

  String _extractCleanErrorMessage(Map<String, dynamic>? json, {int? statusCode, String? defaultMsg}) {
    if (json == null) {
      return defaultMsg ?? "An error occurred while processing your request.";
    }

    String? extractedMsg;

    // 1. Extract from errors list
    if (json['errors'] is List && (json['errors'] as List).isNotEmpty) {
      for (final item in json['errors']) {
        if (item is Map) {
          final m = item['message']?.toString() ?? item['msg']?.toString();
          if (m != null && m.trim().isNotEmpty) {
            extractedMsg = m.trim();
            break;
          }
        } else if (item is String && item.trim().isNotEmpty) {
          extractedMsg = item.trim();
          break;
        }
      }
    }

    // 2. Extract top-level message if not found in errors list
    if (extractedMsg == null || extractedMsg.isEmpty) {
      final topMsg = json['message']?.toString();
      if (topMsg != null && topMsg.trim().isNotEmpty && topMsg.trim() != 'Request validation failed') {
        extractedMsg = topMsg.trim();
      }
    }

    // 3. Fallback to default message
    if (extractedMsg == null || extractedMsg.isEmpty) {
      extractedMsg = defaultMsg ?? "Request validation failed. Please verify your selected dates and details.";
    }

    // Clean up raw JSON / technical syntax if present
    extractedMsg = extractedMsg
        .replaceAll(RegExp(r'^Request validation failed:?\s*'), '')
        .replaceAll(RegExp(r'\{field:\s*[^,]+,\s*message:\s*([^}]+)\}'), r'$1')
        .replaceAll(RegExp(r'\{[^}]*\}'), '')
        .trim();

    // Capitalize first letter and format cleanly
    if (extractedMsg.isNotEmpty) {
      extractedMsg = extractedMsg[0].toUpperCase() + extractedMsg.substring(1);
      if (!extractedMsg.endsWith('.')) {
        extractedMsg = '$extractedMsg.';
      }
    } else {
      extractedMsg = "Unable to process leave request. Please try again.";
    }

    return extractedMsg;
  }

  // ---------------------------------------------------------------------------
  // A. GET /api/v1/sfa/leave/types
  // ---------------------------------------------------------------------------
  Future<List<LeaveType>> getLeaveTypes() async {
    const endpoint = "/api/v1/sfa/leave/types";
    final token = SharedPrefsManager.getToken();
    if (token == null || token.isEmpty) {
      throw Exception("Authentication token not found. Please login again.");
    }

    final fullUrl = "$baseUrl$endpoint";
    final maskedHeader = _getMaskedAuthHeader(token);

    debugPrint("================================================================================");
    debugPrint("=== LEAVE API: GET ACTIVE LEAVE TYPES ===");
    debugPrint("================================================================================");
    debugPrint("API Name           : Get Active Leave Types");
    debugPrint("API Endpoint       : $endpoint");
    debugPrint("HTTP Method        : GET");
    debugPrint("Complete URL       : $fullUrl");
    debugPrint("Request Headers    : {Accept: application/json, Authorization: $maskedHeader}");
    debugPrint("Query Parameters   : N/A");
    debugPrint("Request Body       : N/A");

    try {
      final response = await _dio.get(
        endpoint,
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      debugPrint("Response Status Code: ${response.statusCode}");
      debugPrint("Raw Response Body  : ${response.data}");

      final data = response.data;
      if (data == null) {
        throw Exception("Server returned empty body (Status: ${response.statusCode})");
      }

      final Map<String, dynamic> json = data is String
          ? Map<String, dynamic>.from(jsonDecode(data))
          : Map<String, dynamic>.from(data);

      if (response.statusCode != null && response.statusCode! >= 200 && response.statusCode! < 300) {
        List listData = [];
        if (json['data'] is List) {
          listData = json['data'] as List;
        } else if (json['types'] is List) {
          listData = json['types'] as List;
        } else if (data is List) {
          listData = data;
        }

        final leaveTypes = listData
            .map((e) => LeaveType.fromJson(Map<String, dynamic>.from(e)))
            .toList();

        debugPrint("Parsed Leave Types Count: ${leaveTypes.length}");
        for (var t in leaveTypes) {
          debugPrint(" - Name: ${t.name}, Code: ${t.code}, UUID: ${t.uuid}, IsPaid: ${t.isPaid}");
        }
        debugPrint("========================================================================\n");
        return leaveTypes;
      } else {
        final errMsg = json['message']?.toString() ?? "Failed to fetch leave types (${response.statusCode})";
        debugPrint("Error Code/Message : ${json['code']} - $errMsg");
        debugPrint("========================================================================\n");
        throw Exception(errMsg);
      }
    } catch (e, stack) {
      debugPrint("=== LEAVE API EXCEPTION/ERROR (getLeaveTypes) ===");
      debugPrint("Error     : $e");
      debugPrint("StackTrace: $stack");
      if (e is Exception) rethrow;
      if (e is Error) throw Exception("Response parsing error: $e");
      throw Exception("Failed to connect to server: $e");
    }
  }

  // ---------------------------------------------------------------------------
  // B. GET /api/v1/sfa/leave/balance
  // ---------------------------------------------------------------------------
  Future<LeaveBalance> getLeaveBalance() async {
    const endpoint = "/api/v1/sfa/leave/balance";
    final token = SharedPrefsManager.getToken();
    if (token == null || token.isEmpty) {
      throw Exception("Authentication token not found. Please login again.");
    }

    final fullUrl = "$baseUrl$endpoint";
    final maskedHeader = _getMaskedAuthHeader(token);

    debugPrint("================================================================================");
    debugPrint("=== LEAVE API: GET LEAVE BALANCE ===");
    debugPrint("================================================================================");
    debugPrint("API Name           : Get Leave Balance");
    debugPrint("API Endpoint       : $endpoint");
    debugPrint("HTTP Method        : GET");
    debugPrint("Complete URL       : $fullUrl");
    debugPrint("Request Headers    : {Accept: application/json, Authorization: $maskedHeader}");
    debugPrint("Query Parameters   : N/A");
    debugPrint("Request Body       : N/A");

    try {
      final response = await _dio.get(
        endpoint,
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      debugPrint("Response Status Code: ${response.statusCode}");
      debugPrint("Raw Response Body  : ${response.data}");

      final data = response.data;
      if (data == null) {
        throw Exception("Server returned empty body (Status: ${response.statusCode})");
      }

      final Map<String, dynamic> json = data is String
          ? Map<String, dynamic>.from(jsonDecode(data))
          : Map<String, dynamic>.from(data);

      if (response.statusCode != null && response.statusCode! >= 200 && response.statusCode! < 300) {
        final rawBalanceData = json['data'] ?? json['balances'] ?? json;
        final leaveBalance = LeaveBalance.fromJson(rawBalanceData);

        debugPrint("Parsed Total Available Days: ${leaveBalance.totalAvailable}");
        for (var item in leaveBalance.items) {
          debugPrint(" - ${item.leaveTypeName}: Quota=${item.quota}, Used=${item.used}, Pending=${item.pending}, Balance=${item.balance}, Available=${item.available ?? 'N/A (Unpaid)'}");
        }
        debugPrint("========================================================================\n");
        return leaveBalance;
      } else {
        final errMsg = json['message']?.toString() ?? "Failed to fetch leave balance (${response.statusCode})";
        debugPrint("Error Code/Message : ${json['code']} - $errMsg");
        debugPrint("========================================================================\n");
        throw Exception(errMsg);
      }
    } catch (e, stack) {
      debugPrint("=== LEAVE API EXCEPTION/ERROR (getLeaveBalance) ===");
      debugPrint("Error     : $e");
      debugPrint("StackTrace: $stack");
      if (e is Exception) rethrow;
      if (e is Error) throw Exception("Response parsing error: $e");
      throw Exception("Failed to connect to server: $e");
    }
  }

  // ---------------------------------------------------------------------------
  // C. POST /api/v1/sfa/leave/requests
  // ---------------------------------------------------------------------------
  Future<LeaveRequestData> submitLeaveRequest(LeaveRequestPayload request) async {
    const endpoint = "/api/v1/sfa/leave/requests";
    final token = SharedPrefsManager.getToken();
    if (token == null || token.isEmpty) {
      throw Exception("Authentication token not found. Please login again.");
    }

    final fullUrl = "$baseUrl$endpoint";
    final maskedHeader = _getMaskedAuthHeader(token);
    final reqBody = request.toJson();

    debugPrint("================================================================================");
    debugPrint("=== LEAVE API: APPLY FOR LEAVE ===");
    debugPrint("================================================================================");
    debugPrint("API Name           : Apply For Leave");
    debugPrint("API Endpoint       : $endpoint");
    debugPrint("HTTP Method        : POST");
    debugPrint("Complete URL       : $fullUrl");
    debugPrint("Request Headers    : {Accept: application/json, Authorization: $maskedHeader}");
    debugPrint("Request Body       : $reqBody");

    try {
      final response = await _dio.post(
        endpoint,
        data: reqBody,
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      debugPrint("Response Status Code: ${response.statusCode}");
      debugPrint("Raw Response Body  : ${response.data}");

      final data = response.data;
      if (data == null) {
        throw Exception("Server returned empty body (Status: ${response.statusCode})");
      }

      final Map<String, dynamic> json = data is String
          ? Map<String, dynamic>.from(jsonDecode(data))
          : Map<String, dynamic>.from(data);

      if (response.statusCode == 400 || json['code'] == 'VALIDATION_ERROR') {
        final errorMsg = _extractCleanErrorMessage(json, statusCode: 400);
        debugPrint("Validation Error (400) : $errorMsg");
        debugPrint("========================================================================\n");
        throw Exception(errorMsg);
      }

      if (response.statusCode == 409 ||
          json['code'] == 'INSUFFICIENT_LEAVE_BALANCE' ||
          json['code'] == 'LEAVE_OVERLAP') {
        final errorMsg = _extractCleanErrorMessage(
          json,
          statusCode: 409,
          defaultMsg: json['code'] == 'INSUFFICIENT_LEAVE_BALANCE'
              ? "Insufficient leave balance for the requested leave type."
              : "An existing leave request overlaps with the selected dates.",
        );
        debugPrint("Conflict Error (409) : ${json['code']} - $errorMsg");
        debugPrint("========================================================================\n");
        throw Exception(errorMsg);
      }

      if (response.statusCode != null && response.statusCode! >= 200 && response.statusCode! < 300) {
        final rawData = json['data'] ?? json;
        final result = LeaveRequestData.fromJson(Map<String, dynamic>.from(rawData));

        debugPrint("Parsed Created Request UUID : ${result.uuid}");
        debugPrint("Parsed Leave Type          : ${result.leaveTypeName}");
        debugPrint("Parsed Status              : ${result.status}");
        debugPrint("Parsed Total Days          : ${result.totalDays}");
        debugPrint("Parsed Reporting Manager   : ${result.reviewerName ?? result.reportingManagerName}");
        debugPrint("========================================================================\n");
        return result;
      } else {
        final errMsg = json['message']?.toString() ?? "Failed to submit leave request (${response.statusCode})";
        debugPrint("Error Code/Message         : ${json['code']} - $errMsg");
        debugPrint("========================================================================\n");
        throw Exception(errMsg);
      }
    } catch (e, stack) {
      debugPrint("=== LEAVE API EXCEPTION/ERROR (submitLeaveRequest) ===");
      debugPrint("Error     : $e");
      debugPrint("StackTrace: $stack");
      if (e is Exception) rethrow;
      if (e is Error) throw Exception("Response parsing error: $e");
      throw Exception("Failed to connect to server: $e");
    }
  }

  // ---------------------------------------------------------------------------
  // D. GET /api/v1/sfa/leave/requests?page=&size=
  // ---------------------------------------------------------------------------
  Future<LeaveHistoryPaginatedResponse> getLeaveHistory({int page = 0, int size = 20}) async {
    const endpoint = "/api/v1/sfa/leave/requests";
    final token = SharedPrefsManager.getToken();
    if (token == null || token.isEmpty) {
      throw Exception("Authentication token not found. Please login again.");
    }

    final queryParams = {'page': page, 'size': size};
    final fullUrl = "$baseUrl$endpoint?page=$page&size=$size";
    final maskedHeader = _getMaskedAuthHeader(token);

    debugPrint("================================================================================");
    debugPrint("=== LEAVE API: GET LEAVE HISTORY ===");
    debugPrint("================================================================================");
    debugPrint("API Name           : Get Leave History");
    debugPrint("API Endpoint       : $endpoint");
    debugPrint("HTTP Method        : GET");
    debugPrint("Complete URL       : $fullUrl");
    debugPrint("Request Headers    : {Accept: application/json, Authorization: $maskedHeader}");
    debugPrint("Query Parameters   : $queryParams");
    debugPrint("Request Body       : N/A");

    try {
      final response = await _dio.get(
        endpoint,
        queryParameters: queryParams,
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      debugPrint("Response Status Code: ${response.statusCode}");
      debugPrint("Raw Response Body  : ${response.data}");

      final data = response.data;
      if (data == null) {
        throw Exception("Server returned empty body (Status: ${response.statusCode})");
      }

      final Map<String, dynamic> json = data is String
          ? Map<String, dynamic>.from(jsonDecode(data))
          : Map<String, dynamic>.from(data);

      if (response.statusCode != null && response.statusCode! >= 200 && response.statusCode! < 300) {
        final rawHistoryData = json['data'] ?? json;
        final historyResponse = LeaveHistoryPaginatedResponse.fromJson(rawHistoryData is Map<String, dynamic> ? rawHistoryData : json);

        debugPrint("Parsed History Items Count : ${historyResponse.content.length}");
        debugPrint("Total Elements             : ${historyResponse.totalElements}");
        debugPrint("Total Pages                : ${historyResponse.totalPages}");
        for (var item in historyResponse.content) {
          debugPrint(" - Request UUID: ${item.uuid}, Type: ${item.leaveTypeName}, Status: ${item.status}, Days: ${item.totalDays}, Dates: ${item.fromDate} to ${item.toDate}");
        }
        debugPrint("========================================================================\n");
        return historyResponse;
      } else {
        final errMsg = json['message']?.toString() ?? "Failed to fetch leave history (${response.statusCode})";
        debugPrint("Error Code/Message         : ${json['code']} - $errMsg");
        debugPrint("========================================================================\n");
        throw Exception(errMsg);
      }
    } catch (e, stack) {
      debugPrint("=== LEAVE API EXCEPTION/ERROR (getLeaveHistory) ===");
      debugPrint("Error     : $e");
      debugPrint("StackTrace: $stack");
      if (e is Exception) rethrow;
      if (e is Error) throw Exception("Response parsing error: $e");
      throw Exception("Failed to connect to server: $e");
    }
  }

  // ---------------------------------------------------------------------------
  // E. GET /api/v1/sfa/leave/requests/{requestUuid}
  // ---------------------------------------------------------------------------
  Future<LeaveRequestData> getLeaveRequestDetails(String requestUuid) async {
    final endpoint = "/api/v1/sfa/leave/requests/$requestUuid";
    final token = SharedPrefsManager.getToken();
    if (token == null || token.isEmpty) {
      throw Exception("Authentication token not found. Please login again.");
    }

    final fullUrl = "$baseUrl$endpoint";
    final maskedHeader = _getMaskedAuthHeader(token);

    debugPrint("================================================================================");
    debugPrint("=== LEAVE API: GET LEAVE REQUEST DETAILS ===");
    debugPrint("================================================================================");
    debugPrint("API Name           : Get Leave Request Details");
    debugPrint("API Endpoint       : $endpoint");
    debugPrint("HTTP Method        : GET");
    debugPrint("Complete URL       : $fullUrl");
    debugPrint("Request Headers    : {Accept: application/json, Authorization: $maskedHeader}");
    debugPrint("Path Parameters    : {requestUuid: $requestUuid}");
    debugPrint("Request Body       : N/A");

    try {
      final response = await _dio.get(
        endpoint,
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      debugPrint("Response Status Code: ${response.statusCode}");
      debugPrint("Raw Response Body  : ${response.data}");

      final data = response.data;
      if (data == null) {
        throw Exception("Server returned empty body (Status: ${response.statusCode})");
      }

      final Map<String, dynamic> json = data is String
          ? Map<String, dynamic>.from(jsonDecode(data))
          : Map<String, dynamic>.from(data);

      if (response.statusCode != null && response.statusCode! >= 200 && response.statusCode! < 300) {
        final rawData = json['data'] ?? json;
        final result = LeaveRequestData.fromJson(Map<String, dynamic>.from(rawData));

        debugPrint("Parsed Request Details:");
        debugPrint(" - UUID             : ${result.uuid}");
        debugPrint(" - Leave Type       : ${result.leaveTypeName}");
        debugPrint(" - From Date        : ${result.fromDate}");
        debugPrint(" - To Date          : ${result.toDate}");
        debugPrint(" - Total Days       : ${result.totalDays}");
        debugPrint(" - Half Day         : ${result.halfDay}");
        debugPrint(" - Status           : ${result.status}");
        debugPrint(" - Reason           : ${result.reason}");
        debugPrint(" - Reviewer Name    : ${result.reviewerName ?? 'N/A'}");
        debugPrint(" - Reviewer Comment : ${result.reviewerComment ?? 'N/A'}");
        debugPrint(" - Reviewed At      : ${result.reviewedAt ?? 'N/A'}");
        debugPrint("========================================================================\n");
        return result;
      } else {
        final errMsg = json['message']?.toString() ?? "Failed to fetch leave request details (${response.statusCode})";
        debugPrint("Error Code/Message         : ${json['code']} - $errMsg");
        debugPrint("========================================================================\n");
        throw Exception(errMsg);
      }
    } catch (e, stack) {
      debugPrint("=== LEAVE API EXCEPTION/ERROR (getLeaveRequestDetails) ===");
      debugPrint("Error     : $e");
      debugPrint("StackTrace: $stack");
      if (e is Exception) rethrow;
      if (e is Error) throw Exception("Response parsing error: $e");
      throw Exception("Failed to connect to server: $e");
    }
  }

  // ---------------------------------------------------------------------------
  // F. POST /api/v1/sfa/leave/requests/{requestUuid}/cancel
  // ---------------------------------------------------------------------------
  Future<LeaveRequestData> cancelLeaveRequest(String requestUuid, {String? reason}) async {
    final endpoint = "/api/v1/sfa/leave/requests/$requestUuid/cancel";
    final token = SharedPrefsManager.getToken();
    if (token == null || token.isEmpty) {
      throw Exception("Authentication token not found. Please login again.");
    }

    final fullUrl = "$baseUrl$endpoint";
    final maskedHeader = _getMaskedAuthHeader(token);
    final hasReason = reason != null && reason.trim().isNotEmpty;
    final Map<String, dynamic>? reqBody = hasReason ? {"reason": reason.trim()} : null;

    debugPrint("================================================================================");
    debugPrint("[LEAVE_CANCEL_REQUEST]");
    debugPrint("API Name           : Cancel Leave Request");
    debugPrint("API Endpoint       : $endpoint");
    debugPrint("HTTP Method        : POST");
    debugPrint("Complete URL       : $fullUrl");
    debugPrint("Request Headers    : {Accept: application/json, Authorization: $maskedHeader}");
    debugPrint("Path Parameters    : {requestUuid: $requestUuid}");
    debugPrint("Request Body       : ${reqBody != null ? jsonEncode(reqBody) : 'N/A'}");
    debugPrint("================================================================================");

    try {
      final response = await _dio.post(
        endpoint,
        data: reqBody,
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      debugPrint("================================================================================");
      debugPrint("[LEAVE_CANCEL_RESPONSE]");
      debugPrint("Response Status Code: ${response.statusCode}");
      debugPrint("Complete Response Body: ${response.data}");

      final data = response.data;
      if (data == null) {
        throw Exception("Server returned empty body (Status: ${response.statusCode})");
      }

      final Map<String, dynamic> json = data is String
          ? Map<String, dynamic>.from(jsonDecode(data))
          : Map<String, dynamic>.from(data);

      final String? errCode = json['code']?.toString();

      if (response.statusCode == 409 || errCode == 'LEAVE_REQUEST_NOT_CANCELLABLE') {
        final errMsg = json['message']?.toString() ?? "This leave request cannot be cancelled.";
        debugPrint("================================================================================");
        debugPrint("[LEAVE_CANCEL_ERROR]");
        debugPrint("Error Status Code   : 409");
        debugPrint("Error Code          : ${errCode ?? 'LEAVE_REQUEST_NOT_CANCELLABLE'}");
        debugPrint("API Error Body      : $json");
        debugPrint("Error Message       : $errMsg");
        debugPrint("========================================================================\n");
        throw Exception(errMsg);
      }

      if (response.statusCode == 404 || errCode == 'LEAVE_REQUEST_NOT_FOUND') {
        final errMsg = json['message']?.toString() ?? "Leave request was not found.";
        debugPrint("================================================================================");
        debugPrint("[LEAVE_CANCEL_ERROR]");
        debugPrint("Error Status Code   : 404");
        debugPrint("Error Code          : ${errCode ?? 'LEAVE_REQUEST_NOT_FOUND'}");
        debugPrint("API Error Body      : $json");
        debugPrint("Error Message       : $errMsg");
        debugPrint("========================================================================\n");
        throw Exception(errMsg);
      }

      if (response.statusCode != null && response.statusCode! >= 200 && response.statusCode! < 300) {
        final rawData = json['data'] ?? json;
        LeaveRequestData result;
        if (rawData is Map<String, dynamic>) {
          result = LeaveRequestData.fromJson(rawData);
        } else {
          result = LeaveRequestData(
            uuid: requestUuid,
            leaveTypeName: '',
            fromDate: '',
            toDate: '',
            totalDays: 0,
            reason: reason ?? '',
            status: 'CANCELLED',
          );
        }

        debugPrint("Parsed Cancelled Request UUID : ${result.uuid}");
        debugPrint("Parsed Status                 : ${result.status}");
        debugPrint("========================================================================\n");
        return result;
      } else {
        final errMsg = json['message']?.toString() ?? "Failed to cancel leave request (${response.statusCode})";
        debugPrint("================================================================================");
        debugPrint("[LEAVE_CANCEL_ERROR]");
        debugPrint("Error Status Code   : ${response.statusCode}");
        debugPrint("Error Code          : ${errCode ?? 'UNKNOWN_ERROR'}");
        debugPrint("API Error Body      : $json");
        debugPrint("Error Message       : $errMsg");
        debugPrint("========================================================================\n");
        throw Exception(errMsg);
      }
    } catch (e, stack) {
      if (e is! Exception || (!e.toString().contains('LEAVE_CANCEL_ERROR') && !e.toString().contains('cannot be cancelled') && !e.toString().contains('was not found'))) {
        debugPrint("================================================================================");
        debugPrint("[LEAVE_CANCEL_ERROR]");
        debugPrint("Exception Details   : $e");
        debugPrint("StackTrace          : $stack");
        debugPrint("========================================================================\n");
      }
      if (e is Exception) rethrow;
      if (e is Error) throw Exception("Response parsing error: $e");
      throw Exception("Failed to connect to server: $e");
    }
  }
}
