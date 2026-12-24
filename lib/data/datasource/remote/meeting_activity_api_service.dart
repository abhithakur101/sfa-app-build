import 'dart:convert';
import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../../config/api_config.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/shared_prefs_manager.dart';
import '../../models/meeting_activity_models.dart';

class MeetingActivityApiService {
  String get baseUrl => ApiConfig.baseUrl;

  Future<Map<String, String>> _getHeaders() async {
    final token = SharedPrefsManager.getToken();
    return {
      "Accept": "application/json",
      "Content-Type": "application/json",
      if (token != null && token.isNotEmpty) "Authorization": "Bearer $token",
    };
  }

  void _log(String tag, String message) {
    if (kDebugMode) {
      developer.log(message, name: tag);
    }
  }

  /// 1. API 1 - Create Meeting Activity
  /// POST /api/v1/sfa/meeting-activities
  Future<MeetingActivityDetailResponse> createMeetingActivity(
      CreateMeetingRequest request) async {
    final uri = Uri.parse("$baseUrl/api/v1/sfa/meeting-activities");
    final headers = await _getHeaders();
    final jsonBody = jsonEncode(request.toJson());

    _log("CREATE_MEETING_REQ", "POST $uri\nPayload: $jsonBody");

    try {
      final response = await http.post(uri, headers: headers, body: jsonBody);
      _log("CREATE_MEETING_RESP", "Status: ${response.statusCode}, Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = jsonDecode(response.body);
        return MeetingActivityDetailResponse.fromJson(decoded);
      } else {
        if (response.statusCode == 403) {
          final userRoles = SharedPrefsManager.getRoles();
          _log("MEETING_403_PERM_ERROR", "User Role: $userRoles, Permission MEETING_ACTIVITY_CREATE required");
        }

        throw ApiException.fromResponse(
          response.statusCode,
          response.body,
          defaultTitle: 'Unable to Save Meeting',
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(
        statusCode: 0,
        message: 'Network error occurred while saving meeting: $e',
        title: 'Network Failure',
        errors: const [],
        rawBody: '',
      );
    }
  }

  /// 2. API 2 - Meeting Activity List
  /// GET /api/v1/sfa/meeting-activities?date=YYYY-MM-DD&page=0&size=20
  Future<MeetingActivityListResponse> getMeetingActivities({
    String? date,
    int page = 0,
    int size = 20,
  }) async {
    final queryParams = <String, String>{
      if (date != null && date.trim().isNotEmpty) 'date': date.trim(),
      'page': page.toString(),
      'size': size.clamp(1, 100).toString(),
    };

    final uri = Uri.parse("$baseUrl/api/v1/sfa/meeting-activities")
        .replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);

    final headers = await _getHeaders();
    _log("GET_MEETINGS_REQ", "GET $uri");

    try {
      final response = await http.get(uri, headers: headers);
      _log("GET_MEETINGS_RESP", "Status: ${response.statusCode}, Body: ${response.body}");

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        return MeetingActivityListResponse.fromJson(decoded);
      } else {
        if (response.statusCode == 403) {
          final userRoles = SharedPrefsManager.getRoles();
          _log("MEETING_403_PERM_ERROR", "User Role: $userRoles, Permission MEETING_ACTIVITY_VIEW required");
        }

        throw ApiException.fromResponse(
          response.statusCode,
          response.body,
          defaultTitle: 'Failed to load Meetings',
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(
        statusCode: 0,
        message: 'Network error occurred while fetching meeting activities: $e',
        title: 'Network Failure',
        errors: const [],
        rawBody: '',
      );
    }
  }

  /// 3. API 3 - Meeting Activity Detail
  /// GET /api/v1/sfa/meeting-activities/{id}
  Future<MeetingActivityDetailResponse> getMeetingActivityDetail(String id) async {
    final uri = Uri.parse("$baseUrl/api/v1/sfa/meeting-activities/$id");
    final headers = await _getHeaders();

    _log("GET_MEETING_DETAIL_REQ", "GET $uri");

    try {
      final response = await http.get(uri, headers: headers);
      _log("GET_MEETING_DETAIL_RESP", "Status: ${response.statusCode}, Body: ${response.body}");

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        return MeetingActivityDetailResponse.fromJson(decoded);
      } else {
        if (response.statusCode == 404) {
          throw ApiException(
            statusCode: 404,
            title: 'Meeting Not Found',
            message: 'The requested meeting activity record does not exist or has been removed.',
            errors: const [],
            rawBody: response.body,
          );
        }
        if (response.statusCode == 403) {
          final userRoles = SharedPrefsManager.getRoles();
          _log("MEETING_403_PERM_ERROR", "User Role: $userRoles, Permission MEETING_ACTIVITY_VIEW required");
        }

        throw ApiException.fromResponse(
          response.statusCode,
          response.body,
          defaultTitle: 'Failed to load Meeting Details',
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(
        statusCode: 0,
        message: 'Network error occurred while fetching meeting details: $e',
        title: 'Network Failure',
        errors: const [],
        rawBody: '',
      );
    }
  }
}
