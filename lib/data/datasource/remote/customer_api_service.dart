import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import '../../models/customer_reference_data_response.dart';
import '../../models/customer_create_request.dart';
import '../../models/customer_create_response.dart';
import '../../models/customer_mobile_verification_models.dart';
import '../../models/customer_detail_response.dart';
import '../../../config/api_config.dart';
import '../../../core/utils/shared_prefs_manager.dart';

class CustomerApiService {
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

  Future<Map<String, String>> _getHeaders() async {
    final token = SharedPrefsManager.getToken();
    return {
      "Accept": "application/json",
      "Content-Type": "application/json",
      "X-Correlation-ID": generateUuidV4(),
      if (token != null) "Authorization": "Bearer $token",
    };
  }

  Future<SendMobileOtpResponse> sendMobileOtp(String mobile) async {
    final headers = await _getHeaders();
    final uri = Uri.parse("$baseUrl/api/v1/sfa/customers/mobile-verification/send");
    final body = jsonEncode(SendMobileOtpRequest(mobile: mobile).toJson());

    if (kDebugMode) {
      print("=== SEND MOBILE OTP REQUEST ===");
      print("URL: $uri");
      print("Request Body: $body");
      print("===============================");
    }

    final response = await http.post(uri, headers: headers, body: body);

    if (kDebugMode) {
      print("=== SEND MOBILE OTP RESPONSE ===");
      print("Status Code: ${response.statusCode}");
      print("Response Body: ${response.body}");
      print("================================");
    }

    if (response.statusCode == 200 || response.statusCode == 201) {
      return SendMobileOtpResponse.fromJson(jsonDecode(response.body));
    } else {
      throw CustomerApiException.fromResponse(response.statusCode, response.body);
    }
  }

  Future<VerifyMobileOtpResponse> verifyMobileOtp(String mobile, String otp) async {
    final headers = await _getHeaders();
    final uri = Uri.parse("$baseUrl/api/v1/sfa/customers/mobile-verification/verify");
    final body = jsonEncode(VerifyMobileOtpRequest(mobile: mobile, otp: otp).toJson());

    if (kDebugMode) {
      print("=== VERIFY MOBILE OTP REQUEST ===");
      print("URL: $uri");
      print("Request Body: $body");
      print("================================");
    }

    final response = await http.post(uri, headers: headers, body: body);

    if (kDebugMode) {
      print("=== VERIFY MOBILE OTP RESPONSE ===");
      print("Status Code: ${response.statusCode}");
      print("Response Body: ${response.body}");
      print("=================================");
    }

    if (response.statusCode == 200 || response.statusCode == 201) {
      return VerifyMobileOtpResponse.fromJson(jsonDecode(response.body));
    } else {
      throw CustomerApiException.fromResponse(response.statusCode, response.body);
    }
  }

  Future<CustomerReferenceDataResponse> getReferenceData() async {
    final headers = await _getHeaders();
    final uri = Uri.parse("$baseUrl/api/v1/sfa/customers/reference-data");

    if (kDebugMode) {
      final token = headers['Authorization'] ?? 'No Token';
      final maskedToken = token.length > 20
          ? '${token.substring(0, 15)}...${token.substring(token.length - 5)}'
          : token;
      print("=== GET REFERENCE DATA REQUEST ===");
      print("URL: $uri");
      print("Method: GET");
      print("Headers: {Accept: ${headers['Accept']}, Content-Type: ${headers['Content-Type']}, X-Correlation-ID: ${headers['X-Correlation-ID']}, Authorization: $maskedToken}");
      print("Request Body: None (GET request)");
      print("=================================");
    }

    final response = await http.get(uri, headers: headers);

    if (kDebugMode) {
      final corrId = response.headers['x-correlation-id'] ?? headers['X-Correlation-ID'];
      print("=== GET REFERENCE DATA RESPONSE ===");
      print("Status Code: ${response.statusCode}");
      print("Correlation ID: $corrId");
      print("Response Body: ${response.body}");
      print("==================================");
    }

    if (response.statusCode == 200) {
      return CustomerReferenceDataResponse.fromJson(jsonDecode(response.body));
    } else {
      throw Exception("Failed to load reference data: ${response.statusCode} - ${response.body}");
    }
  }

  /// GET /api/v1/sfa/customers/{customerUuid}
  Future<CustomerDetailResponse> getCustomerDetail(String customerUuid) async {
    final headers = await _getHeaders();
    final uri = Uri.parse("$baseUrl/api/v1/sfa/customers/$customerUuid");

    if (kDebugMode) {
      print("=== GET CUSTOMER DETAIL REQUEST ===");
      print("URL: $uri");
      print("Method: GET");
      print("===================================");
    }

    try {
      final response = await http.get(uri, headers: headers);

      if (kDebugMode) {
        print("=== GET CUSTOMER DETAIL RESPONSE ===");
        print("Status Code: ${response.statusCode}");
        print("Response Body: ${response.body}");
        print("====================================");
      }

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        return CustomerDetailResponse.fromJson(json);
      } else {
        return CustomerDetailResponse(
          success: false,
          message: "Failed to load customer details (${response.statusCode})",
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error fetching customer detail: $e");
      }
      return CustomerDetailResponse(
        success: false,
        message: e.toString(),
      );
    }
  }

  Future<CustomerCreateResponse> createCustomer(
    CustomerCreateRequest request, {
    String? shopImagePath,
    String? aadhaarPath,
    String? bankProofPath,
  }) async {
    final requestBody = jsonEncode(request.toJson());
    final idempotencyKey = (request.clientRequestId != null && request.clientRequestId!.isNotEmpty)
        ? request.clientRequestId!
        : generateUuidV4();

    if (kDebugMode) {
      print('============= CREATE CUSTOMER REQUEST (SANITIZED) =============');
      print('Shop Name: ${request.shopName}, Contact: ${request.contactPerson}, Mobile: ${request.mobile}');
      print('Idempotency-Key: $idempotencyKey');
      print('===============================================================');
    }
    
    final hasFiles = (shopImagePath != null && shopImagePath.isNotEmpty) ||
        (aadhaarPath != null && aadhaarPath.isNotEmpty) ||
        (bankProofPath != null && bankProofPath.isNotEmpty);

    http.Response response;

    if (hasFiles) {
      final uri = Uri.parse("$baseUrl/api/v1/sfa/customers/with-files");
      final multipartRequest = http.MultipartRequest('POST', uri);
      
      final headers = await _getHeaders();
      headers.remove("Content-Type"); // MultiPartRequest handles this
      headers["Idempotency-Key"] = idempotencyKey;
      multipartRequest.headers.addAll(headers);

      // 1. Add JSON data part
      multipartRequest.files.add(http.MultipartFile.fromString(
        'data',
        requestBody,
        filename: 'request.json',
        contentType: MediaType('application', 'json', {'charset': 'utf-8'}),
      ));

      // 2. Add Shop Image
      if (shopImagePath != null && shopImagePath.isNotEmpty) {
        multipartRequest.files.add(await _createMultipartFile('shopImage', shopImagePath));
      }

      // 3. Add Aadhaar Image
      if (aadhaarPath != null && aadhaarPath.isNotEmpty) {
        multipartRequest.files.add(await _createMultipartFile('kyc-aadhaar', aadhaarPath));
      }

      // 4. Add Bank Proof Image
      if (bankProofPath != null && bankProofPath.isNotEmpty) {
        multipartRequest.files.add(await _createMultipartFile('bank-proof', bankProofPath));
      }

      final streamedResponse = await multipartRequest.send();
      response = await http.Response.fromStream(streamedResponse);
    } else {
      final uri = Uri.parse("$baseUrl/api/v1/sfa/customers");
      final headers = await _getHeaders();
      headers["Idempotency-Key"] = idempotencyKey;
      response = await http.post(uri, headers: headers, body: requestBody);
    }

    if (kDebugMode) {
      developer.log('CREATE CUSTOMER RESPONSE STATUS: ${response.statusCode}', name: 'CustomerApiService');
    }

    if (response.statusCode == 200 || response.statusCode == 201) {
      return CustomerCreateResponse.fromJson(jsonDecode(response.body));
    } else {
      throw CustomerApiException.fromResponse(response.statusCode, response.body);
    }
  }

  Future<http.MultipartFile> _createMultipartFile(String fieldName, String filePath) async {
    String ext = filePath.split('.').last.toLowerCase();
    String mediaType = 'application';
    String subType = 'octet-stream';
    if (ext == 'png') { 
      mediaType = 'image'; subType = 'png'; 
    } else if (ext == 'jpg' || ext == 'jpeg') { 
      mediaType = 'image'; subType = 'jpeg'; 
    } else if (ext == 'pdf') { 
      mediaType = 'application'; subType = 'pdf'; 
    }
    
    return await http.MultipartFile.fromPath(
      fieldName,
      filePath,
      contentType: MediaType(mediaType, subType),
    );
  }

  Future<String> uploadFile(String filePath, String kind) async {
    final uri = Uri.parse("$baseUrl/api/v1/sfa/customers/files?kind=$kind");
    final request = http.MultipartRequest('POST', uri);
    
    final headers = await _getHeaders();
    headers.remove("Content-Type");
    request.headers.addAll(headers);
    
    String ext = filePath.split('.').last.toLowerCase();
    String mediaType = 'application';
    String subType = 'octet-stream';
    if (ext == 'png') { 
      mediaType = 'image'; subType = 'png'; 
    } else if (ext == 'jpg' || ext == 'jpeg') { 
      mediaType = 'image'; subType = 'jpeg'; 
    } else if (ext == 'pdf') { 
      mediaType = 'application'; subType = 'pdf'; 
    }

    request.files.add(await http.MultipartFile.fromPath(
      'file', 
      filePath,
      contentType: MediaType(mediaType, subType),
    ));
    
    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);
    
    if (kDebugMode) {
      debugPrint('============= UPLOAD API RESPONSE BODY =============');
      debugPrint(response.body);
      debugPrint('====================================================');
    }
    
    developer.log('UPLOAD RESPONSE STATUS: ${response.statusCode}', name: 'CustomerApiService');
    developer.log('UPLOAD RESPONSE BODY: ${response.body}', name: 'CustomerApiService');
    
    if (response.statusCode == 200 || response.statusCode == 201) {
      final jsonResponse = jsonDecode(response.body);
      if (jsonResponse['success'] == true) {
        return jsonResponse['data']['fileRef'];
      } else {
        throw Exception("Upload failed: ${jsonResponse['message']}");
      }
    } else {
      throw Exception("Failed to upload file: ${response.statusCode} - ${response.body}");
    }
  }
}

class CustomerApiException implements Exception {
  final int statusCode;
  final String rawBody;
  final String message;
  final List<String> errors;

  CustomerApiException({
    required this.statusCode,
    required this.rawBody,
    required this.message,
    required this.errors,
  });

  factory CustomerApiException.fromResponse(int statusCode, String body) {
    String message = '';
    List<String> errorsList = [];

    try {
      final json = jsonDecode(body);
      if (json is Map) {
        if (json['message'] != null) {
          message = json['message'].toString();
        }
        
        if (json['errors'] != null) {
          if (json['errors'] is List) {
            errorsList = (json['errors'] as List)
                .map((e) => e.toString())
                .where((e) => e.isNotEmpty)
                .toList();
          } else if (json['errors'] is String) {
            errorsList = [json['errors'].toString()];
          }
        } else if (json['details'] != null) {
          if (json['details'] is List) {
            errorsList = (json['details'] as List)
                .map((e) => e.toString())
                .where((e) => e.isNotEmpty)
                .toList();
          } else if (json['details'] is String) {
            errorsList = [json['details'].toString()];
          }
        } else if (json['data'] != null && json['data'] is Map && json['data']['errors'] != null) {
          if (json['data']['errors'] is List) {
            errorsList = (json['data']['errors'] as List)
                .map((e) => e.toString())
                .where((e) => e.isNotEmpty)
                .toList();
          }
        }
      }
    } catch (_) {
      // Body is not JSON
    }

    if (message.isEmpty) {
      if (statusCode == 409) {
        message = 'Customer already exists';
      } else if (statusCode == 400) {
        message = 'Invalid input details or OTP';
      } else if (statusCode == 429) {
        message = 'Too many requests. Please try again later.';
      } else {
        message = 'Request failed ($statusCode)';
      }
    }

    if (errorsList.isEmpty) {
      if (statusCode == 409) {
        errorsList = ['Mobile number or email is already registered'];
      } else if (statusCode == 429) {
        errorsList = ['Maximum attempts exceeded. Please try again later.'];
      } else if (body.isNotEmpty && !body.startsWith('{')) {
        errorsList = [body];
      }
    }

    return CustomerApiException(
      statusCode: statusCode,
      rawBody: body,
      message: message,
      errors: errorsList,
    );
  }

  @override
  String toString() => '$message: ${errors.join(', ')}';
}
