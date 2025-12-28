// In feed_bloc.dart - Replace the entire FeedBloc class
import 'dart:async';
import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/models/feed_models.dart';
import '../../data/repository/abstract_repo.dart';

part 'feed_event.dart';
part 'feed_state.dart';

class FeedBloc extends Bloc<FeedEvent, FeedState> {
  final FeedRepository _repository;

  FeedFilterRequest _currentFilter = const FeedFilterRequest();
  List<FeedUser> _allUsers = [];
  int _currentUserIndex = 0;
  int _currentPage = 1;
  int _totalPages = 1;
  int _total = 0;

  FeedBloc(this._repository) : super(FeedInitial()) {
    on<LoadFeedEvent>(_onLoadFeed);
    on<LoadLocationsEvent>(_onLoadLocations);
    on<UpdateFilterEvent>(_onUpdateFilter);
    on<SaveFilterEvent>(_onSaveFilter);
    on<LoadCachedFilterEvent>(_onLoadCachedFilter);
    on<ClearFiltersEvent>(_onClearFilters);
    on<NextUserEvent>(_onNextUser);
    on<PreviousUserEvent>(_onPreviousUser);
    on<UserInterestedEvent>(_onUserInterested);
    on<UserNotInterestedEvent>(_onUserNotInterested);
  }

  FutureOr<void> _onLoadFeed(
    LoadFeedEvent event,
    Emitter<FeedState> emit,
  ) async {
    try {
      emit(FeedLoading());

      // Use provided filter or current cached filter
      FeedFilterRequest filter;
      if (event.filter != null) {
        filter = event.filter!;
      } else if (_currentFilter.locationId != null ||
          _currentFilter.ageRangeStart != null ||
          _currentFilter.userType != null) {
        filter = _currentFilter;
      } else {
        filter = const FeedFilterRequest(paginationCount: 10, page: 1);
      }

      // Ensure page is set
      if (filter.page == null) {
        filter = filter.copyWith(page: 1);
      }

      log('Loading feed with page: ${filter.page}');

      final response = await _repository.getFeedUsers(filter);

      if (response.status == 200) {
        if (response.data.users.isNotEmpty) {
          _allUsers = response.data.users;
          _currentUserIndex = 0;
          _currentFilter = filter;
          _currentPage = response.data.currentPage;
          _total = response.data.total;

          // Calculate total pages
          final perPage = response.data.perPage;
          _totalPages = (_total / perPage).ceil();

          log(
            'Loaded page $_currentPage of $_totalPages (Total users: $_total)',
          );

          emit(
            FeedLoaded(
              users: _allUsers,
              currentUser: _allUsers.first,
              currentIndex: 0,
              hasMore: _currentUserIndex < _allUsers.length - 1,
              currentPage: _currentPage,
              totalPages: _totalPages,
              total: _total,
            ),
          );
        } else {
          _allUsers = [];
          _currentUserIndex = 0;
          _currentPage = 1;
          _totalPages = 1;
          _total = 0;

          emit(
            const FeedLoaded(
              users: [],
              currentUser: null,
              currentIndex: 0,
              hasMore: false,
              currentPage: 1,
              totalPages: 1,
              total: 0,
            ),
          );
        }
      } else {
        emit(FeedError('Failed to load users: ${response.message}'));
      }
    } catch (e, stack) {
      log('Load feed error: ${e.toString()}');
      log(stack.toString());
      emit(FeedError(e.toString()));
    }
  }

  FutureOr<void> _onLoadLocations(
    LoadLocationsEvent event,
    Emitter<FeedState> emit,
  ) async {
    try {
      emit(LocationsLoading());

      final response = await _repository.getLocations();

      if (response.status == 200) {
        emit(LocationsLoaded(locations: response.data));
      } else {
        emit(const LocationsError('Failed to load locations'));
      }
    } catch (e, stack) {
      log('Load locations error: ${e.toString()}');
      log(stack.toString());
      emit(LocationsError(e.toString()));
    }
  }

  FutureOr<void> _onUpdateFilter(
    UpdateFilterEvent event,
    Emitter<FeedState> emit,
  ) async {
    _currentFilter = event.filter;
    emit(FilterUpdated(filter: _currentFilter));
  }

  FutureOr<void> _onSaveFilter(
    SaveFilterEvent event,
    Emitter<FeedState> emit,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.remove('cached_gender');
      await prefs.remove('cached_location_id');
      await prefs.remove('cached_age_start');
      await prefs.remove('cached_age_end');
      await prefs.remove('cached_radius_start');
      await prefs.remove('cached_radius_end');
      await prefs.remove('cached_cities');
      await prefs.remove('cached_height_preference');
      await prefs.remove('cached_languages');
      await prefs.remove('cached_user_type');
      await prefs.remove('cached_search');

      if (event.filter.gender != null && event.filter.gender!.isNotEmpty) {
        await prefs.setString('cached_gender', event.filter.gender!);
      }
      if (event.filter.locationId != null &&
          event.filter.locationId!.isNotEmpty) {
        await prefs.setString('cached_location_id', event.filter.locationId!);
      }
      if (event.filter.ageRangeStart != null &&
          event.filter.ageRangeStart!.isNotEmpty) {
        await prefs.setString('cached_age_start', event.filter.ageRangeStart!);
      }
      if (event.filter.ageRangeEnd != null &&
          event.filter.ageRangeEnd!.isNotEmpty) {
        await prefs.setString('cached_age_end', event.filter.ageRangeEnd!);
      }
      if (event.filter.radiusStart != null &&
          event.filter.radiusStart!.isNotEmpty) {
        await prefs.setString('cached_radius_start', event.filter.radiusStart!);
      }
      if (event.filter.radiusEnd != null &&
          event.filter.radiusEnd!.isNotEmpty) {
        await prefs.setString('cached_radius_end', event.filter.radiusEnd!);
      }
      if (event.filter.cities != null && event.filter.cities!.isNotEmpty) {
        await prefs.setStringList('cached_cities', event.filter.cities!);
      }
      if (event.filter.heightPreference != null &&
          event.filter.heightPreference!.isNotEmpty) {
        await prefs.setString(
          'cached_height_preference',
          event.filter.heightPreference!,
        );
      }
      if (event.filter.languages != null &&
          event.filter.languages!.isNotEmpty) {
        await prefs.setStringList('cached_languages', event.filter.languages!);
      }
      if (event.filter.userType != null && event.filter.userType!.isNotEmpty) {
        await prefs.setString('cached_user_type', event.filter.userType!);
      }
      if (event.filter.search != null && event.filter.search!.isNotEmpty) {
        await prefs.setString('cached_search', event.filter.search!);
      }

      _currentFilter = event.filter;
      emit(FilterSaved(filter: _currentFilter));

      log('Filter saved successfully');
    } catch (e, stack) {
      log('Save filter error: ${e.toString()}');
      log(stack.toString());
      emit(FilterError(e.toString()));
    }
  }

  FutureOr<void> _onClearFilters(
    ClearFiltersEvent event,
    Emitter<FeedState> emit,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.remove('cached_gender');
      await prefs.remove('cached_location_id');
      await prefs.remove('cached_age_start');
      await prefs.remove('cached_age_end');
      await prefs.remove('cached_radius_start');
      await prefs.remove('cached_radius_end');
      await prefs.remove('cached_cities');
      await prefs.remove('cached_height_preference');
      await prefs.remove('cached_languages');
      await prefs.remove('cached_user_type');
      await prefs.remove('cached_search');

      _currentFilter = const FeedFilterRequest();
      emit(const FilterLoaded(filter: FeedFilterRequest()));

      log('Filters cleared successfully');
    } catch (e, stack) {
      log('Clear filters error: ${e.toString()}');
      log(stack.toString());
      emit(FilterError(e.toString()));
    }
  }

  FutureOr<void> _onLoadCachedFilter(
    LoadCachedFilterEvent event,
    Emitter<FeedState> emit,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      final gender = prefs.getString('cached_gender');
      final locationId = prefs.getString('cached_location_id');
      final ageStart = prefs.getString('cached_age_start');
      final ageEnd = prefs.getString('cached_age_end');
      final radiusStart = prefs.getString('cached_radius_start');
      final radiusEnd = prefs.getString('cached_radius_end');
      final cities = prefs.getStringList('cached_cities');
      final heightPreference = prefs.getString('cached_height_preference');
      final languages = prefs.getStringList('cached_languages');
      final userType = prefs.getString('cached_user_type');
      final search = prefs.getString('cached_search');

      final cachedFilter = FeedFilterRequest(
        gender: gender,
        locationId: locationId,
        ageRangeStart: ageStart,
        ageRangeEnd: ageEnd,
        radiusStart: radiusStart,
        radiusEnd: radiusEnd,
        cities: cities,
        heightPreference: heightPreference,
        languages: languages,
        userType: userType,
        search: search,
      );

      _currentFilter = cachedFilter;
      emit(FilterLoaded(filter: cachedFilter));

      log('Cached filter loaded successfully');
    } catch (e, stack) {
      log('Load cached filter error: ${e.toString()}');
      log(stack.toString());
      emit(const FilterLoaded(filter: FeedFilterRequest()));
    }
  }

  FutureOr<void> _onNextUser(
    NextUserEvent event,
    Emitter<FeedState> emit,
  ) async {
    if (_allUsers.isEmpty) return;

    if (_currentUserIndex < _allUsers.length - 1) {
      // Move to next user in current list
      _currentUserIndex++;

      emit(
        FeedLoaded(
          users: _allUsers,
          currentUser: _allUsers[_currentUserIndex],
          currentIndex: _currentUserIndex,
          hasMore: _currentUserIndex < _allUsers.length - 1,
          currentPage: _currentPage,
          totalPages: _totalPages,
          total: _total,
        ),
      );
    } else {
      // Exhausted current page, load next page
      try {
        log('Exhausted current page, loading next...');
        log('Current page: $_currentPage, Total pages: $_totalPages');

        int nextPage;
        if (_currentPage >= _totalPages) {
          // Loop back to page 1
          nextPage = 1;
          log('Looping back to page 1');
        } else {
          // Go to next page
          nextPage = _currentPage + 1;
          log('Loading page $nextPage');
        }

        final filterWithPage = _currentFilter.copyWith(
          page: nextPage,
          paginationCount: _currentFilter.paginationCount ?? 10,
        );

        final response = await _repository.getFeedUsers(filterWithPage);

        if (response.status == 200 && response.data.users.isNotEmpty) {
          _allUsers = response.data.users;
          _currentUserIndex = 0;
          _currentPage = response.data.currentPage;
          _total = response.data.total;

          final perPage = response.data.perPage;
          _totalPages = (_total / perPage).ceil();

          log('Loaded page $_currentPage with ${_allUsers.length} users');

          emit(
            FeedLoaded(
              users: _allUsers,
              currentUser: _allUsers.first,
              currentIndex: 0,
              hasMore: _allUsers.length > 1,
              currentPage: _currentPage,
              totalPages: _totalPages,
              total: _total,
            ),
          );
        } else {
          log('No more users available');
          emit(
            FeedLoaded(
              users: _allUsers,
              currentUser: _allUsers.isNotEmpty ? _allUsers.last : null,
              currentIndex: _currentUserIndex,
              hasMore: false,
              currentPage: _currentPage,
              totalPages: _totalPages,
              total: _total,
            ),
          );
        }
      } catch (e, stack) {
        log('Error loading next page: $e');
        log(stack.toString());
        // Keep current state, don't break the experience
      }
    }
  }

  FutureOr<void> _onPreviousUser(
    PreviousUserEvent event,
    Emitter<FeedState> emit,
  ) async {
    if (_allUsers.isEmpty || _currentUserIndex <= 0) return;

    _currentUserIndex--;

    emit(
      FeedLoaded(
        users: _allUsers,
        currentUser: _allUsers[_currentUserIndex],
        currentIndex: _currentUserIndex,
        hasMore: _currentUserIndex < _allUsers.length - 1,
        currentPage: _currentPage,
        totalPages: _totalPages,
        total: _total,
      ),
    );
  }

  FutureOr<void> _onUserInterested(
    UserInterestedEvent event,
    Emitter<FeedState> emit,
  ) async {
    log('User ${event.userId} - Interested!');
    add(const NextUserEvent());
  }

  FutureOr<void> _onUserNotInterested(
    UserNotInterestedEvent event,
    Emitter<FeedState> emit,
  ) async {
    log('User ${event.userId} - Not Interested!');
    add(const NextUserEvent());
  }
}
