import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:http_parser/http_parser.dart';
import '../../../core/utils/shared_prefs_manager.dart';
import '../../models/visit_check_in_models.dart';

class VisitApiService {
  final String baseUrl = "https://api-staging.rahulpatel.online";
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

      return ValidateLocationResponse.fromJson(json);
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
    required String visitType, // PLANNED or UNPLANNED
    String? visitPlanId, // required for PLANNED visits
    required double latitude,
    required double longitude,
    required double accuracy,
    required String photoPath,
    required String photoCapturedAt, // ISO 8601 with +05:30
    bool isMockLocation = false,
    String? deviceId,
  }) async {
    final endpoint = "/api/v1/sfa/visits/check-in/first-time";
    final headers = await _getAuthHeaders();

    final map = <String, dynamic>{
      'customerId': customerId,
      'visitType': visitType,
      'latitude': latitude,
      'longitude': longitude,
      'accuracy': accuracy,
      'photoCapturedAt': photoCapturedAt,
      'isMockLocation': isMockLocation,
      'photo': await MultipartFile.fromFile(
        photoPath,
        filename: 'shop_checkin_${DateTime.now().millisecondsSinceEpoch}.jpg',
        contentType: MediaType('image', 'jpeg'),
      ),
    };

    if (visitType == 'PLANNED' && visitPlanId != null && visitPlanId.trim().isNotEmpty) {
      map['visitPlanId'] = visitPlanId.trim();
    }
    if (deviceId != null && deviceId.trim().isNotEmpty) {
      map['deviceId'] = deviceId.trim();
    }

    final formData = FormData.fromMap(map);

    if (kDebugMode) {
      print("POST $endpoint (First-Time Multipart Check-In) customerId: $customerId, visitType: $visitType");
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

      return VisitCheckInResponse.fromJson(json);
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

  /// 3. API 3 - Normal Customer Check-In
  /// POST /api/v1/sfa/visits/check-in (multipart/form-data)
  Future<VisitCheckInResponse> normalCheckIn({
    required String customerId,
    required String visitType, // PLANNED or UNPLANNED
    String? visitPlanId, // required for PLANNED visits
    required double latitude,
    required double longitude,
    required double accuracy,
    required String photoPath,
    required String photoCapturedAt, // ISO 8601 with +05:30
    bool isMockLocation = false,
    String? deviceId,
  }) async {
    final endpoint = "/api/v1/sfa/visits/check-in";
    final headers = await _getAuthHeaders();

    final map = <String, dynamic>{
      'customerId': customerId,
      'visitType': visitType,
      'latitude': latitude,
      'longitude': longitude,
      'accuracy': accuracy,
      'photoCapturedAt': photoCapturedAt,
      'isMockLocation': isMockLocation,
      'photo': await MultipartFile.fromFile(
        photoPath,
        filename: 'shop_checkin_${DateTime.now().millisecondsSinceEpoch}.jpg',
        contentType: MediaType('image', 'jpeg'),
      ),
    };

    if (visitType == 'PLANNED' && visitPlanId != null && visitPlanId.trim().isNotEmpty) {
      map['visitPlanId'] = visitPlanId.trim();
    }
    if (deviceId != null && deviceId.trim().isNotEmpty) {
      map['deviceId'] = deviceId.trim();
    }

    final formData = FormData.fromMap(map);

    if (kDebugMode) {
      print("POST $endpoint (Normal Multipart Check-In) customerId: $customerId, visitType: $visitType");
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

      return VisitCheckInResponse.fromJson(json);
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

  /// Parses error responses into structured VisitApiException
  VisitApiException _parseDioError(DioException e) {
    final statusCode = e.response?.statusCode ?? 500;
    final responseData = e.response?.data;

    String code = 'SERVER_ERROR';
    String message = 'An error occurred while connecting to the server.';
    double? distanceM;
    double? allowedRadiusM;

    if (responseData != null) {
      try {
        final Map<String, dynamic> json = responseData is String
            ? Map<String, dynamic>.from(jsonDecode(responseData))
            : Map<String, dynamic>.from(responseData);

        if (json.containsKey('code')) {
          code = json['code'].toString();
        }
        if (json.containsKey('message')) {
          message = json['message'].toString();
        }

        final data = json['data'];
        if (data is Map<String, dynamic>) {
          if (data.containsKey('distanceM')) {
            distanceM = (data['distanceM'] as num?)?.toDouble();
          }
          if (data.containsKey('allowedRadiusM')) {
            allowedRadiusM = (data['allowedRadiusM'] as num?)?.toDouble();
          }
        }
      } catch (_) {}
    }

    // Custom user-friendly messages according to error code specs
    switch (code) {
      case '404':
      case 'CUSTOMER_LOCATION_NOT_FOUND':
        message = message.isNotEmpty ? message : 'Customer location not found.';
        break;
      case 'DAY_CHECKIN_REQUIRED':
        message = 'Please check in your attendance before starting a customer visit.';
        break;
      case 'PLAN_LINE_NOT_AVAILABLE':
        message = 'The selected plan or customer is not available for this visit.';
        break;
      case 'VISIT_ALREADY_ACTIVE':
        message = 'This customer already has an active visit.';
        break;
      case 'EMPLOYEE_HAS_ACTIVE_VISIT':
        message = 'You already have another active visit in progress.';
        break;
      case 'VISIT_ALREADY_MARKED':
        message = 'This customer has already been visited today.';
        break;
      case 'CUSTOMER_LOCATION_ALREADY_EXISTS':
        message = 'Customer location already exists. Switching to location validation flow.';
        break;
      case 'LOW_GPS_ACCURACY':
        message = 'GPS accuracy is low. Please wait for a better GPS fix or move to an open area.';
        break;
      case 'LOCATION_STALE':
        message = 'Location data is stale. Please refresh your location.';
        break;
      case 'OUT_OF_RADIUS':
        message = message.isNotEmpty ? message : 'You are outside the allowed customer radius.';
        break;
      case 'MASTER_DATA_UNAVAILABLE':
        message = 'Master data service is temporarily unavailable. Please try again later.';
        break;
      case 'STORAGE_UNAVAILABLE':
        message = 'Image storage service is temporarily unavailable. Please try again later.';
        break;
      case 'VALIDATION_ERROR':
        message = message.isNotEmpty ? message : 'Validation failed for request data.';
        break;
      default:
        if (message.isEmpty) {
          message = 'Server Error ($statusCode). Please try again.';
        }
    }

    return VisitApiException(
      code: code,
      message: message,
      statusCode: statusCode,
      distanceM: distanceM,
      allowedRadiusM: allowedRadiusM,
    );
  }
}
