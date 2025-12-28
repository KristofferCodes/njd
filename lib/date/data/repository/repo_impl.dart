// lib/features/dates/data/repository/date_request_repository_impl.dart
import 'dart:developer';

import 'package:dio/dio.dart';

import '../../../services/network_service.dart';
import '../../domain/repository/repo.dart';
import '../models/date_models.dart';

class DateRequestRepositoryImpl extends DateRequestRepository {
  final NetworkService networkService;

  DateRequestRepositoryImpl(this.networkService);

  @override
  Future<DateRequestResponse> fetchDateRequests({String? status}) async {
    try {
      String endpoint = '/api/user/date/requests/list';

      // Add filter as query parameter if provided
      if (status != null && status.isNotEmpty && status != 'none') {
        endpoint += '?status=$status';
      }

      final response = await networkService.call(
        endpoint,
        RequestMethod.get,
        requireAuth: true,
      );

      return DateRequestResponse.fromJson(response.data);
    } catch (e, stack) {
      log("Fetch date requests error: ${e.toString()}");
      log(stack.toString());
      rethrow;
    }
  }

  @override
  Future<ApiResponse> submitDateMetadata({
    required int dateRequestId,
    String? arrivalTime,
    String? departureTime,
    required int rating,
    required String comment,
  }) async {
    try {
      final formData = FormData.fromMap({
        'date_request_id': dateRequestId.toString(),
        if (arrivalTime != null) 'arrival_time': arrivalTime,
        if (departureTime != null) 'departure_time': departureTime,
        'rating': rating.toString(),
        if (comment.isNotEmpty) 'comment': comment,
      });

      final response = await networkService.call(
        '/api/user/date/requests/metadata/store',
        RequestMethod.post,
        data: formData,
        requireAuth: true,
      );

      return ApiResponse.fromJson(response.data);
    } catch (e, stack) {
      log("Submit date metadata error: ${e.toString()}");
      log(stack.toString());
      rethrow;
    }
  }

  @override
  Future<ApiResponse> rejectDateRequest({required int dateRequestId}) async {
    try {
      final response = await networkService.call(
        '/api/user/date/requests/reject',
        RequestMethod.post,
        data: {'id': dateRequestId, 'action': 'reject'},
        requireAuth: true,
      );

      return ApiResponse.fromJson(response.data);
    } catch (e, stack) {
      log("Reject date request error: ${e.toString()}");
      log(stack.toString());
      rethrow;
    }
  }

  // Add these implementations

  @override
  Future<Map<String, dynamic>> getLocationsAndProfile() async {
    try {
      final results = await Future.wait([
        networkService.call(
          '/api/user/profile',
          RequestMethod.get,
          requireAuth: true,
        ),
        networkService.call(
          '/api/locations/get',
          RequestMethod.get,
          requireAuth: true,
        ),
      ]);

      return {
        'profile': results[0].data['data'],
        'locations': results[1].data['data'],
      };
    } catch (e, stack) {
      log("Get locations and profile error: ${e.toString()}");
      log(stack.toString());
      rethrow;
    }
  }

  @override
  Future<ApiResponse> submitDateResponse(Map<String, dynamic> data) async {
    try {
      final response = await networkService.call(
        '/api/user/date/requests/store',
        RequestMethod.post,
        data: data,
        requireAuth: true,
      );
      return ApiResponse.fromJson(response.data);
    } catch (e, stack) {
      log("Submit date response error: ${e.toString()}");
      log(stack.toString());
      rethrow;
    }
  }

  // Add to DateRequestRepositoryImpl

  @override
  Future<BudgetRangesResponse> fetchBudgetRanges({required String type}) async {
    try {
      final response = await networkService.call(
        '/api/date/budget-ranges/get?type=$type',
        RequestMethod.get,
        requireAuth: true,
      );

      return BudgetRangesResponse.fromJson(response.data);
    } catch (e, stack) {
      log("Fetch budget ranges error: ${e.toString()}");
      log(stack.toString());
      rethrow;
    }
  }
}

// Create a generic API response model
class ApiResponse {
  final int status;
  final String message;
  final Map<String, dynamic>? data;
  final List<dynamic> error;

  ApiResponse({
    required this.status,
    required this.message,
    this.data,
    required this.error,
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json) {
    return ApiResponse(
      status: json['status'] ?? 0,
      message: json['message'] ?? '',
      data: json['data'],
      error: json['error'] ?? [],
    );
  }
}
