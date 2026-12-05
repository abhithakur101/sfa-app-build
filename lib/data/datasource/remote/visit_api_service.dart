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
import 'package:flutter_practice_sr_level/data/models/active_visit_response.dart';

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
  //  String? photoPath,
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
   //   photoPath: photoPath,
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

    final fields = <String, String>{
      'customerId': customerId.trim(),
      'visitType': visitType.trim(),
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
      'accuracy': accuracy.round().toString(),
      'photoCapturedAt': photoCapturedAt,
      'isMockLocation': isMockLocation.toString(),
    };

    if (visitType == 'PLANNED' && visitPlanId != null && visitPlanId.trim().isNotEmpty) {
      fields['visitPlanId'] = visitPlanId.trim();
    }
    if (deviceId != null && deviceId.trim().isNotEmpty) {
      fields['deviceId'] = deviceId.trim();
    }

    request.fields.addAll(fields);

    if (photoPath != null && photoPath.trim().isNotEmpty) {
      final file = File(photoPath);
      if (file.existsSync()) {
        final ext = photoPath.split('.').last.toLowerCase();
        final subType = (ext == 'png') ? 'png' : 'jpeg';
        request.files.add(await http.MultipartFile.fromPath(
          'photo',
          photoPath,
          contentType: MediaType('image', subType),
        ));
      }
    }

    if (kDebugMode) {
      print("========== [MULTIPART CHECK-IN REQUEST] ==========");
      print("Endpoint       : POST $endpoint");
      print("Headers        : $headers");
      print("Fields         : ${request.fields}");
      print("Files Count    : ${request.files.length}");
      print("===================================================");
    }

    try {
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
        return VisitCheckInResponse.fromJson(json);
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
    String code = json['code']?.toString() ?? 'SERVER_ERROR';
    String message = json['message']?.toString() ?? 'Request failed ($statusCode)';
    double? distanceM;
    double? allowedRadiusM;

    final data = json['data'];
    if (data is Map<String, dynamic>) {
      if (data.containsKey('distanceM')) {
        distanceM = (data['distanceM'] as num?)?.toDouble();
      }
      if (data.containsKey('allowedRadiusM')) {
        allowedRadiusM = (data['allowedRadiusM'] as num?)?.toDouble();
      }
    }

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

      return OrderSuppliersResponse.fromJson(json);
    } on DioException catch (e) {
      if (kDebugMode) {
        print("Error fetching order suppliers: ${e.message}");
      }
      String errMsg = 'Failed to load suppliers.';
      if (e.response?.data != null) {
        try {
          final resData = e.response!.data;
          final Map<String, dynamic> json = resData is String
              ? Map<String, dynamic>.from(jsonDecode(resData))
              : Map<String, dynamic>.from(resData);
          if (json.containsKey('message') && json['message']?.toString().isNotEmpty == true) {
            errMsg = json['message'].toString();
          }
        } catch (_) {}
      } else if (e.message != null && e.message!.isNotEmpty) {
        errMsg = e.message!;
      }

      return OrderSuppliersResponse(
        success: false,
        message: errMsg,
      );
    } catch (e) {
      return OrderSuppliersResponse(
        success: false,
        message: e.toString(),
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
