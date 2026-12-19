import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../../../config/api_config.dart';
import '../../../core/utils/shared_prefs_manager.dart';
import '../../models/expense_models.dart';

class ExpenseApiException implements Exception {
  final int statusCode;
  final String? code;
  final String message;
  final dynamic details;

  ExpenseApiException({
    required this.statusCode,
    this.code,
    required this.message,
    this.details,
  });

  factory ExpenseApiException.fromResponse(int statusCode, String body) {
    String message = '';
    String? code;
    dynamic details;

    try {
      final json = jsonDecode(body);
      if (json is Map) {
        if (json['code'] != null) {
          code = json['code'].toString();
        }
        if (json['details'] != null) {
          details = json['details'];
        } else if (json['errors'] != null) {
          details = json['errors'];
        }

        if (json['message'] != null && json['message'].toString().isNotEmpty) {
          message = json['message'].toString();
        } else if (json['error'] != null && json['error'].toString().isNotEmpty) {
          message = json['error'].toString();
        }

        if (json['errors'] is List && (json['errors'] as List).isNotEmpty) {
          final errList = (json['errors'] as List).map((e) => e.toString()).toList();
          message = errList.join('\n');
        }
      }
    } catch (_) {
      // Body is not JSON
    }

    // Known business codes always get a friendly message, regardless of the
    // raw server text.
    if (code == 'EXPENSE_PLAN_ALREADY_CLAIMED') {
      message = 'A claim already exists for this plan. Please choose another plan.';
    } else if (code == 'EXPENSE_PLAN_NOT_ELIGIBLE') {
      message =
          'This plan is not eligible for a claim. A plan must be approved and within 7 days of trip end.';
    }

    if (message.isEmpty) {
      switch (statusCode) {
        case 400:
          message = 'Invalid request parameters or expense details.';
          break;
        case 403:
          message = 'You do not have permission to perform this action.';
          break;
        case 409:
          if (code == 'EXPENSE_PLAN_ALREADY_CLAIMED') {
            message = 'The selected plan already has an active claim.';
          } else if (code == 'IDEMPOTENCY_KEY_REUSED') {
            message = 'Duplicate submission detected. Please check existing claims.';
          } else {
            message = 'Conflict occurred or claim already processed.';
          }
          break;
        case 422:
          if (code == 'EXPENSE_PLAN_NOT_ELIGIBLE') {
            message = 'The selected plan is no longer eligible for claiming.';
          } else {
            message = 'Validation failed or document missing.';
          }
          break;
        default:
          message = 'Request failed with status code $statusCode';
      }
    }

    return ExpenseApiException(
      statusCode: statusCode,
      code: code,
      message: message,
      details: details,
    );
  }

  @override
  String toString() => message;
}

class ExpenseApiService {
  String get baseUrl => ApiConfig.baseUrl;

  String generateUuidV4() {
    final random = Random();
    String hexString(int length) {
      final buffer = StringBuffer();
      for (int i = 0; i < length; i++) {
        buffer.write(random.nextInt(16).toRadixString(16));
      }
      return buffer.toString();
    }
    return '${hexString(8)}-${hexString(4)}-4${hexString(3)}-a${hexString(3)}-${hexString(12)}';
  }

  Future<Map<String, String>> _getHeaders({String? idempotencyKey}) async {
    final token = SharedPrefsManager.getToken();
    return {
      "Accept": "application/json",
      "Content-Type": "application/json",
      if (token != null && token.isNotEmpty) "Authorization": "Bearer $token",
      if (idempotencyKey != null && idempotencyKey.isNotEmpty)
        "Idempotency-Key": idempotencyKey,
    };
  }

  void _logInChunks(String text) {
    const int chunkSize = 800;
    final lines = text.split('\n');
    for (final line in lines) {
      if (line.length <= chunkSize) {
        debugPrint(line);
      } else {
        for (int i = 0; i < line.length; i += chunkSize) {
          final end = (i + chunkSize < line.length) ? i + chunkSize : line.length;
          debugPrint(line.substring(i, end));
        }
      }
    }
  }

  void _logApiCall({
    required String method,
    required String url,
    required Map<String, String> headers,
    required Object? requestBody,
    required DateTime startTime,
    required http.Response? response,
    required Object? error,
  }) {
    if (!kDebugMode) return;

    final endTime = DateTime.now();
    final executionTimeMs = endTime.difference(startTime).inMilliseconds;

    final maskedHeaders = Map<String, String>.from(headers);
    if (maskedHeaders.containsKey('Authorization')) {
      final auth = maskedHeaders['Authorization']!;
      if (auth.length > 15) {
        maskedHeaders['Authorization'] = '${auth.substring(0, 12)}...[MASKED]';
      } else {
        maskedHeaders['Authorization'] = 'Bearer [MASKED]';
      }
    }

    String prettyReqBody = 'N/A';
    if (requestBody != null) {
      if (requestBody is String) {
        try {
          final parsed = jsonDecode(requestBody);
          prettyReqBody = const JsonEncoder.withIndent('  ').convert(parsed);
        } catch (_) {
          prettyReqBody = requestBody;
        }
      } else {
        try {
          prettyReqBody = const JsonEncoder.withIndent('  ').convert(requestBody);
        } catch (_) {
          prettyReqBody = jsonEncode(requestBody);
        }
      }
    }

    String prettyRespBody = response?.body ?? 'N/A';
    if (response != null && response.body.isNotEmpty) {
      try {
        final parsedResp = jsonDecode(response.body);
        prettyRespBody = const JsonEncoder.withIndent('  ').convert(parsedResp);
      } catch (_) {
        prettyRespBody = response.body;
      }
    }

    final StringBuffer buffer = StringBuffer();
    buffer.writeln("\n==================================================");
    buffer.writeln(">>> [EXPENSE API REQUEST & RESPONSE]");
    buffer.writeln("Method            : $method");
    buffer.writeln("Complete API URL  : $url");
    buffer.writeln("Timestamp         : ${startTime.toIso8601String()}");
    buffer.writeln("Request Headers   : ${jsonEncode(maskedHeaders)}");
    buffer.writeln("Request Body      :\n$prettyReqBody");
    buffer.writeln("--------------------------------------------------");

    if (response != null) {
      buffer.writeln("<<< [EXPENSE API RESPONSE]");
      buffer.writeln("HTTP Status Code  : ${response.statusCode}");
      buffer.writeln("Execution Time    : ${executionTimeMs}ms");
      buffer.writeln("Complete Body     :\n$prettyRespBody");
    }

    if (error != null) {
      buffer.writeln("!!! [EXPENSE API ERROR]");
      buffer.writeln("Error Details     : $error");
      buffer.writeln("Execution Time    : ${executionTimeMs}ms");
    }

    buffer.writeln("==================================================\n");
    _logInChunks(buffer.toString());
  }

  // A0. GET /api/v1/sfa/expense-claims/eligible-plans
  Future<List<EligiblePlanModel>> getEligiblePlans() async {
    final startTime = DateTime.now();
    final url = "$baseUrl/api/v1/sfa/expense-claims/eligible-plans";
    final headers = await _getHeaders();

    http.Response? response;
    try {
      response = await http.get(Uri.parse(url), headers: headers);
      _logApiCall(
        method: "GET",
        url: url,
        headers: headers,
        requestBody: null,
        startTime: startTime,
        response: response,
        error: null,
      );

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          return EligiblePlansResponse.fromJson(decoded).data;
        } else if (decoded is List) {
          return decoded.map((e) => EligiblePlanModel.fromJson(e)).toList();
        }
        return [];
      } else {
        throw ExpenseApiException.fromResponse(response.statusCode, response.body);
      }
    } catch (e) {
      if (response == null) {
        _logApiCall(
          method: "GET",
          url: url,
          headers: headers,
          requestBody: null,
          startTime: startTime,
          response: null,
          error: e,
        );
      }
      rethrow;
    }
  }

  // A. GET /expense-form-options
  Future<ExpenseFormOptionsResponse> getExpenseFormOptions() async {
    final startTime = DateTime.now();
    final url = "$baseUrl/api/v1/sfa/expense-form-options";
    final headers = await _getHeaders();

    http.Response? response;
    try {
      response = await http.get(Uri.parse(url), headers: headers);
      _logApiCall(
        method: "GET",
        url: url,
        headers: headers,
        requestBody: null,
        startTime: startTime,
        response: response,
        error: null,
      );

      if (response.statusCode == 200) {
        return ExpenseFormOptionsResponse.fromJson(jsonDecode(response.body));
      } else {
        throw ExpenseApiException.fromResponse(response.statusCode, response.body);
      }
    } catch (e) {
      if (response == null) {
        _logApiCall(
          method: "GET",
          url: url,
          headers: headers,
          requestBody: null,
          startTime: startTime,
          response: null,
          error: e,
        );
      }
      rethrow;
    }
  }

  // B. GET /expense-categories
  Future<ExpenseCategoriesResponse> getExpenseCategories() async {
    final startTime = DateTime.now();
    final url = "$baseUrl/api/v1/sfa/expense-categories";
    final headers = await _getHeaders();

    http.Response? response;
    try {
      response = await http.get(Uri.parse(url), headers: headers);
      _logApiCall(
        method: "GET",
        url: url,
        headers: headers,
        requestBody: null,
        startTime: startTime,
        response: response,
        error: null,
      );

      if (response.statusCode == 200) {
        return ExpenseCategoriesResponse.fromJson(jsonDecode(response.body));
      } else {
        throw ExpenseApiException.fromResponse(response.statusCode, response.body);
      }
    } catch (e) {
      if (response == null) {
        _logApiCall(
          method: "GET",
          url: url,
          headers: headers,
          requestBody: null,
          startTime: startTime,
          response: null,
          error: e,
        );
      }
      rethrow;
    }
  }

  // C. GET /expense-limits/applicable
  Future<ExpenseLimitsResponse> getExpenseLimits() async {
    final startTime = DateTime.now();
    final url = "$baseUrl/api/v1/sfa/expense-limits/applicable";
    final headers = await _getHeaders();

    http.Response? response;
    try {
      response = await http.get(Uri.parse(url), headers: headers);
      _logApiCall(
        method: "GET",
        url: url,
        headers: headers,
        requestBody: null,
        startTime: startTime,
        response: response,
        error: null,
      );

      if (response.statusCode == 200) {
        return ExpenseLimitsResponse.fromJson(jsonDecode(response.body));
      } else {
        throw ExpenseApiException.fromResponse(response.statusCode, response.body);
      }
    } catch (e) {
      if (response == null) {
        _logApiCall(
          method: "GET",
          url: url,
          headers: headers,
          requestBody: null,
          startTime: startTime,
          response: null,
          error: e,
        );
      }
      rethrow;
    }
  }

  // D. GET /expense-claims
  Future<ExpenseClaimListResponse> getExpenseClaims({
    required String claimType, // LOCAL, OUTSTATION
    String? statusGroup, // PENDING, APPROVED, REJECTED, CANCELLED
    String? q,
    String? fromDate,
    String? toDate,
    int page = 0,
    int size = 20,
  }) async {
    final startTime = DateTime.now();
    final queryParams = <String, String>{
      'claimType': claimType,
      if (statusGroup != null && statusGroup.isNotEmpty && statusGroup.toUpperCase() != 'ALL')
        'statusGroup': statusGroup.toUpperCase(),
      if (q != null && q.trim().isNotEmpty) 'q': q.trim(),
      if (fromDate != null && fromDate.isNotEmpty) 'fromDate': fromDate,
      if (toDate != null && toDate.isNotEmpty) 'toDate': toDate,
      'page': page.toString(),
      'size': size.toString(),
    };

    final uri = Uri.parse("$baseUrl/api/v1/sfa/expense-claims")
        .replace(queryParameters: queryParams);
    final headers = await _getHeaders();

    http.Response? response;
    try {
      response = await http.get(uri, headers: headers);
      _logApiCall(
        method: "GET",
        url: uri.toString(),
        headers: headers,
        requestBody: null,
        startTime: startTime,
        response: response,
        error: null,
      );

      if (response.statusCode == 200) {
        return ExpenseClaimListResponse.fromJson(jsonDecode(response.body));
      } else {
        throw ExpenseApiException.fromResponse(response.statusCode, response.body);
      }
    } catch (e) {
      if (response == null) {
        _logApiCall(
          method: "GET",
          url: uri.toString(),
          headers: headers,
          requestBody: null,
          startTime: startTime,
          response: null,
          error: e,
        );
      }
      rethrow;
    }
  }

  // E. GET /expense-claims/{claimUuid}
  Future<ExpenseClaimDetailResponse> getExpenseClaimDetail(String claimUuid) async {
    final startTime = DateTime.now();
    final url = "$baseUrl/api/v1/sfa/expense-claims/$claimUuid";
    final headers = await _getHeaders();

    http.Response? response;
    try {
      response = await http.get(Uri.parse(url), headers: headers);
      _logApiCall(
        method: "GET",
        url: url,
        headers: headers,
        requestBody: null,
        startTime: startTime,
        response: response,
        error: null,
      );

      if (response.statusCode == 200) {
        return ExpenseClaimDetailResponse.fromJson(jsonDecode(response.body));
      } else {
        throw ExpenseApiException.fromResponse(response.statusCode, response.body);
      }
    } catch (e) {
      if (response == null) {
        _logApiCall(
          method: "GET",
          url: url,
          headers: headers,
          requestBody: null,
          startTime: startTime,
          response: null,
          error: e,
        );
      }
      rethrow;
    }
  }

  // F. POST /expense-claims (Multipart)
  Future<ExpenseClaimDetailResponse> createExpenseClaim(
    ExpenseClaimCreateRequest request,
    List<String> filePaths, {
    String? idempotencyKey,
  }) async {
    final startTime = DateTime.now();
    final url = "$baseUrl/api/v1/sfa/expense-claims";
    final key = idempotencyKey ?? generateUuidV4();
    final headers = await _getHeaders(idempotencyKey: key);
    headers.remove("Content-Type"); // MultipartRequest sets boundary

    final claimJson = jsonEncode(request.toJson());

    http.Response? response;
    try {
      final multipartRequest = http.MultipartRequest('POST', Uri.parse(url));
      multipartRequest.headers.addAll(headers);

      // Part 1: claim JSON
      multipartRequest.files.add(http.MultipartFile.fromString(
        'claim',
        claimJson,
        contentType: MediaType('application', 'json', {'charset': 'utf-8'}),
      ));

      // Part 2: files
      for (final filePath in filePaths) {
        if (filePath.isNotEmpty) {
          multipartRequest.files.add(await _createMultipartFile('files', filePath));
        }
      }

      final streamedResponse = await multipartRequest.send();
      response = await http.Response.fromStream(streamedResponse);

      _logApiCall(
        method: "POST (MULTIPART)",
        url: url,
        headers: headers,
        requestBody: claimJson,
        startTime: startTime,
        response: response,
        error: null,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return ExpenseClaimDetailResponse.fromJson(jsonDecode(response.body));
      } else {
        throw ExpenseApiException.fromResponse(response.statusCode, response.body);
      }
    } catch (e) {
      if (response == null) {
        _logApiCall(
          method: "POST (MULTIPART)",
          url: url,
          headers: headers,
          requestBody: claimJson,
          startTime: startTime,
          response: null,
          error: e,
        );
      }
      rethrow;
    }
  }

  // H. POST /expense-claims/{claimUuid}/cancel
  Future<void> cancelExpenseClaim(String claimUuid, {String? remarks}) async {
    final startTime = DateTime.now();
    final url = "$baseUrl/api/v1/sfa/expense-claims/$claimUuid/cancel";
    final headers = await _getHeaders();
    final body = jsonEncode({
      if (remarks != null && remarks.trim().isNotEmpty) 'remarks': remarks.trim(),
    });

    http.Response? response;
    try {
      response = await http.post(
        Uri.parse(url),
        headers: headers,
        body: body,
      );

      _logApiCall(
        method: "POST",
        url: url,
        headers: headers,
        requestBody: body,
        startTime: startTime,
        response: response,
        error: null,
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        return;
      } else {
        throw ExpenseApiException.fromResponse(response.statusCode, response.body);
      }
    } catch (e) {
      if (response == null) {
        _logApiCall(
          method: "POST",
          url: url,
          headers: headers,
          requestBody: body,
          startTime: startTime,
          response: null,
          error: e,
        );
      }
      rethrow;
    }
  }

  // I. POST /expense-claims/{claimUuid}/resubmit (Multipart)
  Future<ExpenseClaimDetailResponse> resubmitExpenseClaim(
    String claimUuid,
    ExpenseClaimCreateRequest request,
    List<String> newFilePaths, {
    String? idempotencyKey,
  }) async {
    final startTime = DateTime.now();
    final url = "$baseUrl/api/v1/sfa/expense-claims/$claimUuid/resubmit";
    final key = idempotencyKey ?? generateUuidV4();
    final headers = await _getHeaders(idempotencyKey: key);
    headers.remove("Content-Type");

    final claimJson = jsonEncode(request.toJson());

    http.Response? response;
    try {
      final multipartRequest = http.MultipartRequest('POST', Uri.parse(url));
      multipartRequest.headers.addAll(headers);

      // Part 1: claim JSON
      multipartRequest.files.add(http.MultipartFile.fromString(
        'claim',
        claimJson,
        contentType: MediaType('application', 'json', {'charset': 'utf-8'}),
      ));

      // Part 2: files
      for (final filePath in newFilePaths) {
        if (filePath.isNotEmpty) {
          multipartRequest.files.add(await _createMultipartFile('files', filePath));
        }
      }

      final streamedResponse = await multipartRequest.send();
      response = await http.Response.fromStream(streamedResponse);

      _logApiCall(
        method: "POST (RESUBMIT MULTIPART)",
        url: url,
        headers: headers,
        requestBody: claimJson,
        startTime: startTime,
        response: response,
        error: null,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return ExpenseClaimDetailResponse.fromJson(jsonDecode(response.body));
      } else {
        throw ExpenseApiException.fromResponse(response.statusCode, response.body);
      }
    } catch (e) {
      if (response == null) {
        _logApiCall(
          method: "POST (RESUBMIT MULTIPART)",
          url: url,
          headers: headers,
          requestBody: claimJson,
          startTime: startTime,
          response: null,
          error: e,
        );
      }
      rethrow;
    }
  }

  // J1. POST /expense-claims/{claimUuid}/documents
  Future<void> uploadClaimDocuments(String claimUuid, List<String> filePaths) async {
    final startTime = DateTime.now();
    final url = "$baseUrl/api/v1/sfa/expense-claims/$claimUuid/documents";
    final headers = await _getHeaders();
    headers.remove("Content-Type");

    http.Response? response;
    try {
      final multipartRequest = http.MultipartRequest('POST', Uri.parse(url));
      multipartRequest.headers.addAll(headers);

      for (final filePath in filePaths) {
        if (filePath.isNotEmpty) {
          multipartRequest.files.add(await _createMultipartFile('files', filePath));
        }
      }

      final streamedResponse = await multipartRequest.send();
      response = await http.Response.fromStream(streamedResponse);

      _logApiCall(
        method: "POST (UPLOAD DOCS)",
        url: url,
        headers: headers,
        requestBody: "File count: ${filePaths.length}",
        startTime: startTime,
        response: response,
        error: null,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return;
      } else {
        throw ExpenseApiException.fromResponse(response.statusCode, response.body);
      }
    } catch (e) {
      if (response == null) {
        _logApiCall(
          method: "POST (UPLOAD DOCS)",
          url: url,
          headers: headers,
          requestBody: "File count: ${filePaths.length}",
          startTime: startTime,
          response: null,
          error: e,
        );
      }
      rethrow;
    }
  }

  // J2. DELETE /expense-claims/{claimUuid}/documents/{documentUuid}
  Future<void> deleteClaimDocument(String claimUuid, String documentUuid) async {
    final startTime = DateTime.now();
    final url = "$baseUrl/api/v1/sfa/expense-claims/$claimUuid/documents/$documentUuid";
    final headers = await _getHeaders();

    http.Response? response;
    try {
      response = await http.delete(Uri.parse(url), headers: headers);
      _logApiCall(
        method: "DELETE",
        url: url,
        headers: headers,
        requestBody: null,
        startTime: startTime,
        response: response,
        error: null,
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        return;
      } else {
        throw ExpenseApiException.fromResponse(response.statusCode, response.body);
      }
    } catch (e) {
      if (response == null) {
        _logApiCall(
          method: "DELETE",
          url: url,
          headers: headers,
          requestBody: null,
          startTime: startTime,
          response: null,
          error: e,
        );
      }
      rethrow;
    }
  }

  // J3. GET /expense-claims/{claimUuid}/documents/{documentUuid}/file
  Future<Uint8List> downloadDocumentFile(String claimUuid, String documentUuid) async {
    final startTime = DateTime.now();
    final url = "$baseUrl/api/v1/sfa/expense-claims/$claimUuid/documents/$documentUuid/file";
    final token = SharedPrefsManager.getToken();
    final headers = <String, String>{
      if (token != null && token.isNotEmpty) "Authorization": "Bearer $token",
    };

    http.Response? response;
    try {
      response = await http.get(Uri.parse(url), headers: headers);
      _logApiCall(
        method: "GET (DOWNLOAD FILE)",
        url: url,
        headers: headers,
        requestBody: null,
        startTime: startTime,
        response: response,
        error: null,
      );

      if (response.statusCode == 200) {
        return response.bodyBytes;
      } else {
        throw ExpenseApiException.fromResponse(response.statusCode, response.body);
      }
    } catch (e) {
      if (response == null) {
        _logApiCall(
          method: "GET (DOWNLOAD FILE)",
          url: url,
          headers: headers,
          requestBody: null,
          startTime: startTime,
          response: null,
          error: e,
        );
      }
      rethrow;
    }
  }

  Future<http.MultipartFile> _createMultipartFile(String fieldName, String filePath) async {
    String ext = filePath.split('.').last.toLowerCase();
    String mediaType = 'application';
    String subType = 'octet-stream';

    if (ext == 'png') {
      mediaType = 'image';
      subType = 'png';
    } else if (ext == 'jpg' || ext == 'jpeg') {
      mediaType = 'image';
      subType = 'jpeg';
    } else if (ext == 'pdf') {
      mediaType = 'application';
      subType = 'pdf';
    }

    return await http.MultipartFile.fromPath(
      fieldName,
      filePath,
      contentType: MediaType(mediaType, subType),
    );
  }
}
