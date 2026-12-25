import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../models/login_request.dart';
import '../../models/login_response.dart';
import '../../models/forgot_password_request.dart';
import '../../models/forgot_password_response.dart';
import '../../models/sfa_otp_models.dart';
import 'package:flutter_practice_sr_level/data/models/employee_profile_model.dart';
import '../../../config/api_config.dart';
import '../../../core/utils/shared_prefs_manager.dart';

class AuthApiService {
  String get baseUrl => ApiConfig.baseUrl;

  void _logApiCall({
    required String method,
    required String url,
    required Map<String, String> headers,
    required Object? requestBody,
    required String? identifier,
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

    final StringBuffer buffer = StringBuffer();
    buffer.writeln("\n==================================================");
    buffer.writeln(">>> [DEBUG API REQUEST]");
    buffer.writeln("API Method        : $method");
    buffer.writeln("Complete API URL  : $url");
    buffer.writeln("Timestamp         : ${startTime.toIso8601String()}");
    if (identifier != null && identifier.isNotEmpty) {
      buffer.writeln("Mobile / Identifier: $identifier");
    }
    buffer.writeln("Request Headers   : ${jsonEncode(maskedHeaders)}");
    buffer.writeln("Request Body      : ${requestBody != null ? jsonEncode(requestBody) : 'N/A'}");
    buffer.writeln("--------------------------------------------------");

    if (response != null) {
      buffer.writeln("<<< [DEBUG API RESPONSE]");
      buffer.writeln("HTTP Status Code  : ${response.statusCode}");
      buffer.writeln("Execution Time    : ${executionTimeMs}ms");
      buffer.writeln("Response Body     : ${response.body}");

      try {
        final json = jsonDecode(response.body);
        if (json is Map<String, dynamic>) {
          buffer.writeln("Success Status    : ${json['success']}");
          buffer.writeln("Response Message  : ${json['message']}");
          if (json['code'] != null) {
            buffer.writeln("Response Code     : ${json['code']}");
          }
          if (json['data'] != null) {
            buffer.writeln("Response Data     : ${jsonEncode(json['data'])}");
          }
        }
      } catch (_) {
        // Response body might not be JSON
      }
    }

    if (error != null) {
      buffer.writeln("!!! [DEBUG API ERROR]");
      buffer.writeln("Error Details     : $error");
      buffer.writeln("Execution Time    : ${executionTimeMs}ms");
    }

    buffer.writeln("==================================================\n");
    debugPrint(buffer.toString());
  }

  Future<SendLoginOtpResponse> sendLoginOtp(SendLoginOtpRequest request) async {
    final startTime = DateTime.now();
    final url = "$baseUrl/api/v1/auth/sfa/login-otp/send";
    final headers = {"Content-Type": "application/json"};
    final body = request.toJson();

    http.Response? response;
    try {
      response = await http.post(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(body),
      );

      _logApiCall(
        method: "POST",
        url: url,
        headers: headers,
        requestBody: body,
        identifier: request.identifier,
        startTime: startTime,
        response: response,
        error: null,
      );

      if (response.statusCode == 200 ||
          response.statusCode == 401 ||
          response.statusCode == 400) {
        final sfaResponse = SendLoginOtpResponse.fromJson(
          jsonDecode(response.body),
        );
        if (sfaResponse.success && sfaResponse.code == "SUCCESS") {
          return sfaResponse;
        } else {
          throw Exception(
            sfaResponse.message.isNotEmpty
                ? sfaResponse.message
                : "Failed to send login OTP",
          );
        }
      } else {
        throw Exception("Network error: ${response.statusCode}");
      }
    } catch (e) {
      if (response == null) {
        _logApiCall(
          method: "POST",
          url: url,
          headers: headers,
          requestBody: body,
          identifier: request.identifier,
          startTime: startTime,
          response: null,
          error: e,
        );
      }
      rethrow;
    }
  }

  Future<LoginResponse> verifyLoginOtp(VerifyLoginOtpRequest request) async {
    final startTime = DateTime.now();
    final url = "$baseUrl/api/v1/auth/sfa/login-otp/verify";
    final headers = {"Content-Type": "application/json"};
    final body = request.toJson();

    http.Response? response;
    try {
      response = await http.post(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(body),
      );

      _logApiCall(
        method: "POST",
        url: url,
        headers: headers,
        requestBody: body,
        identifier: request.challengeId,
        startTime: startTime,
        response: response,
        error: null,
      );

      if (response.statusCode == 200 ||
          response.statusCode == 401 ||
          response.statusCode == 400) {
        final loginResponse = LoginResponse.fromJson(jsonDecode(response.body));
        if (loginResponse.success && loginResponse.code == "SUCCESS") {
          return loginResponse;
        } else {
          throw Exception(
            loginResponse.message.isNotEmpty
                ? loginResponse.message
                : "Failed to verify OTP",
          );
        }
      } else {
        throw Exception("Network error: ${response.statusCode}");
      }
    } catch (e) {
      if (response == null) {
        _logApiCall(
          method: "POST",
          url: url,
          headers: headers,
          requestBody: body,
          identifier: request.challengeId,
          startTime: startTime,
          response: null,
          error: e,
        );
      }
      rethrow;
    }
  }

  Future<LoginResponse> login(LoginRequest request) async {
    final startTime = DateTime.now();
    final url = "$baseUrl/api/v1/auth/login";
    final headers = {"Content-Type": "application/json"};
    final body = request.toJson();

    http.Response? response;
    try {
      response = await http.post(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(body),
      );

      _logApiCall(
        method: "POST",
        url: url,
        headers: headers,
        requestBody: {"username": request.username, "password": "[REDACTED]"},
        identifier: request.username,
        startTime: startTime,
        response: response,
        error: null,
      );

      if (response.statusCode == 200 ||
          response.statusCode == 401 ||
          response.statusCode == 400) {
        final loginResponse = LoginResponse.fromJson(jsonDecode(response.body));
        if (loginResponse.success && loginResponse.code == "SUCCESS") {
          return loginResponse;
        } else {
          throw Exception(
            loginResponse.message.isNotEmpty
                ? loginResponse.message
                : "Failed to login",
          );
        }
      } else {
        throw Exception("Network error: ${response.statusCode}");
      }
    } catch (e) {
      if (response == null) {
        _logApiCall(
          method: "POST",
          url: url,
          headers: headers,
          requestBody: {"username": request.username, "password": "[REDACTED]"},
          identifier: request.username,
          startTime: startTime,
          response: null,
          error: e,
        );
      }
      rethrow;
    }
  }

  Future<ForgotPasswordResponse> forgotPasswordSendOtp(
    ForgotPasswordRequest request,
  ) async {
    final startTime = DateTime.now();
    final url = "$baseUrl/api/v1/auth/forgot-password/send-otp";
    final headers = {"Content-Type": "application/json"};
    final body = request.toJson();

    http.Response? response;
    try {
      response = await http.post(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(body),
      );

      _logApiCall(
        method: "POST",
        url: url,
        headers: headers,
        requestBody: body,
        identifier: request.identifier,
        startTime: startTime,
        response: response,
        error: null,
      );

      if (response.statusCode == 200 ||
          response.statusCode == 401 ||
          response.statusCode == 400) {
        final forgotResponse = ForgotPasswordResponse.fromJson(
          jsonDecode(response.body),
        );
        if (forgotResponse.success && forgotResponse.code == "SUCCESS") {
          return forgotResponse;
        } else {
          throw Exception(
            forgotResponse.message.isNotEmpty
                ? forgotResponse.message
                : "Failed to send OTP",
          );
        }
      } else {
        throw Exception("Network error: ${response.statusCode}");
      }
    } catch (e) {
      if (response == null) {
        _logApiCall(
          method: "POST",
          url: url,
          headers: headers,
          requestBody: body,
          identifier: request.identifier,
          startTime: startTime,
          response: null,
          error: e,
        );
      }
      rethrow;
    }
  }

  Future<VerifyOtpResponse> verifyForgotPasswordOtp(
    VerifyOtpRequest request,
  ) async {
    final startTime = DateTime.now();
    final url = "$baseUrl/api/v1/auth/forgot-password/verify-otp";
    final headers = {"Content-Type": "application/json"};
    final body = request.toJson();

    http.Response? response;
    try {
      response = await http.post(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(body),
      );

      _logApiCall(
        method: "POST",
        url: url,
        headers: headers,
        requestBody: body,
        identifier: request.identifier,
        startTime: startTime,
        response: response,
        error: null,
      );

      if (response.statusCode == 200 ||
          response.statusCode == 401 ||
          response.statusCode == 400) {
        final verifyResponse = VerifyOtpResponse.fromJson(
          jsonDecode(response.body),
        );
        if (verifyResponse.success && verifyResponse.code == "SUCCESS") {
          return verifyResponse;
        } else {
          throw Exception(
            verifyResponse.message.isNotEmpty
                ? verifyResponse.message
                : "Failed to verify OTP",
          );
        }
      } else {
        throw Exception("Network error: ${response.statusCode}");
      }
    } catch (e) {
      if (response == null) {
        _logApiCall(
          method: "POST",
          url: url,
          headers: headers,
          requestBody: body,
          identifier: request.identifier,
          startTime: startTime,
          response: null,
          error: e,
        );
      }
      rethrow;
    }
  }

  Future<ResetPasswordResponse> resetPassword(
    ResetPasswordRequest request,
  ) async {
    final startTime = DateTime.now();
    final url = "$baseUrl/api/v1/auth/forgot-password/reset-password";
    final headers = {"Content-Type": "application/json"};
    final body = request.toJson();

    http.Response? response;
    try {
      response = await http.post(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(body),
      );

      _logApiCall(
        method: "POST",
        url: url,
        headers: headers,
        requestBody: {"resetToken": "[REDACTED]", "newPassword": "[REDACTED]"},
        identifier: "ResetPasswordRequest",
        startTime: startTime,
        response: response,
        error: null,
      );

      if (response.statusCode == 200 ||
          response.statusCode == 401 ||
          response.statusCode == 400 ||
          response.statusCode == 422) {
        try {
          final resetResponse = ResetPasswordResponse.fromJson(
            jsonDecode(response.body),
          );
          if (resetResponse.success && resetResponse.code == "SUCCESS") {
            return resetResponse;
          } else if (resetResponse.message.isNotEmpty) {
            throw Exception(resetResponse.message);
          }
        } catch (e) {
          if (e is Exception && !e.toString().startsWith("Exception: FormatException")) {
            rethrow;
          }
        }
      }

      String serverMessage = "Failed to reset password (${response.statusCode})";
      try {
        final json = jsonDecode(response.body);
        if (json is Map && json['message'] != null && json['message'].toString().isNotEmpty) {
          serverMessage = json['message'].toString();
        }
      } catch (_) {}

      throw Exception(serverMessage);
    } catch (e) {
      if (response == null) {
        _logApiCall(
          method: "POST",
          url: url,
          headers: headers,
          requestBody: {"resetToken": "[REDACTED]", "newPassword": "[REDACTED]"},
          identifier: "ResetPasswordRequest",
          startTime: startTime,
          response: null,
          error: e,
        );
      }
      rethrow;
    }
  }

  Future<EmployeeProfileResponse> getAuthMe() async {
    final startTime = DateTime.now();
    final url = "$baseUrl/api/v1/auth/me";
    final token = SharedPrefsManager.getToken();
    final headers = <String, String>{
      "Accept": "application/json",
      if (token != null && token.isNotEmpty) "Authorization": "Bearer $token",
    };

    http.Response? response;
    try {
      response = await http.get(
        Uri.parse(url),
        headers: headers,
      );

      _logApiCall(
        method: "GET",
        url: url,
        headers: {
          "Accept": "application/json",
          "Authorization": token != null && token.isNotEmpty ? "Bearer [MASKED]" : "None",
        },
        requestBody: null,
        identifier: "GetAuthMe",
        startTime: startTime,
        response: response,
        error: null,
      );

      if (response.statusCode == 200 ||
          response.statusCode == 401 ||
          response.statusCode == 400) {
        final json = jsonDecode(response.body);
        if (json is Map<String, dynamic>) {
          final profileResponse = EmployeeProfileResponse.fromJson(json);
          return profileResponse;
        } else {
          throw Exception("Invalid profile response format");
        }
      } else {
        throw Exception("Network error: ${response.statusCode}");
      }
    } catch (e) {
      if (response == null) {
        _logApiCall(
          method: "GET",
          url: url,
          headers: headers,
          requestBody: null,
          identifier: "GetAuthMe",
          startTime: startTime,
          response: null,
          error: e,
        );
      }
      rethrow;
    }
  }

  Future<void> establishPassword(String newPassword) async {
    final startTime = DateTime.now();
    final url = "$baseUrl/api/v1/auth/establish-password";
    final token = SharedPrefsManager.getToken();
    final headers = <String, String>{
      "Content-Type": "application/json",
      "Accept": "application/json",
      if (token != null && token.isNotEmpty) "Authorization": "Bearer $token",
    };
    final body = {
      "newPassword": newPassword,
      "confirmPassword": newPassword,
    };

    http.Response? response;
    try {
      response = await http.post(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(body),
      );

      _logApiCall(
        method: "POST",
        url: url,
        headers: headers,
        requestBody: {"newPassword": "[REDACTED]", "confirmPassword": "[REDACTED]"},
        identifier: "EstablishPassword",
        startTime: startTime,
        response: response,
        error: null,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return;
      } else {
        final json = jsonDecode(response.body);
        final msg = json is Map && json['message'] != null
            ? json['message'].toString()
            : "Failed to establish password";
        throw Exception(msg);
      }
    } catch (e) {
      if (response == null) {
        _logApiCall(
          method: "POST",
          url: url,
          headers: headers,
          requestBody: {"newPassword": "[REDACTED]", "confirmPassword": "[REDACTED]"},
          identifier: "EstablishPassword",
          startTime: startTime,
          response: null,
          error: e,
        );
      }
      rethrow;
    }
  }

  Future<void> changePassword(String newPassword, {String? oldPassword}) async {
    final startTime = DateTime.now();
    final url = "$baseUrl/api/v1/auth/change-password";
    final token = SharedPrefsManager.getToken();
    final headers = <String, String>{
      "Content-Type": "application/json",
      "Accept": "application/json",
      if (token != null && token.isNotEmpty) "Authorization": "Bearer $token",
    };
    final body = {
      if (oldPassword != null && oldPassword.isNotEmpty) "oldPassword": oldPassword,
      "newPassword": newPassword,
      "confirmPassword": newPassword,
    };

    http.Response? response;
    try {
      response = await http.post(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(body),
      );

      _logApiCall(
        method: "POST",
        url: url,
        headers: headers,
        requestBody: {
          if (oldPassword != null) "oldPassword": "[REDACTED]",
          "newPassword": "[REDACTED]",
          "confirmPassword": "[REDACTED]"
        },
        identifier: "ChangePassword",
        startTime: startTime,
        response: response,
        error: null,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return;
      } else {
        final json = jsonDecode(response.body);
        final msg = json is Map && json['message'] != null
            ? json['message'].toString()
            : "Failed to change password";
        throw Exception(msg);
      }
    } catch (e) {
      if (response == null) {
        _logApiCall(
          method: "POST",
          url: url,
          headers: headers,
          requestBody: {
            if (oldPassword != null) "oldPassword": "[REDACTED]",
            "newPassword": "[REDACTED]",
            "confirmPassword": "[REDACTED]"
          },
          identifier: "ChangePassword",
          startTime: startTime,
          response: null,
          error: e,
        );
      }
      rethrow;
    }
  }
}
