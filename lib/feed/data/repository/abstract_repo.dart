import '../models/feed_models.dart';

abstract class FeedRepository {
  Future<FeedResponse> getFeedUsers(FeedFilterRequest filter);
  Future<LocationResponse> getLocations();
}
