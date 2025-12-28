// lib/features/date/presentation/bloc/date_planning_bloc_final.dart

import 'dart:async';
import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:geolocator/geolocator.dart';

import '../../data/models/date_planning_models.dart';
import '../../domain/repository/abstract_repo.dart';
import 'date_planning_event.dart';
import 'date_planning_state.dart';

class DatePlanningBloc extends Bloc<DatePlanningEvent, DatePlanningState> {
  final DateRepository _repository;

  DatePlanningBloc(this._repository) : super(DatePlanningInitial()) {
    on<LoadDatePlanningDataEvent>(_onLoadDatePlanningData);
    on<LoadDatePlanningDataForRequestEvent>(_onLoadDatePlanningDataForRequest);
    on<AddLocationDateTimeEvent>(_onAddLocationDateTime);
    on<RemoveLocationDateTimeEvent>(_onRemoveLocationDateTime);
    on<SelectBudgetEvent>(_onSelectBudget);
    on<SelectPaymentMethodEvent>(_onSelectPaymentMethod);
    on<ProcessPaymentEvent>(_onProcessPayment);
    on<SubmitDateRequestEvent>(_onSubmitDateRequest);
    on<ResetDatePlanningEvent>(_onReset);

    on<FetchBudgetRangesEvent>(_onFetchBudgetRanges); // Add this
    on<CheckUserLocationEvent>(_onCheckUserLocation);
  }

  FutureOr<void> _onLoadDatePlanningData(
    LoadDatePlanningDataEvent event,
    Emitter<DatePlanningState> emit,
  ) async {
    try {
      emit(DatePlanningLoading());

      final results = await Future.wait([
        _repository.getUserProfile(),
        _repository.getLocations(),
      ]);

      final userProfileResponse = results[0] as UserProfileResponse;
      final locationsResponse = results[1] as List<DateLocation>;

      // Initialize with default location (will be updated by location check)
      emit(
        DatePlanningDataLoaded(
          currentUser: userProfileResponse.data,
          requestedUserId: event.requestedUserId,
          availableLocations: locationsResponse,
          isInNigeria: false, // Will be updated
          isCheckingLocation: true,
        ),
      );

      // Trigger location check
      add(const CheckUserLocationEvent());
    } catch (e, stack) {
      log('Load date planning data error: ${e.toString()}');
      log(stack.toString());
      emit(DatePlanningError(e.toString()));
    }
  }

  FutureOr<void> _onLoadDatePlanningDataForRequest(
    LoadDatePlanningDataForRequestEvent event,
    Emitter<DatePlanningState> emit,
  ) async {
    try {
      emit(DatePlanningLoading());

      // Fetch user profile and locations in parallel
      final results = await Future.wait([
        _repository.getUserProfile(),
        _repository.getLocations(),
      ]);

      final userProfileResponse = results[0] as UserProfileResponse;
      final locationsResponse = results[1] as List<DateLocation>;

      // Determine if user is in Nigeria
      final isInNigeria = _isUserInNigeria(userProfileResponse.data);

      emit(
        DatePlanningDataLoaded(
          currentUser: userProfileResponse.data,
          requestedUserId: event.requestedUserId,
          requestId: event.requestId,
          availableLocations: locationsResponse,
          isInNigeria: isInNigeria,
        ),
      );
    } catch (e, stack) {
      log('Load date planning data for request error: ${e.toString()}');
      log(stack.toString());
      emit(DatePlanningError(e.toString()));
    }
  }

  bool _isUserInNigeria(UserProfile user) {
    // Check if user's address contains Nigeria-related location
    final address = user.address.address?.toLowerCase() ?? '';

    // List of Nigerian states and major cities
    final nigerianLocations = [
      'nigeria',
      'lagos',
      'abuja',
      'kano',
      'ibadan',
      'port harcourt',
      'kaduna',
      'benin',
      'maiduguri',
      'zaria',
      'aba',
      'jos',
      'ilorin',
      'oyo',
      'enugu',
      'abeokuta',
      'akure',
      'owerri',
      'warri',
      'calabar',
    ];

    return nigerianLocations.any((location) => address.contains(location));
  }

  FutureOr<void> _onAddLocationDateTime(
    AddLocationDateTimeEvent event,
    Emitter<DatePlanningState> emit,
  ) async {
    if (state is DatePlanningDataLoaded) {
      final currentState = state as DatePlanningDataLoaded;

      // Check if already has 3 locations
      if (currentState.selectedLocationDateTimes.length >= 3) {
        emit(
          const DatePlanningError('You can only select up to 3 date options'),
        );
        emit(currentState);
        return;
      }

      // Check if location already added
      if (currentState.selectedLocationDateTimes.any(
        (selection) => selection.location.id == event.selection.location.id,
      )) {
        emit(
          const DatePlanningError('This location has already been selected'),
        );
        emit(currentState);
        return;
      }

      final updatedSelections = List<LocationDateTimeSelection>.from(
        currentState.selectedLocationDateTimes,
      )..add(event.selection);

      emit(currentState.copyWith(selectedLocationDateTimes: updatedSelections));
    }
  }

  FutureOr<void> _onRemoveLocationDateTime(
    RemoveLocationDateTimeEvent event,
    Emitter<DatePlanningState> emit,
  ) async {
    if (state is DatePlanningDataLoaded) {
      final currentState = state as DatePlanningDataLoaded;

      final updatedSelections = currentState.selectedLocationDateTimes
          .where((selection) => selection.location.id != event.locationId)
          .toList();

      emit(currentState.copyWith(selectedLocationDateTimes: updatedSelections));
    }
  }

  FutureOr<void> _onSelectBudget(
    SelectBudgetEvent event,
    Emitter<DatePlanningState> emit,
  ) async {
    if (state is DatePlanningDataLoaded) {
      final currentState = state as DatePlanningDataLoaded;
      emit(currentState.copyWith(selectedBudget: event.budget));
    }
  }

  FutureOr<void> _onSelectPaymentMethod(
    SelectPaymentMethodEvent event,
    Emitter<DatePlanningState> emit,
  ) async {
    if (state is DatePlanningDataLoaded) {
      final currentState = state as DatePlanningDataLoaded;
      emit(currentState.copyWith(selectedPaymentMethod: event.paymentMethod));
    }
  }

  FutureOr<void> _onProcessPayment(
    ProcessPaymentEvent event,
    Emitter<DatePlanningState> emit,
  ) async {
    if (state is! DatePlanningDataLoaded) return;

    final currentState = state as DatePlanningDataLoaded;

    try {
      emit(ProcessingPayment(event.paymentGateway));

      // If wallet payment, skip payment gateway and submit directly
      if (event.paymentMethod == 'wallet') {
        add(const SubmitDateRequestEvent());
        return;
      }

      log('Payment gateway selected: ${event.paymentGateway}');

      // Return to loaded state for payment UI to show
      emit(currentState.copyWith(selectedPaymentMethod: event.paymentMethod));
    } catch (e, stack) {
      log('Process payment error: ${e.toString()}');
      log(stack.toString());
      emit(PaymentFailed(e.toString()));

      // Return to previous state after error
      emit(currentState);
    }
  }

  FutureOr<void> _onSubmitDateRequest(
    SubmitDateRequestEvent event,
    Emitter<DatePlanningState> emit,
  ) async {
    if (state is! DatePlanningDataLoaded) return;

    final currentState = state as DatePlanningDataLoaded;

    try {
      // Validate exactly 3 selections
      if (currentState.selectedLocationDateTimes.length != 3) {
        emit(
          const DatePlanningError(
            'Please select exactly 3 location, date and time options',
          ),
        );
        emit(currentState);
        return;
      }

      // Validate budget selected
      if (currentState.selectedBudget == null) {
        emit(const DatePlanningError('Please select a budget'));
        emit(currentState);
        return;
      }

      // Validate payment method selected
      if (currentState.selectedPaymentMethod == null) {
        emit(const DatePlanningError('Please select a payment method'));
        emit(currentState);
        return;
      }

      emit(DatePlanningLoading());

      // Determine payment gateway based on location
      final paymentGateway = currentState.isInNigeria ? 'paystack' : 'stripe';

      // Build the request with new structure - now with requester_options array
      final dateRequest = DateRequest(
        requestInitiatorType: 'requester',
        budget: currentState.selectedBudget!.rangeText,
        paymentMethod: currentState.selectedPaymentMethod!,
        requestedId: currentState.requestedUserId,
        requesterOptions:
            currentState.selectedLocationDateTimes, // All 3 selections
        paymentGateway: paymentGateway,
      );

      log('Submitting date request: ${dateRequest.toJson()}');

      // Submit the date request
      final response = await _repository.submitDateRequest(dateRequest);

      if (response.status == 201 || response.status == 200) {
        // Check if payment is required (card payment)
        if (currentState.selectedPaymentMethod == 'card' &&
            response.data?.paymentData != null) {
          // Emit state with payment data to trigger payment flow
          emit(
            DateRequestSubmittedAwaitingPayment(
              message: response.message,
              paymentData: response.data!.paymentData!,
            ),
          );
        } else {
          // Wallet payment - completed immediately
          emit(DateRequestSubmitted(response.message));
        }
      } else {
        emit(DatePlanningError(response.message));
        emit(currentState);
      }
    } catch (e, stack) {
      log('Submit date request error: ${e.toString()}');
      log(stack.toString());
      emit(DatePlanningError(e.toString()));
      emit(currentState);
    }
  }

  FutureOr<void> _onCheckUserLocation(
    CheckUserLocationEvent event,
    Emitter<DatePlanningState> emit,
  ) async {
    if (state is! DatePlanningDataLoaded) return;

    final currentState = state as DatePlanningDataLoaded;

    try {
      emit(
        currentState.copyWith(isCheckingLocation: true, locationError: null),
      );

      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        log('⚠️ Location services are disabled');
        emit(
          currentState.copyWith(
            isCheckingLocation: false,
            locationCheckAttempts: currentState.locationCheckAttempts + 1,
            locationError:
                'Location services are disabled. Please enable location services.',
          ),
        );
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          log('⚠️ Location permission denied');
          emit(
            currentState.copyWith(
              isCheckingLocation: false,
              locationCheckAttempts: currentState.locationCheckAttempts + 1,
              locationError:
                  'Location permission denied. Please grant location access.',
            ),
          );
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        log('⚠️ Location permission permanently denied');
        emit(
          currentState.copyWith(
            isCheckingLocation: false,
            locationCheckAttempts: currentState.locationCheckAttempts + 1,
            locationError:
                'Location permission permanently denied. Please enable it in settings.',
          ),
        );
        return;
      }

      Position? position;
      int retryCount = 0;
      const maxRetries = 3;

      while (position == null && retryCount < maxRetries) {
        try {
          position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.low,
            timeLimit: const Duration(seconds: 10),
          );
        } catch (e) {
          retryCount++;
          log('⚠️ Location attempt $retryCount failed: $e');
          if (retryCount < maxRetries) {
            await Future.delayed(Duration(seconds: retryCount * 2));
          }
        }
      }

      if (position == null) {
        log('⚠️ Failed to get location after $maxRetries attempts');
        emit(
          currentState.copyWith(
            isCheckingLocation: false,
            locationCheckAttempts: currentState.locationCheckAttempts + 1,
            locationError: 'Unable to determine your location. Retrying...',
          ),
        );
        return;
      }

      final bool isInNigeria =
          position.latitude >= 4.0 &&
          position.latitude <= 14.0 &&
          position.longitude >= 3.0 &&
          position.longitude <= 15.0;

      log('📍 User location: ${position.latitude}, ${position.longitude}');
      log(
        '✅ Location detected: ${isInNigeria ? "Nigeria (₦)" : "International (€)"}',
      );

      emit(
        currentState.copyWith(
          isInNigeria: isInNigeria,
          isCheckingLocation: false,
          locationCheckAttempts: 0,
          locationError: null,
        ),
      );

      // Auto-fetch budget ranges
      add(const FetchBudgetRangesEvent());
    } catch (e, stack) {
      log('❌ Location check error: $e');
      log(stack.toString());

      emit(
        currentState.copyWith(
          isCheckingLocation: false,
          locationCheckAttempts: currentState.locationCheckAttempts + 1,
          locationError: 'Error detecting location: ${e.toString()}',
        ),
      );
    }
  }

  FutureOr<void> _onFetchBudgetRanges(
    FetchBudgetRangesEvent event,
    Emitter<DatePlanningState> emit,
  ) async {
    if (state is! DatePlanningDataLoaded) return;

    final currentState = state as DatePlanningDataLoaded;

    try {
      emit(currentState.copyWith(isLoadingBudgets: true));

      final type = currentState.isInNigeria ? 'local' : 'international';
      log('📊 Fetching budget ranges for type: $type');

      final response = await _repository.fetchBudgetRanges(type: type);

      if (response.status == 200 && response.data != null) {
        emit(
          currentState.copyWith(
            budgetRanges: response.data!.ranges,
            isLoadingBudgets: false,
          ),
        );
        log('✅ Budget ranges fetched: ${response.data!.ranges.length} ranges');
      } else {
        emit(currentState.copyWith(isLoadingBudgets: false));
        log('❌ Failed to fetch budget ranges: ${response.message}');
      }
    } catch (e, stack) {
      log('❌ Fetch budget ranges error: $e');
      log(stack.toString());
      emit(currentState.copyWith(isLoadingBudgets: false));
    }
  }

  FutureOr<void> _onReset(
    ResetDatePlanningEvent event,
    Emitter<DatePlanningState> emit,
  ) async {
    emit(DatePlanningInitial());
  }
}
