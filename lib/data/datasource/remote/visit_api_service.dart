import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:flutter_practice_sr_level/core/utils/shared_prefs_manager.dart';
import 'package:flutter_practice_sr_level/data/models/visit_check_in_models.dart';
import 'package:flutter_practice_sr_level/data/models/visit_details_models.dart';
import 'package:flutter_practice_sr_level/data/models/order_suppliers_models.dart';
import 'package:flutter_practice_sr_level/config/api_config.dart';
import 'package:flutter_practice_sr_level/data/models/active_visit_response.dart';
import 'package:flutter_practice_sr_level/data/models/visit_history_response.dart';

class VisitApiService {
  String get baseUrl => ApiConfig.baseUrl;
  late final Dio _dio;

  VisitApiService() {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {"Accept": "application/json"},
        validateStatus: (status) => status != null && status >= 200 && status < 300,
      ),
    );
  }

  Future<Map<String, String>> _getAuthHeaders() async {
    final token = SharedPrefsManager.getToken();
    if (token == null || token.isEmpty) {
      throw VisitApiException(
        code: 'UNAUTHORIZED',
        message: 'Authentication token not found. Please log in again.',
        statusCode: 401,
      );
    }
    return {"Authorization": "Bearer $token"};
  }

  /// GET /api/v1/sfa/visits/active
  Future<ActiveVisitResponse> getActiveVisit() async {
    final endpoint = "/api/v1/sfa/visits/active";
    final headers = await _getAuthHeaders();

    if (kDebugMode) {
      print("GET $endpoint (Check Active Visit)");
    }

    try {
      final response = await _dio.get(
        endpoint,
        options: Options(headers: headers),
      );

      final data = response.data;
      final Map<String, dynamic> json = data is String
          ? Map<String, dynamic>.from(jsonDecode(data))
          : Map<String, dynamic>.from(data);

      return ActiveVisitResponse.fromJson(json);
    } on DioException catch (e) {
      if (kDebugMode) {
        print("Error fetching active visit: ${e.message}");
      }
      throw _parseDioError(e);
    } catch (e) {
      if (e is VisitApiException) rethrow;
      throw VisitApiException(
        code: 'UNKNOWN_ERROR',
        message: e.toString(),
        statusCode: 500,
      );
    }
  }

  /// 1. API 1 - Validate Customer Location
  /// POST /api/v1/sfa/visits/validate-location
  Future<ValidateLocationResponse> validateLocation(
      ValidateLocationRequest request) async {
    final endpoint = "/api/v1/sfa/visits/validate-location";
    final headers = await _getAuthHeaders();
    headers["Content-Type"] = "application/json";

    if (kDebugMode) {
      print("POST $endpoint payload: ${jsonEncode(request.toJson())}");
    }

    try {
      final response = await _dio.post(
        endpoint,
        data: request.toJson(),
        options: Options(headers: headers),
      );

      final data = response.data;
      final Map<String, dynamic> json = data is String
          ? Map<String, dynamic>.from(jsonDecode(data))
          : Map<String, dynamic>.from(data);

      final res = ValidateLocationResponse.fromJson(json);
      if (!res.success) {
        throw _parseErrorPayload(
          statusCode: response.statusCode ?? 200,
          json: json,
        );
      }
      return res;
    } on DioException catch (e) {
      throw _parseDioError(e);
    } catch (e) {
      if (e is VisitApiException) rethrow;
      throw VisitApiException(
        code: 'UNKNOWN_ERROR',
        message: e.toString(),
        statusCode: 500,
      );
    }
  }

  /// 2. API 2 - First-Time Customer Check-In
  /// POST /api/v1/sfa/visits/check-in/first-time (multipart/form-data)
  Future<VisitCheckInResponse> firstTimeCheckIn({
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
  }) async {
    return _sendCheckInMultipart(
      endpoint: "/api/v1/sfa/visits/check-in/first-time",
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

  /// 3. API 3 - Normal Customer Check-In
  /// POST /api/v1/sfa/visits/check-in (multipart/form-data)
  Future<VisitCheckInResponse> normalCheckIn({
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
  }) async {
    return _sendCheckInMultipart(
      endpoint: "/api/v1/sfa/visits/check-in",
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

  Future<VisitCheckInResponse> _sendCheckInMultipart({
    required String endpoint,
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
  }) async {
    final uri = Uri.parse("$baseUrl$endpoint");
    final headers = await _getAuthHeaders();
    final request = http.MultipartRequest('POST', uri);

    request.headers.addAll(headers);

    if (visitType.trim() == 'PLANNED' && (visitPlanId == null || visitPlanId.trim().isEmpty)) {
      throw VisitApiException(
        code: 'VALIDATION_ERROR',
        message: 'Visit plan ID is missing for planned visit. Cannot proceed with check-in.',
        statusCode: 400,
      );
    }

    final fields = <String, String>{
      'customerId': customerId.trim(),
      'visitType': visitType.trim(),
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
      'accuracy': accuracy.toString(),
      'photoCapturedAt': photoCapturedAt,
      'isMockLocation': isMockLocation.toString(),
    };

    if (visitType.trim() == 'PLANNED' && visitPlanId != null && visitPlanId.trim().isNotEmpty) {
      fields['visitPlanId'] = visitPlanId.trim();
    }
    if (deviceId != null && deviceId.trim().isNotEmpty) {
      fields['deviceId'] = deviceId.trim();
    }

    request.fields.addAll(fields);

    try {
      if (photoPath != null && photoPath.trim().isNotEmpty) {
        final file = File(photoPath);
        if (!file.existsSync()) {
          throw VisitApiException(
            code: 'VALIDATION_ERROR',
            message: 'Captured photo file not found on device.',
            statusCode: 400,
          );
        }
        final length = await file.length();
        if (length == 0) {
          throw VisitApiException(
            code: 'VALIDATION_ERROR',
            message: 'Captured photo file is empty.',
            statusCode: 400,
          );
        }
        if (length > 5 * 1024 * 1024) {
          throw VisitApiException(
            code: 'VALIDATION_ERROR',
            message: 'Photo size exceeds 5 MB limit.',
            statusCode: 400,
          );
        }

        final ext = photoPath.split('.').last.toLowerCase();
        final subType = (ext == 'png') ? 'png' : 'jpeg';
        request.files.add(await http.MultipartFile.fromPath(
          'photo',
          photoPath,
          contentType: MediaType('image', subType),
        ));
      }

      if (kDebugMode) {
        final maskedHeaders = Map<String, String>.from(headers);
        if (maskedHeaders.containsKey('Authorization')) {
          maskedHeaders['Authorization'] = 'Bearer ****';
        }
        print("========== [MULTIPART CHECK-IN REQUEST] ==========");
        print("Endpoint       : POST $endpoint");
        print("Headers        : $maskedHeaders");
        print("Fields         : ${request.fields}");
        print("Files Count    : ${request.files.length}");
        print("===================================================");
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      final responseBody = response.body;
      Map<String, dynamic> json = {};
      if (responseBody.isNotEmpty) {
        try {
          final decoded = jsonDecode(responseBody);
          if (decoded is Map<String, dynamic>) {
            json = decoded;
          }
        } catch (_) {}
      }

      if (kDebugMode) {
        print("========== [MULTIPART CHECK-IN RESPONSE] ==========");
        print("HTTP Status : ${response.statusCode}");
        print("Body        : $responseBody");
        print("====================================================");
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final res = VisitCheckInResponse.fromJson(json);
        if (!res.success || res.data == null) {
          throw _parseHttpError(response.statusCode, json);
        }
        return res;
      } else {
        throw _parseHttpError(response.statusCode, json);
      }
    } catch (e) {
      if (kDebugMode) {
        print("========== [MULTIPART CHECK-IN ERROR] ==========");
        print("Error Details : $e");
        print("=================================================");
      }
      if (e is VisitApiException) rethrow;
      throw VisitApiException(
        code: 'UNKNOWN_ERROR',
        message: e.toString(),
        statusCode: 500,
      );
    }
  }

  VisitApiException _parseHttpError(int statusCode, Map<String, dynamic> json) {
    return _parseErrorPayload(
      statusCode: statusCode,
      json: json,
    );
  }

  /// 4. API 4 - Check-Out Visit
  /// POST /api/v1/sfa/visits/{visitId}/check-out (multipart/form-data)
  Future<VisitCheckOutResponse> checkOutVisit({
    required String visitId,
    required double latitude,
    required double longitude,
    required double accuracy,
    required String capturedAt,
    required List<String> photoPaths,
    bool isMockLocation = false,
    String? notes,
  }) async {
    final endpoint = "/api/v1/sfa/visits/$visitId/check-out";
    final headers = await _getAuthHeaders();

    final formData = FormData();
    formData.fields.add(MapEntry('latitude', latitude.toString()));
    formData.fields.add(MapEntry('longitude', longitude.toString()));
    formData.fields.add(MapEntry('accuracy', accuracy.toString()));
    formData.fields.add(MapEntry('capturedAt', capturedAt));
    formData.fields.add(MapEntry('isMockLocation', isMockLocation.toString()));
    if (notes != null && notes.trim().isNotEmpty) {
      formData.fields.add(MapEntry('notes', notes.trim()));
    }

    final List<Map<String, dynamic>> photoDetailsLog = [];

    for (int i = 0; i < photoPaths.length; i++) {
      final path = photoPaths[i];
      final ext = path.split('.').last.toLowerCase();
      final mimeType = (ext == 'png') ? MediaType('image', 'png') : MediaType('image', 'jpeg');
      final fileName = 'visit_checkout_${DateTime.now().millisecondsSinceEpoch}_$i.$ext';
      final file = await MultipartFile.fromFile(
        path,
        filename: fileName,
        contentType: mimeType,
      );
      formData.files.add(MapEntry('photos', file));

      if (kDebugMode) {
        int bytes = 0;
        try {
          final f = File(path);
          if (f.existsSync()) {
            bytes = f.lengthSync();
          }
        } catch (_) {}
        photoDetailsLog.add({
          'fileName': fileName,
          'path': path,
          'mimeType': mimeType.toString(),
          'sizeBytes': bytes,
          'sizeFormatted': bytes > 1024 * 1024
              ? '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB'
              : '${(bytes / 1024).toStringAsFixed(1)} KB ($bytes bytes)',
        });
      }
    }

    // 1. Request Body Logging (Debug mode only)
    if (kDebugMode) {
      final reqLog = StringBuffer();
      reqLog.writeln('========== [CHECK-OUT API REQUEST] ==========');
      reqLog.writeln('Endpoint       : POST $endpoint');
      reqLog.writeln('Multipart Fields:');
      reqLog.writeln('  • visitId        : $visitId');
      reqLog.writeln('  • latitude       : $latitude');
      reqLog.writeln('  • longitude      : $longitude');
      reqLog.writeln('  • accuracy       : $accuracy');
      reqLog.writeln('  • capturedAt     : $capturedAt');
      reqLog.writeln('  • isMockLocation : $isMockLocation');
      reqLog.writeln('  • notes          : ${notes ?? "(none)"}');
      reqLog.writeln('Multipart Files (Count: ${photoPaths.length}):');
      for (int i = 0; i < photoDetailsLog.length; i++) {
        final p = photoDetailsLog[i];
        reqLog.writeln('  [${i + 1}] File: ${p['fileName']} | MIME: ${p['mimeType']} | Size: ${p['sizeFormatted']}');
      }
      reqLog.writeln('==============================================');
      debugPrint(reqLog.toString());
    }

    try {
      final response = await _dio.post(
        endpoint,
        data: formData,
        options: Options(headers: headers),
      );

      final data = response.data;
      final Map<String, dynamic> json = data is String
          ? Map<String, dynamic>.from(jsonDecode(data))
          : Map<String, dynamic>.from(data);

      final result = VisitCheckOutResponse.fromJson(json);

      // 2. Response Body Logging (Debug mode only)
      if (kDebugMode) {
        final resLog = StringBuffer();
        resLog.writeln('========== [CHECK-OUT API RESPONSE] ==========');
        resLog.writeln('HTTP Status Code : ${response.statusCode}');
        resLog.writeln('Success          : ${result.success}');
        resLog.writeln('Code             : ${result.code}');
        resLog.writeln('Message          : ${result.message}');
        if (result.data != null) {
          final d = result.data!;
          resLog.writeln('Response Data:');
          resLog.writeln('  • visitId         : ${d.visitId}');
          resLog.writeln('  • status          : ${d.status}');
          resLog.writeln('  • checkOutTime    : ${d.checkOutTime}');
          resLog.writeln('  • durationSeconds : ${d.durationSeconds}');
          resLog.writeln('  • distanceM       : ${d.distanceM}');
          resLog.writeln('  • allowedRadiusM  : ${d.allowedRadiusM}');
          resLog.writeln('  • photoUrls       : ${d.photoUrls}');
        } else {
          resLog.writeln('Response Data    : null');
        }
        resLog.writeln('Complete Response JSON:');
        try {
          resLog.writeln(const JsonEncoder.withIndent('  ').convert(json));
        } catch (_) {
          resLog.writeln(json.toString());
        }
        resLog.writeln('===============================================');
        debugPrint(resLog.toString());
      }

      return result;
    } on DioException catch (e) {
      final parsedException = _parseDioError(e);

      // 3. Error Logging for DioException (Debug mode only)
      if (kDebugMode) {
        final errLog = StringBuffer();
        errLog.writeln('========== [CHECK-OUT API ERROR] ==========');
        errLog.writeln('Endpoint         : POST $endpoint');
        errLog.writeln('HTTP Status Code : ${e.response?.statusCode ?? "N/A"}');
        errLog.writeln('API Error Body   : ${e.response?.data ?? "N/A"}');
        errLog.writeln('Error Code       : ${parsedException.code}');
        errLog.writeln('Error Message    : ${parsedException.message}');
        errLog.writeln('Exception Details: ${e.toString()}');
        errLog.writeln('============================================');
        debugPrint(errLog.toString());
      }

      throw parsedException;
    } catch (e) {
      // 3. Error Logging for Unhandled Exceptions (Debug mode only)
      if (kDebugMode) {
        final errLog = StringBuffer();
        errLog.writeln('========== [CHECK-OUT API ERROR] ==========');
        errLog.writeln('Endpoint         : POST $endpoint');
        errLog.writeln('HTTP Status Code : 500 (Unhandled Exception)');
        errLog.writeln('API Error Body   : N/A');
        errLog.writeln('Error Message    : ${e.toString()}');
        errLog.writeln('Exception Details: ${e.toString()}');
        errLog.writeln('============================================');
        debugPrint(errLog.toString());
      }

      if (e is VisitApiException) rethrow;
      throw VisitApiException(
        code: 'UNKNOWN_ERROR',
        message: e.toString(),
        statusCode: 500,
      );
    }
  }

  /// GET /api/v1/sfa/visits/{visitId}/details
  Future<VisitDetailsResponse> getVisitDetails(String visitId) async {
    final endpoint = "/api/v1/sfa/visits/$visitId/details";
    final headers = await _getAuthHeaders();

    if (kDebugMode) {
      print("GET $endpoint (Visit Details)");
    }

    try {
      final response = await _dio.get(
        endpoint,
        options: Options(headers: headers),
      );

      final data = response.data;
      final Map<String, dynamic> json = data is String
          ? Map<String, dynamic>.from(jsonDecode(data))
          : Map<String, dynamic>.from(data);

      return VisitDetailsResponse.fromJson(json);
    } on DioException catch (e) {
      if (kDebugMode) {
        print("Error fetching visit details: ${e.message}");
      }
      return VisitDetailsResponse(
        success: false,
        message: e.message,
      );
    } catch (e) {
      return VisitDetailsResponse(
        success: false,
        message: e.toString(),
      );
    }
  }

  /// GET /api/v1/sfa/order-suppliers
  Future<OrderSuppliersResponse> getOrderSuppliers({
    required String customerUuid,
    String? q,
    int page = 0,
    int size = 20,
  }) async {
    final endpoint = "/api/v1/sfa/order-suppliers";
    final headers = await _getAuthHeaders();

    final queryParams = <String, dynamic>{
      'customerUuid': customerUuid,
      'page': page,
      'size': size,
    };
    if (q != null && q.trim().isNotEmpty) {
      queryParams['q'] = q.trim();
    }

    if (kDebugMode) {
      print("GET $endpoint query: $queryParams");
    }

    try {
      final response = await _dio.get(
        endpoint,
        queryParameters: queryParams,
        options: Options(headers: headers),
      );

      final data = response.data;
      final Map<String, dynamic> json = data is String
          ? Map<String, dynamic>.from(jsonDecode(data))
          : Map<String, dynamic>.from(data);

      if (kDebugMode) {
        print("GET $endpoint query: $queryParams");
        print("GET $endpoint Response (${response.statusCode}): ${jsonEncode(json)}");
      }

      return OrderSuppliersResponse.fromJson(json);
    } on DioException catch (e) {
      if (kDebugMode) {
        print("Error fetching order suppliers: ${e.message}");
      }
      final parsed = _parseDioError(e);
      return OrderSuppliersResponse(
        success: false,
        message: parsed.message,
      );
    } catch (e) {
      return OrderSuppliersResponse(
        success: false,
        message: e.toString(),
      );
    }
  }

  /// GET /api/v1/sfa/visits/history
  Future<VisitHistoryResponse> getVisitHistory({
    String? date,
    String result = 'ALL',
    int page = 0,
    int size = 20,
  }) async {
    final endpoint = "/api/v1/sfa/visits/history";
    final headers = await _getAuthHeaders();

    final queryParams = <String, dynamic>{
      'result': result,
      'page': page,
      'size': size,
    };
    if (date != null && date.trim().isNotEmpty) {
      queryParams['date'] = date.trim();
    }

    if (kDebugMode) {
      final maskedHeaders = Map<String, String>.from(headers);
      if (maskedHeaders.containsKey('Authorization')) {
        maskedHeaders['Authorization'] = 'Bearer ****';
      }
      print("========== [VISIT HISTORY API REQUEST] ==========");
      print("Endpoint     : GET $endpoint");
      print("Headers      : $maskedHeaders");
      print("QueryParams  : $queryParams");
      print("==================================================");
    }

    try {
      final response = await _dio.get(
        endpoint,
        queryParameters: queryParams,
        options: Options(headers: headers),
      );

      final data = response.data;
      final Map<String, dynamic> json = data is String
          ? Map<String, dynamic>.from(jsonDecode(data))
          : Map<String, dynamic>.from(data);

      if (kDebugMode) {
        print("========== [VISIT HISTORY API RESPONSE] ==========");
        print("HTTP Status  : ${response.statusCode}");
        print("Body         : ${jsonEncode(json)}");
        print("===================================================");
      }

      return VisitHistoryResponse.fromJson(json);
    } on DioException catch (e) {
      if (kDebugMode) {
        print("========== [VISIT HISTORY API ERROR] ==========");
        print("Error        : ${e.message}");
        print("Response     : ${e.response?.data}");
        print("================================================");
      }
      final parsed = _parseDioError(e);
      return VisitHistoryResponse(
        success: false,
        code: parsed.code,
        message: parsed.message,
      );
    } catch (e) {
      if (kDebugMode) {
        print("========== [VISIT HISTORY API ERROR] ==========");
        print("Error        : $e");
        print("================================================");
      }
      return VisitHistoryResponse(
        success: false,
        code: 'UNKNOWN_ERROR',
        message: e.toString(),
      );
    }
  }

  /// Parses error responses into structured VisitApiException
  VisitApiException _parseDioError(DioException e) {
    final statusCode = e.response?.statusCode ?? 500;
    final responseData = e.response?.data;

    Map<String, dynamic>? json;
    if (responseData != null) {
      try {
        if (responseData is Map<String, dynamic>) {
          json = responseData;
        } else if (responseData is Map) {
          json = Map<String, dynamic>.from(responseData);
        } else if (responseData is String && responseData.trim().isNotEmpty) {
          final decoded = jsonDecode(responseData);
          if (decoded is Map<String, dynamic>) {
            json = decoded;
          } else if (decoded is Map) {
            json = Map<String, dynamic>.from(decoded);
          }
        }
      } catch (_) {}
    }

    return _parseErrorPayload(
      statusCode: statusCode,
      json: json,
      rawDioMessage: e.message,
    );
  }

  VisitApiException _parseErrorPayload({
    required int statusCode,
    Map<String, dynamic>? json,
    String? rawDioMessage,
  }) {
    String code = json?['code']?.toString() ?? _defaultCodeForStatusCode(statusCode);
    String? fieldErrorMsg;
    String? topLevelMsg = json?['message']?.toString();

    // 1. Extract field-level error message from errors[] list
    if (json != null && json.containsKey('errors')) {
      final errorsRaw = json['errors'];
      if (errorsRaw is List && errorsRaw.isNotEmpty) {
        for (final item in errorsRaw) {
          if (item is Map) {
            final itemMap = Map<String, dynamic>.from(item);
            final msg = itemMap['message']?.toString() ?? itemMap['msg']?.toString();
            if (msg != null && msg.trim().isNotEmpty) {
              fieldErrorMsg = msg.trim();
              break;
            }
          } else if (item is String && item.trim().isNotEmpty) {
            fieldErrorMsg = item.trim();
            break;
          }
        }
      }
    }

    double? distanceM;
    double? allowedRadiusM;
    if (json != null && json['data'] is Map) {
      final dataMap = Map<String, dynamic>.from(json['data'] as Map);
      if (dataMap.containsKey('distanceM')) {
        distanceM = (dataMap['distanceM'] as num?)?.toDouble();
      }
      if (dataMap.containsKey('allowedRadiusM')) {
        allowedRadiusM = (dataMap['allowedRadiusM'] as num?)?.toDouble();
      }
    }

    // Determine primary message precedence:
    // 1. Field error from errors[]
    // 2. Top-level message from JSON
    // 3. Domain-specific mapped code message
    // 4. HTTP status code default message
    String message = '';

    if (fieldErrorMsg != null && fieldErrorMsg.isNotEmpty) {
      message = fieldErrorMsg;
    } else if (topLevelMsg != null && topLevelMsg.trim().isNotEmpty) {
      message = topLevelMsg.trim();
    } else {
      final specialMsg = _getSpecialCodeMessage(code, topLevelMsg);
      if (specialMsg != null && specialMsg.isNotEmpty) {
        message = specialMsg;
      }
    }

    if (message.trim().isEmpty) {
      message = _getDefaultMessageForStatus(statusCode, rawDioMessage);
    }

    return VisitApiException(
      code: code,
      message: message,
      statusCode: statusCode,
      distanceM: distanceM,
      allowedRadiusM: allowedRadiusM,
    );
  }

  String _defaultCodeForStatusCode(int statusCode) {
    switch (statusCode) {
      case 400:
        return 'BAD_REQUEST';
      case 401:
        return 'UNAUTHORIZED';
      case 403:
        return 'FORBIDDEN';
      case 404:
        return 'NOT_FOUND';
      case 409:
        return 'CONFLICT';
      case 422:
        return 'VALIDATION_ERROR';
      case 500:
        return 'INTERNAL_SERVER_ERROR';
      default:
        return 'SERVER_ERROR';
    }
  }

  String? _getSpecialCodeMessage(String code, String? serverMessage) {
    switch (code) {
      case 'DAY_CHECKIN_REQUIRED':
        return 'Please check in your attendance before starting a customer visit.';
      case 'PLAN_LINE_NOT_AVAILABLE':
        return 'The selected plan or customer is not available for this visit.';
      case 'VISIT_ALREADY_ACTIVE':
        return 'This customer already has an active visit.';
      case 'EMPLOYEE_HAS_ACTIVE_VISIT':
        return 'You already have another active visit in progress.';
      case 'VISIT_ALREADY_MARKED':
        return 'This customer has already been visited today.';
      case 'CUSTOMER_LOCATION_ALREADY_EXISTS':
        return 'Customer location already exists. Switching to location validation flow.';
      case 'LOW_GPS_ACCURACY':
        return 'GPS accuracy is low. Please wait for a better GPS fix or move to an open area.';
      case 'LOCATION_STALE':
        return 'Location data is stale. Please refresh your location.';
      case 'OUT_OF_RADIUS':
        return (serverMessage != null && serverMessage.trim().isNotEmpty)
            ? serverMessage.trim()
            : 'You are outside the allowed customer radius.';
      case 'MASTER_DATA_UNAVAILABLE':
        return 'Master data service is temporarily unavailable. Please try again later.';
      case 'STORAGE_UNAVAILABLE':
        return 'Image storage service is temporarily unavailable. Please try again later.';
      default:
        return null;
    }
  }

  String _getDefaultMessageForStatus(int statusCode, String? rawDioMessage) {
    switch (statusCode) {
      case 400:
        return 'Bad request. Please verify your input data.';
      case 401:
        return 'Session expired or unauthorized. Please log in again.';
      case 403:
        return 'Access denied. You do not have permission to perform this action.';
      case 404:
        return 'Customer location or requested resource not found.';
      case 409:
        return 'Resource conflict. The requested action could not be completed.';
      case 422:
        return 'Validation failed for request data.';
      case 500:
      case 502:
      case 503:
      case 504:
        return 'Server error ($statusCode). Please try again later.';
      default:
        if (rawDioMessage != null && rawDioMessage.trim().isNotEmpty) {
          return rawDioMessage.trim();
        }
        return 'An error occurred while connecting to the server. Please check your internet connection and try again.';
    }
  }
}
