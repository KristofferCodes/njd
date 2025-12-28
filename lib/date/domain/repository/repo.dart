// lib/features/dates/domain/repository/date_request_repository.dart
import '../../data/models/date_models.dart';
import '../../data/repository/repo_impl.dart';

abstract class DateRequestRepository {
  Future<DateRequestResponse> fetchDateRequests({String? status});

  Future<ApiResponse> submitDateMetadata({
    required int dateRequestId,
    String? arrivalTime,
    String? departureTime,
    required int rating,
    required String comment,
  });
  Future<ApiResponse> rejectDateRequest({required int dateRequestId});

  // Add these methods to your abstract class
  Future<Map<String, dynamic>> getLocationsAndProfile();
  Future<ApiResponse> submitDateResponse(Map<String, dynamic> data);

  Future<BudgetRangesResponse> fetchBudgetRanges({required String type});
}
