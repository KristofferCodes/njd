// lib/features/date/data/repository/date_repository_impl.dart

import 'dart:developer';
import '../../../date/data/models/draft_date_models.dart';
import '../../../services/network_service.dart';
import '../../domain/repository/abstract_repo.dart';
import 'date_planning_models.dart';

class DateRepositoryImpl extends DateRepository {
  final NetworkService networkService;

  DateRepositoryImpl(this.networkService);

  @override
  Future<UserProfileResponse> getUserProfile() async {
    try {
      final response = await networkService.call(
        '/api/user/profile',
        RequestMethod.get,
      );
      return UserProfileResponse.fromJson(response.data);
    } catch (e, stack) {
      log("Get user profile error: ${e.toString()}");
      log(stack.toString());
      rethrow;
    }
  }

  @override
  Future<List<DateLocation>> getLocations() async {
    try {
      final response = await networkService.call(
        '/api/locations/get',
        RequestMethod.get,
      );

      final data = response.data['data'] as List;
      return data.map((json) => DateLocation.fromJson(json)).toList();
    } catch (e, stack) {
      log("Get locations error: ${e.toString()}");
      log(stack.toString());
      rethrow;
    }
  }

  @override
  Future<DateRequestResponse> submitDateRequest(DateRequest request) async {
    try {
      final response = await networkService.call(
        '/api/user/date/requests/store',
        RequestMethod.post,
        data: request.toJson(),
      );
      return DateRequestResponse.fromJson(response.data);
    } catch (e, stack) {
      log("Submit date request error: ${e.toString()}");
      log(stack.toString());
      rethrow;
    }
  }

  @override
  Future<void> updateUserProfile(Map<String, dynamic> data) async {
    try {
      await networkService.call(
        '/api/user/profile/update',
        RequestMethod.post,
        data: data,
      );
    } catch (e, stack) {
      log("Update user profile error: ${e.toString()}");
      log(stack.toString());
      rethrow;
    }
  }

  @override
  Future<DraftDateRequestsResponse> getDraftDateRequests() async {
    try {
      final response = await networkService.call(
        '/api/user/date/requests/list?filter=drafts',
        RequestMethod.get,
      );
      return DraftDateRequestsResponse.fromJson(response.data);
    } catch (e, stack) {
      log("Get draft date requests error: ${e.toString()}");
      log(stack.toString());
      rethrow;
    }
  }

  @override
  Future<DateRequestResponse> continueDraftPayment(
    ContinueDraftPaymentRequest request,
  ) async {
    try {
      final response = await networkService.call(
        '/api/user/date/requests/pending/continue/payment',
        RequestMethod.post,
        data: request.toJson(),
      );
      return DateRequestResponse.fromJson(response.data);
    } catch (e, stack) {
      log("Continue draft payment error: ${e.toString()}");
      log(stack.toString());
      rethrow;
    }
  }

  // Add to DateRepositoryImpl

  @override
  Future<BudgetRangesApiResponse> fetchBudgetRanges({
    required String type,
  }) async {
    try {
      final response = await networkService.call(
        '/api/date/budget-ranges/get?type=$type',
        RequestMethod.get,
        requireAuth: true,
      );

      return BudgetRangesApiResponse.fromJson(response.data);
    } catch (e, stack) {
      log("Fetch budget ranges error: ${e.toString()}");
      log(stack.toString());
      rethrow;
    }
  }
}
