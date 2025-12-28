part of 'feed_bloc.dart';

abstract class FeedEvent extends Equatable {
  const FeedEvent();

  @override
  List<Object?> get props => [];
}

class LoadFeedEvent extends FeedEvent {
  final FeedFilterRequest? filter;

  const LoadFeedEvent({this.filter});

  @override
  List<Object?> get props => [filter];
}

class LoadLocationsEvent extends FeedEvent {
  const LoadLocationsEvent();
}

class UpdateFilterEvent extends FeedEvent {
  final FeedFilterRequest filter;

  const UpdateFilterEvent({required this.filter});

  @override
  List<Object> get props => [filter];
}

class SaveFilterEvent extends FeedEvent {
  final FeedFilterRequest filter;

  const SaveFilterEvent({required this.filter});

  @override
  List<Object> get props => [filter];
}

class LoadCachedFilterEvent extends FeedEvent {
  const LoadCachedFilterEvent();
}

class NextUserEvent extends FeedEvent {
  const NextUserEvent();
}

class PreviousUserEvent extends FeedEvent {
  const PreviousUserEvent();
}

class UserInterestedEvent extends FeedEvent {
  final int userId;

  const UserInterestedEvent({required this.userId});

  @override
  List<Object> get props => [userId];
}

class UserNotInterestedEvent extends FeedEvent {
  final int userId;

  const UserNotInterestedEvent({required this.userId});

  @override
  List<Object> get props => [userId];
}

// In feed_state.dart - Update FeedLoaded state

class FeedLoaded extends FeedState {
  final List<FeedUser> users;
  final FeedUser? currentUser;
  final int currentIndex;
  final bool hasMore;
  final int currentPage; // Add this
  final int totalPages; // Add this
  final int total; // Add this

  const FeedLoaded({
    required this.users,
    required this.currentUser,
    required this.currentIndex,
    required this.hasMore,
    this.currentPage = 1, // Add this
    this.totalPages = 1, // Add this
    this.total = 0, // Add this
  });

  @override
  List<Object?> get props => [
    users,
    currentUser,
    currentIndex,
    hasMore,
    currentPage,
    totalPages,
    total,
  ];
}

class ClearFiltersEvent extends FeedEvent {
  const ClearFiltersEvent();
}
