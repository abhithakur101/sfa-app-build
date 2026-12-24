import '../../data/models/meeting_activity_models.dart';

abstract class MeetingActivityRepository {
  Future<MeetingActivityDetailResponse> createMeetingActivity(
    CreateMeetingRequest request,
  );

  Future<MeetingActivityListResponse> getMeetingActivities({
    String? date,
    int page = 0,
    int size = 20,
  });

  Future<MeetingActivityDetailResponse> getMeetingActivityDetail(String id);
}
