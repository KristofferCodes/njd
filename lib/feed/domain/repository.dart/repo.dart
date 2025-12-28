import 'dart:developer';

import '../../../services/network_service.dart';
import '../../data/models/feed_models.dart';
import '../../data/repository/abstract_repo.dart';

class FeedRepositoryImpl extends FeedRepository {
  final NetworkService networkService;

  FeedRepositoryImpl(this.networkService);

  // Update in feed_repository_impl.dart
  // In feed_repository_impl.dart - Update getFeedUsers method

  @override
  Future<FeedResponse> getFeedUsers(FeedFilterRequest filter) async {
    try {
      final queryParams = <String, dynamic>{};

      if (filter.gender != null)
        queryParams['gender'] = filter.gender!.toLowerCase();
      if (filter.locationId != null)
        queryParams['location_id'] = filter.locationId;
      if (filter.ageRangeStart != null)
        queryParams['age_range_start'] = filter.ageRangeStart;
      if (filter.ageRangeEnd != null)
        queryParams['age_range_end'] = filter.ageRangeEnd;
      if (filter.radiusStart != null)
        queryParams['radius_start'] = filter.radiusStart;
      if (filter.radiusEnd != null)
        queryParams['radius_end'] = filter.radiusEnd;
      if (filter.cities != null && filter.cities!.isNotEmpty) {
        queryParams['cities'] = filter.cities!.join(',');
      }
      if (filter.heightPreference != null)
        queryParams['height_preference'] = filter.heightPreference;
      if (filter.languages != null && filter.languages!.isNotEmpty) {
        queryParams['languages'] = filter.languages!.join(',');
      }
      if (filter.userType != null) queryParams['user_type'] = filter.userType;
      if (filter.search != null) queryParams['search'] = filter.search;
      if (filter.paginationCount != null)
        queryParams['pagination_count'] = filter.paginationCount;
      if (filter.page != null) queryParams['page'] = filter.page; // Add this

      String endpoint = '/api/user/list';
      if (queryParams.isNotEmpty) {
        final query = Uri(
          queryParameters: queryParams.map(
            (key, value) => MapEntry(key, value.toString()),
          ),
        ).query;
        endpoint += '?$query';
      }

      log('Fetching feed users from: $endpoint'); // Add logging

      final response = await networkService.call(
        endpoint,
        RequestMethod.get,
        requireAuth: true,
      );

      return FeedResponse.fromJson(response.data);
    } catch (e, stack) {
      log("Get feed users error: ${e.toString()}");
      log(stack.toString());
      rethrow;
    }
  }

  @override
  Future<LocationResponse> getLocations() async {
    try {
      final response = await networkService.call(
        '/api/locations/get',
        RequestMethod.get,
      );
      return LocationResponse.fromJson(response.data);
    } catch (e, stack) {
      log("Get locations error: ${e.toString()}");
      log(stack.toString());
      rethrow;
    }
  }
}
