int _toInt(dynamic val, [int defaultValue = 0]) {
  if (val == null) return defaultValue;
  if (val is int) return val;
  if (val is num) return val.toInt();
  if (val is String) return int.tryParse(val) ?? defaultValue;
  return defaultValue;
}

// ==========================================
// 1. CREATE MEETING REQUEST MODEL
// ==========================================

class CreateMeetingRequest {
  final String startTime; // Format: HH:mm
  final String endTime; // Format: HH:mm
  final String subject; // Max 150 chars
  final String? description; // Max 1000 chars
  final String mode; // OFFICE, ONLINE, OTHER

  CreateMeetingRequest({
    required this.startTime,
    required this.endTime,
    required this.subject,
    this.description,
    required this.mode,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = {
      'startTime': startTime,
      'endTime': endTime,
      'subject': subject,
      'mode': mode.toUpperCase(),
    };
    if (description != null && description!.trim().isNotEmpty) {
      map['description'] = description!.trim();
    }
    return map;
  }
}

// ==========================================
// 2. MEETING ACTIVITY ITEM MODEL
// ==========================================

class MeetingActivityItem {
  final String id;
  final String meetingDate; // YYYY-MM-DD
  final String startTime; // HH:mm
  final String endTime; // HH:mm
  final String subject;
  final String? description;
  final String mode; // OFFICE, ONLINE, OTHER
  final String modeLabel;
  final int? durationMinutes;
  final String? createdAt;
  final String? createdAtLocal;

  MeetingActivityItem({
    required this.id,
    required this.meetingDate,
    required this.startTime,
    required this.endTime,
    required this.subject,
    this.description,
    required this.mode,
    required this.modeLabel,
    this.durationMinutes,
    this.createdAt,
    this.createdAtLocal,
  });

  factory MeetingActivityItem.fromJson(Map<String, dynamic> json) {
    final rawMode = (json['mode'] ?? json['meetingMode'] ?? 'OFFICE').toString().toUpperCase();
    String label = 'Office';
    switch (rawMode) {
      case 'ONLINE':
        label = 'Online';
        break;
      case 'OTHER':
        label = 'Other';
        break;
      case 'OFFICE':
      default:
        label = 'Office';
        break;
    }

    int? duration;
    if (json['durationMinutes'] != null) {
      duration = _toInt(json['durationMinutes']);
    } else if (json['duration'] != null) {
      duration = _toInt(json['duration']);
    }

    return MeetingActivityItem(
      id: (json['id'] ?? json['uuid'] ?? json['meetingActivityUuid'] ?? '').toString(),
      meetingDate: (json['meetingDate'] ?? json['date'] ?? '').toString(),
      startTime: (json['startTime'] ?? '').toString(),
      endTime: (json['endTime'] ?? '').toString(),
      subject: (json['subject'] ?? json['title'] ?? '').toString(),
      description: json['description']?.toString() ?? json['remarks']?.toString(),
      mode: rawMode,
      modeLabel: label,
      durationMinutes: duration,
      createdAt: json['createdAt']?.toString() ?? json['createdOn']?.toString(),
      createdAtLocal: json['createdAtLocal']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'meetingDate': meetingDate,
        'startTime': startTime,
        'endTime': endTime,
        'subject': subject,
        'description': description,
        'mode': mode,
        'durationMinutes': durationMinutes,
        'createdAt': createdAt,
        'createdAtLocal': createdAtLocal,
      };
}

// ==========================================
// 3. MEETING ACTIVITY LIST RESPONSE MODEL
// ==========================================

class MeetingActivityListData {
  final List<MeetingActivityItem> content;
  final int page;
  final int size;
  final int totalElements;
  final int totalPages;
  final bool last;

  MeetingActivityListData({
    required this.content,
    required this.page,
    required this.size,
    required this.totalElements,
    required this.totalPages,
    required this.last,
  });

  factory MeetingActivityListData.fromJson(Map<String, dynamic> json) {
    List<MeetingActivityItem> list = [];
    if (json['content'] is List) {
      list = (json['content'] as List)
          .map((item) => MeetingActivityItem.fromJson(item as Map<String, dynamic>))
          .toList();
    } else if (json['items'] is List) {
      list = (json['items'] as List)
          .map((item) => MeetingActivityItem.fromJson(item as Map<String, dynamic>))
          .toList();
    }

    final p = _toInt(json['page'] ?? json['number']);
    final s = _toInt(json['size'], 20);
    final totalE = _toInt(json['totalElements'], list.length);
    final totalP = _toInt(json['totalPages'], 1);
    final isLast = json['last'] == true || (p >= totalP - 1);

    return MeetingActivityListData(
      content: list,
      page: p,
      size: s,
      totalElements: totalE,
      totalPages: totalP,
      last: isLast,
    );
  }
}

class MeetingActivityListResponse {
  final bool success;
  final String code;
  final String message;
  final MeetingActivityListData? data;

  MeetingActivityListResponse({
    required this.success,
    required this.code,
    required this.message,
    this.data,
  });

  factory MeetingActivityListResponse.fromJson(Map<String, dynamic> json) {
    MeetingActivityListData? listData;
    if (json['data'] != null) {
      if (json['data'] is Map<String, dynamic>) {
        listData = MeetingActivityListData.fromJson(json['data']);
      } else if (json['data'] is List) {
        listData = MeetingActivityListData.fromJson({'content': json['data']});
      }
    }

    return MeetingActivityListResponse(
      success: json['success'] == true || json['status'] == 200 || json['status'] == 'SUCCESS',
      code: (json['code'] ?? json['status'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      data: listData,
    );
  }
}

// ==========================================
// 4. MEETING ACTIVITY DETAIL RESPONSE MODEL
// ==========================================

class MeetingActivityDetailResponse {
  final bool success;
  final String code;
  final String message;
  final MeetingActivityItem? data;

  MeetingActivityDetailResponse({
    required this.success,
    required this.code,
    required this.message,
    this.data,
  });

  factory MeetingActivityDetailResponse.fromJson(Map<String, dynamic> json) {
    MeetingActivityItem? item;
    if (json['data'] != null && json['data'] is Map<String, dynamic>) {
      item = MeetingActivityItem.fromJson(json['data']);
    }

    return MeetingActivityDetailResponse(
      success: json['success'] == true || json['status'] == 200 || json['status'] == 'SUCCESS',
      code: (json['code'] ?? json['status'] ?? '').toString(),
      message: (json['message'] ?? '').toString(),
      data: item,
    );
  }
}
