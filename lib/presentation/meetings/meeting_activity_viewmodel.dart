import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/network/api_exception.dart';
import '../../core/utils/date_time_utils.dart';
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

  // --- 2. Attendance State ---
  final isCheckingAttendance = false.obs;
  final attendanceStatusStr = 'UNKNOWN'.obs;
  final checkInTimeStr = ''.obs;
  final checkInDateTime = Rxn<DateTime>();
  final canCreateMeeting = true.obs; // Do not block locally unless checked out
  final attendanceWarningMessage = ''.obs;

  // --- 3. Create Meeting Form State ---
  final todayDateStr = DateTimeUtils.formatDisplayDate(DateTimeUtils.currentIstDateTime).obs;
  final startTime = Rxn<TimeOfDay>(); // Empty by default
  final endTime = Rx<TimeOfDay>(TimeOfDay.fromDateTime(DateTimeUtils.currentIstDateTime));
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
    resetForm();
    checkTodayAttendance();
    fetchMeetings(isRefresh: true);
  }

  /// Resets all form fields to default states
  void resetForm() {
    subject.value = '';
    description.value = '';
    selectedMode.value = 'OFFICE';
    formValidationError.value = '';

    // Start Time is empty by default
    startTime.value = null;

    // End Time defaults to IST current time
    final istNow = DateTimeUtils.currentIstDateTime;
    endTime.value = TimeOfDay(hour: istNow.hour, minute: istNow.minute);
    todayDateStr.value = DateTimeUtils.formatDisplayDate(istNow);

    checkTodayAttendance();
  }

  // ==========================================
  // ATTENDANCE REFRESH (NON-BLOCKING)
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
          if (attMap is Map) {
            final checkInLocal = attMap['checkInLocal']?.toString();
            final rawCheckIn = attMap['checkInAt']?.toString();
            if (checkInLocal != null && checkInLocal.trim().isNotEmpty) {
              checkInTimeStr.value = checkInLocal.trim();
            } else if (rawCheckIn != null && rawCheckIn.trim().isNotEmpty) {
              checkInTimeStr.value = DateTimeUtils.formatDisplayTime(rawCheckIn);
            }
            if (rawCheckIn != null && rawCheckIn.trim().isNotEmpty) {
              try {
                checkInDateTime.value = DateTime.parse(rawCheckIn);
              } catch (_) {}
            }
          }
        } else if (status == 'CHECKED_OUT') {
          canCreateMeeting.value = false;
          attendanceWarningMessage.value =
              'You have already checked out for today. Meeting activities cannot be recorded after End Day.';
        } else {
          canCreateMeeting.value = true; // Allow submit to let backend validate
          attendanceWarningMessage.value =
              'Note: Attendance check-in is recommended before saving meeting activities.';
        }
      } else {
        canCreateMeeting.value = true;
      }
    } catch (e) {
      if (kDebugMode) print("Attendance Refresh Error: $e");
      canCreateMeeting.value = true; // Do not block user on network error
    } finally {
      isCheckingAttendance.value = false;
    }
  }

  // ==========================================
  // API 2: LISTING & PAGINATION LOGIC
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

        int totalP = res.data!.totalPages;
        if (totalP <= 0 && res.data!.totalElements > 0) {
          totalP = (res.data!.totalElements / pageSize).ceil();
        }
        totalPages.value = totalP > 0 ? totalP : 1;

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
        if (e is ApiException) {
          listError.value = e.displayServerMessage;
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
    selectedDateStr.value = DateTimeUtils.formatApiDate(date);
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

  Future<bool> submitCreateMeetingForm() async {
    formValidationError.value = '';

    // 1. Validate Subject
    final trimmedSubject = subject.value.trim();
    if (trimmedSubject.isEmpty) {
      formValidationError.value = 'Meeting subject is required.';
      return false;
    }
    if (trimmedSubject.length > 150) {
      formValidationError.value = 'Subject cannot exceed 150 characters.';
      return false;
    }

    // 2. Validate Description
    if (description.value.length > 1000) {
      formValidationError.value = 'Remarks / Description cannot exceed 1000 characters.';
      return false;
    }

    // 3. Validate Start Time Selection
    if (startTime.value == null) {
      formValidationError.value = 'Please select a Start Time.';
      return false;
    }

    // 4. Validate Start vs End Time Sanity
    final startMinutes = startTime.value!.hour * 60 + startTime.value!.minute;
    final endMinutes = endTime.value.hour * 60 + endTime.value.minute;
    if (endMinutes <= startMinutes) {
      formValidationError.value = 'End time must be later than start time.';
      return false;
    }

    // NO CLIENT-SIDE TIME REJECTIONS: Send directly to backend API for validation!
    isSaving.value = true;

    final request = CreateMeetingRequest(
      startTime: DateTimeUtils.formatTimeOfDay(startTime.value),
      endTime: DateTimeUtils.formatTimeOfDay(endTime.value),
      subject: trimmedSubject,
      description: description.value.trim().isNotEmpty ? description.value.trim() : null,
      mode: selectedMode.value,
    );

    try {
      final res = await _repository.createMeetingActivity(request);

      if (res.success || res.data != null) {
        resetForm();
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
        formValidationError.value = e.displayServerMessage;
      } else {
        formValidationError.value = e.toString().replaceAll('ApiException: ', '').replaceAll('Exception: ', '');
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
        detailError.value = e.displayServerMessage;
      } else {
        detailError.value = e.toString().replaceAll('ApiException: ', '').replaceAll('Exception: ', '');
      }
    } finally {
      isLoadingDetail.value = false;
    }
  }
}
