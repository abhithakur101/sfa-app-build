import '../../domain/repositories/meeting_activity_repository.dart';
import '../datasource/remote/meeting_activity_api_service.dart';
import '../models/meeting_activity_models.dart';

class MeetingActivityRepositoryImpl implements MeetingActivityRepository {
  final MeetingActivityApiService _apiService;

  MeetingActivityRepositoryImpl({MeetingActivityApiService? apiService})
      : _apiService = apiService ?? MeetingActivityApiService();

  @override
  Future<MeetingActivityDetailResponse> createMeetingActivity(
    CreateMeetingRequest request,
  ) {
    return _apiService.createMeetingActivity(request);
  }

  @override
  Future<MeetingActivityListResponse> getMeetingActivities({
    String? date,
    int page = 0,
    int size = 20,
  }) {
    return _apiService.getMeetingActivities(date: date, page: page, size: size);
  }

  @override
  Future<MeetingActivityDetailResponse> getMeetingActivityDetail(String id) {
    return _apiService.getMeetingActivityDetail(id);
  }
}
