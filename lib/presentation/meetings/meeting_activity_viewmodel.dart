import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../core/network/api_exception.dart';
import '../../core/utils/shared_prefs_manager.dart';
import '../../data/datasource/remote/attendance_api_service.dart';

import '../../data/models/meeting_activity_models.dart';
import '../../data/repositories/meeting_activity_repository_impl.dart';
import '../../domain/repositories/meeting_activity_repository.dart';

class MeetingActivityViewModel extends GetxController {
  final MeetingActivityRepository _repository;
  final AttendanceApiService _attendanceApiService;

  MeetingActivityViewModel({
    MeetingActivityRepository? repository,
    AttendanceApiService? attendanceApiService,
  })  : _repository = repository ?? MeetingActivityRepositoryImpl(),
        _attendanceApiService = attendanceApiService ?? AttendanceApiService();

  // --- 1. Meeting Listing State ---
  final isLoadingList = false.obs;
  final isLoadingMoreList = false.obs;
  final meetingList = <MeetingActivityItem>[].obs;
  final selectedDateFilter = Rxn<DateTime>();
  final selectedDateStr = ''.obs;
  final currentPage = 0.obs;
  final totalPages = 1.obs;
  final hasMore = true.obs;
  final pageSize = 20;
  final listError = ''.obs;

  // --- 2. Attendance Verification State ---
  final isCheckingAttendance = false.obs;
  final attendanceStatusStr = 'UNKNOWN'.obs;
  final checkInTimeStr = ''.obs;
  final checkInDateTime = Rxn<DateTime>();
  final canCreateMeeting = false.obs;
  final attendanceWarningMessage = ''.obs;

  // --- 3. Create Meeting Form State ---
  final todayDateStr = DateFormat('yyyy-MM-dd').format(DateTime.now()).obs;
  late final Rx<TimeOfDay> startTime;
  late final Rx<TimeOfDay> endTime;
  final subject = ''.obs;
  final description = ''.obs;
  final selectedMode = 'OFFICE'.obs; // OFFICE, ONLINE, OTHER
  final isSaving = false.obs;
  final formValidationError = ''.obs;

  // --- 4. Read-Only Detail State ---
  final isLoadingDetail = false.obs;
  final selectedDetail = Rxn<MeetingActivityItem>();
  final detailError = ''.obs;

  @override
  void onInit() {
    super.onInit();
    final now = DateTime.now();
    final end = TimeOfDay(hour: now.hour, minute: now.minute);
    final startDateTime = now.subtract(const Duration(minutes: 30));
    final start = TimeOfDay(hour: startDateTime.hour, minute: startDateTime.minute);

    startTime = start.obs;
    endTime = end.obs;

    checkTodayAttendance();
    fetchMeetings(isRefresh: true);
  }

  void resetFormTimes() {
    final now = DateTime.now();
    final end = TimeOfDay(hour: now.hour, minute: now.minute);
    final startDateTime = now.subtract(const Duration(minutes: 30));
    final start = TimeOfDay(hour: startDateTime.hour, minute: startDateTime.minute);

    startTime.value = start;
    endTime.value = end;
  }

  // ==========================================
  // ATTENDANCE VALIDATION LOGIC
  // ==========================================
  Future<void> checkTodayAttendance() async {
    isCheckingAttendance.value = true;
    attendanceWarningMessage.value = '';

    try {
      final res = await _attendanceApiService.getTodayAttendance();
      if (res.data != null) {
        final status = res.data!.status.toUpperCase();
        attendanceStatusStr.value = status;

        if (status == 'CHECKED_IN') {
          canCreateMeeting.value = true;
          attendanceWarningMessage.value = '';

          final attMap = res.data!.attendance;
          if (attMap is Map && attMap['checkInAt'] != null) {
            final rawCheckIn = attMap['checkInAt'].toString();
            checkInTimeStr.value = rawCheckIn;
            try {
              checkInDateTime.value = DateTime.parse(rawCheckIn);
            } catch (_) {}
          }
        } else if (status == 'CHECKED_OUT') {
          canCreateMeeting.value = false;
          attendanceWarningMessage.value =
              'You have already checked out for today. Meeting activities cannot be recorded after End Day.';
        } else {
          canCreateMeeting.value = false;
          attendanceWarningMessage.value =
              'Attendance check-in is required before recording meeting activities.';
        }
      } else {
        canCreateMeeting.value = false;
        attendanceWarningMessage.value =
            'Attendance check-in is required before recording meeting activities.';
      }
    } catch (e) {
      if (kDebugMode) print("Check Today Attendance Error: $e");
      // Allow fallback if API is temporarily unavailable but log warning
      canCreateMeeting.value = false;
      attendanceWarningMessage.value =
          'Unable to verify attendance status. Please check your internet connection.';
    } finally {
      isCheckingAttendance.value = false;
    }
  }

  // ==========================================
  // API 2: LISTING & FILTERING LOGIC
  // ==========================================
  Future<void> fetchMeetings({bool isRefresh = false}) async {
    if (isRefresh) {
      currentPage.value = 0;
      hasMore.value = true;
      meetingList.clear();
      isLoadingList.value = true;
    } else {
      if (!hasMore.value || isLoadingMoreList.value) return;
      isLoadingMoreList.value = true;
    }

    listError.value = '';

    try {
      final res = await _repository.getMeetingActivities(
        date: selectedDateStr.value.isNotEmpty ? selectedDateStr.value : null,
        page: currentPage.value,
        size: pageSize,
      );

      if (res.data != null) {
        final newItems = res.data!.content;
        if (isRefresh) {
          meetingList.assignAll(newItems);
        } else {
          final existingIds = meetingList.map((e) => e.id).toSet();
          final filteredNew = newItems.where((e) => !existingIds.contains(e.id)).toList();
          meetingList.addAll(filteredNew);
        }

        totalPages.value = res.data!.totalPages;
        hasMore.value = !res.data!.last && (currentPage.value < totalPages.value - 1);
        if (hasMore.value) {
          currentPage.value++;
        }
      } else {
        if (isRefresh) {
          listError.value = res.message.isNotEmpty ? res.message : 'No meeting records found.';
        }
      }
    } catch (e) {
      if (isRefresh) {
        if (e is ApiException && e.statusCode == 403) {
          final role = SharedPrefsManager.getRoles();
          listError.value = 'Access Denied: Missing MEETING_ACTIVITY_VIEW permission for role: $role.';
        } else {
          listError.value = e.toString().replaceAll('ApiException: ', '').replaceAll('Exception: ', '');
        }
      }
      if (kDebugMode) print("Fetch Meetings Error: $e");
    } finally {
      isLoadingList.value = false;
      isLoadingMoreList.value = false;
    }
  }

  void setDateFilter(DateTime date) {
    selectedDateFilter.value = date;
    selectedDateStr.value = DateFormat('yyyy-MM-dd').format(date);
    fetchMeetings(isRefresh: true);
  }

  void clearDateFilter() {
    selectedDateFilter.value = null;
    selectedDateStr.value = '';
    fetchMeetings(isRefresh: true);
  }

  // ==========================================
  // API 1: CREATE MEETING ACTIVITY LOGIC
  // ==========================================
  void setStartTime(TimeOfDay time) {
    startTime.value = time;
  }

  void setEndTime(TimeOfDay time) {
    endTime.value = time;
  }

  void setMode(String mode) {
    selectedMode.value = mode.toUpperCase();
  }

  String _formatTimeOfDay(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  Future<bool> submitCreateMeetingForm() async {
    formValidationError.value = '';

    // 1. Check Attendance State
    if (!canCreateMeeting.value) {
      formValidationError.value = attendanceWarningMessage.value.isNotEmpty
          ? attendanceWarningMessage.value
          : 'Attendance check-in is required before recording meeting activities.';
      return false;
    }

    // 2. Validate Subject
    final trimmedSubject = subject.value.trim();
    if (trimmedSubject.isEmpty) {
      formValidationError.value = 'Meeting subject is required.';
      return false;
    }
    if (trimmedSubject.length > 150) {
      formValidationError.value = 'Subject cannot exceed 150 characters.';
      return false;
    }

    // 3. Validate Description
    if (description.value.length > 1000) {
      formValidationError.value = 'Remarks / Description cannot exceed 1000 characters.';
      return false;
    }

    // 4. Validate Start vs End Time
    final startMinutes = startTime.value.hour * 60 + startTime.value.minute;
    final endMinutes = endTime.value.hour * 60 + endTime.value.minute;

    if (endMinutes <= startMinutes) {
      formValidationError.value = 'End time must be later than start time.';
      return false;
    }

    // 5. Validate Future Meetings / Current Time Constraint
    final nowTime = TimeOfDay.now();
    final nowMinutes = nowTime.hour * 60 + nowTime.minute;
    if (endMinutes > nowMinutes) {
      formValidationError.value =
          'End time (${_formatTimeOfDay(endTime.value)}) cannot be later than current time (${_formatTimeOfDay(nowTime)}).';
      return false;
    }

    // 6. Validate Start Time against Attendance Check-in Time if available
    if (checkInDateTime.value != null) {
      final checkInTimeOfDay = TimeOfDay.fromDateTime(checkInDateTime.value!);
      final checkInMinutes = checkInTimeOfDay.hour * 60 + checkInTimeOfDay.minute;
      if (startMinutes < checkInMinutes) {
        formValidationError.value =
            'Meeting start time (${_formatTimeOfDay(startTime.value)}) cannot be earlier than attendance check-in time (${_formatTimeOfDay(checkInTimeOfDay)}).';
        return false;
      }
    }

    isSaving.value = true;

    final request = CreateMeetingRequest(
      startTime: _formatTimeOfDay(startTime.value),
      endTime: _formatTimeOfDay(endTime.value),
      subject: trimmedSubject,
      description: description.value.trim().isNotEmpty ? description.value.trim() : null,
      mode: selectedMode.value,
    );

    try {
      final res = await _repository.createMeetingActivity(request);

      if (res.success || res.data != null) {
        // Clear Form fields
        subject.value = '';
        description.value = '';
        selectedMode.value = 'OFFICE';
        resetFormTimes();

        // Refresh meeting list
        fetchMeetings(isRefresh: true);
        return true;
      } else {
        formValidationError.value = res.message.isNotEmpty
            ? res.message
            : 'Failed to create meeting activity.';
        return false;
      }
    } catch (e) {
      if (e is ApiException) {
        if (e.statusCode == 403) {
          final role = SharedPrefsManager.getRoles();
          formValidationError.value =
              'Access Denied (403): User role [$role] missing MEETING_ACTIVITY_CREATE permission.';
          if (kDebugMode) {
            print("MEETING_CREATE_403: Role=$role, Message=${e.message}");
          }
        } else {
          formValidationError.value = e.message;
        }
      } else {
        formValidationError.value = e.toString().replaceAll('Exception: ', '');
      }
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  // ==========================================
  // API 3: READ-ONLY DETAIL LOGIC
  // ==========================================
  Future<void> fetchMeetingDetail(String id) async {
    isLoadingDetail.value = true;
    detailError.value = '';
    selectedDetail.value = null;

    try {
      final res = await _repository.getMeetingActivityDetail(id);
      if (res.data != null) {
        selectedDetail.value = res.data;
      } else {
        detailError.value = res.message.isNotEmpty ? res.message : 'Meeting details not found.';
      }
    } catch (e) {
      if (e is ApiException) {
        if (e.statusCode == 404) {
          detailError.value = 'Meeting activity record not found (404).';
        } else if (e.statusCode == 403) {
          final role = SharedPrefsManager.getRoles();
          detailError.value = 'Access Denied: Missing MEETING_ACTIVITY_VIEW permission for role [$role].';
        } else {
          detailError.value = e.message;
        }
      } else {
        detailError.value = e.toString().replaceAll('Exception: ', '');
      }
    } finally {
      isLoadingDetail.value = false;
    }
  }
}
