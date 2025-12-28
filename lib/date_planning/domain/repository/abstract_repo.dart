// lib/features/date/data/repository/date_repository.dart

import '../../../date/data/models/draft_date_models.dart';
import '../../data/models/date_planning_models.dart';

abstract class DateRepository {
  Future<UserProfileResponse> getUserProfile();
  Future<List<DateLocation>> getLocations();
  Future<DateRequestResponse> submitDateRequest(DateRequest request);
  Future<void> updateUserProfile(Map<String, dynamic> data);

  Future<DraftDateRequestsResponse> getDraftDateRequests();
  Future<DateRequestResponse> continueDraftPayment(
    ContinueDraftPaymentRequest request,
  );
  Future<BudgetRangesApiResponse> fetchBudgetRanges({required String type});
}
