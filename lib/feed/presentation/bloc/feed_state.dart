part of 'feed_bloc.dart';

abstract class FeedState extends Equatable {
  const FeedState();

  @override
  List<Object?> get props => [];
}

class FeedInitial extends FeedState {}

class FeedLoading extends FeedState {}

// class FeedLoaded extends FeedState {
//   final List<FeedUser> users;
//   final FeedUser currentUser;
//   final int currentIndex;
//   final bool hasMore;

//   const FeedLoaded({
//     required this.users,
//     required this.currentUser,
//     required this.currentIndex,
//     required this.hasMore,
//   });

//   @override
//   List<Object> get props => [users, currentUser, currentIndex, hasMore];
// }

class FeedError extends FeedState {
  final String message;

  const FeedError(this.message);

  @override
  List<Object> get props => [message];
}

class LocationsLoading extends FeedState {}

class LocationsLoaded extends FeedState {
  final List<Location> locations;

  const LocationsLoaded({required this.locations});

  @override
  List<Object> get props => [locations];
}

class LocationsError extends FeedState {
  final String message;

  const LocationsError(this.message);

  @override
  List<Object> get props => [message];
}

class FilterUpdated extends FeedState {
  final FeedFilterRequest filter;

  const FilterUpdated({required this.filter});

  @override
  List<Object> get props => [filter];
}

class FilterSaved extends FeedState {
  final FeedFilterRequest filter;

  const FilterSaved({required this.filter});

  @override
  List<Object> get props => [filter];
}

class FilterLoaded extends FeedState {
  final FeedFilterRequest filter;

  const FilterLoaded({required this.filter});

  @override
  List<Object> get props => [filter];
}

class FilterError extends FeedState {
  final String message;

  const FilterError(this.message);

  @override
  List<Object> get props => [message];
}
