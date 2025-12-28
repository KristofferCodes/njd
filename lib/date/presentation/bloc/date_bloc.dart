// lib/features/date/presentation/bloc/date_bloc.dart

import 'dart:async';
import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../../data/models/date_models.dart';
import '../../data/models/date_response_model.dart';
import '../../domain/repository/repo.dart';

part 'date_event.dart';
part 'date_state.dart';

class DateRequestBloc extends Bloc<DateRequestEvent, DateRequestState> {
  final DateRequestRepository _repository;
  String _currentFilter = 'upcoming';

  DateRequestBloc(this._repository) : super(DateRequestInitial()) {
    // Phase 1: Date Request Management
    on<FetchDateRequestsEvent>(_mapFetchDateRequestsEventToState);
    on<RefreshDateRequestsEvent>(_mapRefreshDateRequestsEventToState);
    on<SwitchDateTabEvent>(_mapSwitchDateTabEventToState);
    on<SubmitDateMetadataEvent>(_mapSubmitDateMetadataEventToState);
    on<RejectDateRequestEvent>(_mapRejectDateRequestEventToState);

    // Phase 2: Date Response Flow
    on<LoadRequestResponseDataEvent>(_onLoadRequestResponseData);
    on<SelectLocationOptionEvent>(_onSelectLocationOption);
    on<SelectBudgetEvent>(_onSelectBudget);
    on<SelectPaymentMethodEvent>(_onSelectPaymentMethod);
    on<SubmitDateResponseEvent>(_onSubmitDateResponse);
    on<FinalizeRequestResponseEvent>(_onFinalizeRequestResponse);

    on<FetchBudgetRangesEvent>(_onFetchBudgetRanges);
    on<CheckUserLocationEvent>(_onCheckUserLocation);
  }

  // ===== PHASE 1: DATE REQUEST MANAGEMENT HANDLERS =====

  FutureOr<void> _mapFetchDateRequestsEventToState(
    FetchDateRequestsEvent event,
    Emitter<DateRequestState> emit,
  ) async {
    try {
      emit(DateRequestLoadingState());

      final filter = event.filter ?? _currentFilter;
      _currentFilter = filter;

      final response = await _repository.fetchDateRequests(status: filter);

      if (response.status == 200 && response.data != null) {
        emit(
          DateRequestLoadedState(
            dateRequests: response.data!.dateRequests,
            currentFilter: filter,
            total: response.data!.total,
          ),
        );
        log("Date requests fetched successfully");
      } else {
        final errorMessage = response.error.isNotEmpty
            ? response.error.first.toString()
            : response.message.isNotEmpty
            ? response.message
            : 'Failed to fetch date requests';
        emit(DateRequestErrorState(error: errorMessage));
      }
    } catch (e, stack) {
      log("Fetch date requests error: ${e.toString()}");
      log(stack.toString());
      emit(DateRequestErrorState(error: e.toString()));
    }
  }

  FutureOr<void> _mapRefreshDateRequestsEventToState(
    RefreshDateRequestsEvent event,
    Emitter<DateRequestState> emit,
  ) async {
    try {
      final filter = event.filter ?? _currentFilter;
      _currentFilter = filter;

      final response = await _repository.fetchDateRequests(status: filter);

      if (response.status == 200 && response.data != null) {
        emit(
          DateRequestLoadedState(
            dateRequests: response.data!.dateRequests,
            currentFilter: filter,
            total: response.data!.total,
          ),
        );
        log("Date requests refreshed successfully");
      } else {
        final errorMessage = response.error.isNotEmpty
            ? response.error.first.toString()
            : response.message.isNotEmpty
            ? response.message
            : 'Failed to refresh date requests';
        emit(DateRequestErrorState(error: errorMessage));
      }
    } catch (e, stack) {
      log("Refresh date requests error: ${e.toString()}");
      log(stack.toString());
      emit(DateRequestErrorState(error: e.toString()));
    }
  }

  FutureOr<void> _mapSwitchDateTabEventToState(
    SwitchDateTabEvent event,
    Emitter<DateRequestState> emit,
  ) async {
    try {
      emit(DateRequestLoadingState());

      _currentFilter = event.status;

      final response = await _repository.fetchDateRequests(
        status: event.status,
      );

      if (response.status == 200 && response.data != null) {
        emit(
          DateRequestLoadedState(
            dateRequests: response.data!.dateRequests,
            currentFilter: event.status,
            total: response.data!.total,
          ),
        );
        log("Switched to ${event.status} tab successfully");
      } else {
        final errorMessage = response.error.isNotEmpty
            ? response.error.first.toString()
            : response.message.isNotEmpty
            ? response.message
            : 'Failed to fetch date requests';
        emit(DateRequestErrorState(error: errorMessage));
      }
    } catch (e, stack) {
      log("Switch date tab error: ${e.toString()}");
      log(stack.toString());
      emit(DateRequestErrorState(error: e.toString()));
    }
  }

  FutureOr<void> _mapSubmitDateMetadataEventToState(
    SubmitDateMetadataEvent event,
    Emitter<DateRequestState> emit,
  ) async {
    try {
      emit(DateRequestLoadingState());

      final response = await _repository.submitDateMetadata(
        dateRequestId: event.dateRequestId,
        arrivalTime: event.arrivalTime,
        departureTime: event.departureTime,
        rating: event.rating,
        comment: event.comment,
      );

      if (response.status == 200 || response.status == 201) {
        emit(DateMetadataSubmittedState());
        log("Date metadata submitted successfully");
      } else {
        final errorMessage = response.error.isNotEmpty
            ? response.error.first.toString()
            : response.message.isNotEmpty
            ? response.message
            : 'Failed to submit date metadata';
        emit(DateRequestErrorState(error: errorMessage));
      }
    } catch (e, stack) {
      log("Submit date metadata error: ${e.toString()}");
      log(stack.toString());
      emit(DateRequestErrorState(error: e.toString()));
    }
  }

  FutureOr<void> _mapRejectDateRequestEventToState(
    RejectDateRequestEvent event,
    Emitter<DateRequestState> emit,
  ) async {
    try {
      emit(DateRequestLoadingState());

      final response = await _repository.rejectDateRequest(
        dateRequestId: event.dateRequestId,
      );

      if (response.status == 200 || response.status == 201) {
        emit(DateRequestRejectedState());
        log("Date request rejected successfully");

        // Refresh the list after rejection
        add(FetchDateRequestsEvent(filter: _currentFilter));
      } else {
        final errorMessage = response.error.isNotEmpty
            ? response.error.first.toString()
            : response.message.isNotEmpty
            ? response.message
            : 'Failed to reject date request';
        emit(DateRequestErrorState(error: errorMessage));
      }
    } catch (e, stack) {
      log("Reject date request error: ${e.toString()}");
      log(stack.toString());
      emit(DateRequestErrorState(error: e.toString()));
    }
  }

  // ===== PHASE 2: DATE RESPONSE FLOW HANDLERS =====

  FutureOr<void> _onLoadRequestResponseData(
    LoadRequestResponseDataEvent event,
    Emitter<DateRequestState> emit,
  ) async {
    try {
      emit(DateRequestLoadingState());

      final data = await _repository.getLocationsAndProfile();
      final profile = data['profile'];
      final locations = List<Map<String, dynamic>>.from(data['locations']);

      // Extract wallet balance and convert to double
      final walletBalance = profile['wallet_balance'] is int
          ? (profile['wallet_balance'] as int).toDouble()
          : (profile['wallet_balance'] ?? 0.0) as double;

      // Initialize state WITHOUT determining location here
      // We'll determine location separately
      emit(
        DateResponsePlanningState(
          requestId: event.requestId,
          requestedUserId: event.requestedUserId,
          availableLocations: locations,
          isInNigeria:
              false, // Default to false, will be updated by location check
          walletBalance: walletBalance,
          isCheckingLocation: true, // Start checking immediately
        ),
      );

      log('Request response data loaded successfully');
      log('Wallet balance: $walletBalance');

      // Trigger location check
      add(CheckUserLocationEvent());
    } catch (e, stack) {
      log('Load request response data error: $e');
      log(stack.toString());
      emit(DateRequestErrorState(error: e.toString()));
    }
  }

  FutureOr<void> _onSelectLocationOption(
    SelectLocationOptionEvent event,
    Emitter<DateRequestState> emit,
  ) {
    if (state is DateResponsePlanningState) {
      final currentState = state as DateResponsePlanningState;

      emit(currentState.copyWith(selectedOption: event.option));

      log('Location option selected:');
      log('  - Location: ${event.option.locationName}');
      log('  - Date: ${event.option.date}');
      log('  - Time: ${event.option.time}');
    }
  }

  // FutureOr<void> _onSelectBudget(
  //   SelectBudgetEvent event,
  //   Emitter<DateRequestState> emit,
  // ) {
  //   if (state is DateResponsePlanningState) {
  //     final currentState = state as DateResponsePlanningState;

  //     emit(currentState.copyWith(selectedBudget: event.budget));

  //     log('Budget selected: ${event.budget}');
  //   }
  // }

  FutureOr<void> _onSelectPaymentMethod(
    SelectPaymentMethodEvent event,
    Emitter<DateRequestState> emit,
  ) {
    if (state is DateResponsePlanningState) {
      final currentState = state as DateResponsePlanningState;

      emit(currentState.copyWith(selectedPaymentMethod: event.paymentMethod));

      log('Payment method selected: ${event.paymentMethod}');
    }
  }

  FutureOr<void> _onSubmitDateResponse(
    SubmitDateResponseEvent event,
    Emitter<DateRequestState> emit,
  ) async {
    if (state is! DateResponsePlanningState) {
      log('ERROR: Cannot submit - not in DateResponsePlanningState');
      return;
    }

    final current = state as DateResponsePlanningState;

    // Validate that all required fields are selected
    if (current.selectedOption == null ||
        current.selectedBudget == null ||
        current.selectedPaymentMethod == null) {
      emit(
        DateRequestErrorState(
          error: 'Please complete all selections before proceeding',
        ),
      );
      log('ERROR: Missing required selections');
      log('  - Option: ${current.selectedOption != null}');
      log('  - Budget: ${current.selectedBudget != null}');
      log('  - Payment: ${current.selectedPaymentMethod != null}');
      return;
    }

    try {
      emit(DateRequestLoadingState());

      // Build the request payload in the correct format
      final requestData = {
        'request_initiator_type': 'requested',
        'budget': current.selectedBudget!,
        'payment_method': current.selectedPaymentMethod!,
        'request_id': current.requestId,
        'selected_option': current.selectedOption!
            .toSubmissionFormat(), // Use the model method
        'payment_gateway': current.isInNigeria ? 'paystack' : 'stripe',
      };

      log('========================================');
      log('Submitting date response with payload:');
      log('Request ID: ${current.requestId}');
      log('Budget: ${current.selectedBudget}');
      log('Payment Method: ${current.selectedPaymentMethod}');
      log('Location ID: ${current.selectedOption!.locationId}');
      log('Location Name: ${current.selectedOption!.locationName}');
      log('Date: ${current.selectedOption!.date}');
      log('Time: ${current.selectedOption!.time}');
      log('Payment Gateway: ${current.isInNigeria ? 'paystack' : 'stripe'}');
      log('========================================');

      // If wallet payment, submit directly
      if (current.selectedPaymentMethod == 'wallet') {
        log('Processing wallet payment...');

        final response = await _repository.submitDateResponse(requestData);

        if (response.status == 200 || response.status == 201) {
          emit(
            DateResponseSubmittedState(
              message: response.message,
              paymentData: null,
            ),
          );
          log('✅ Date response submitted successfully via wallet');
        } else {
          emit(DateRequestErrorState(error: response.message));
          log('❌ Date response submission failed: ${response.message}');
        }
      } else {
        // Card payment - get payment data first
        log('Processing card payment...');

        final response = await _repository.submitDateResponse(requestData);

        if (response.status == 200 || response.status == 201) {
          if (response.data != null && response.data!['payment_data'] != null) {
            // Emit state with payment data to trigger payment gateway
            emit(
              DateResponseAwaitingPaymentState(
                message: response.message,
                paymentData: response.data!['payment_data'],
                requestData: requestData,
              ),
            );
            log('✅ Payment data received, awaiting payment completion');
          } else {
            // No payment needed (shouldn't happen for card payment)
            emit(
              DateResponseSubmittedState(
                message: response.message,
                paymentData: null,
              ),
            );
            log('✅ Date response submitted without payment required');
          }
        } else {
          emit(DateRequestErrorState(error: response.message));
          log('❌ Date response submission failed: ${response.message}');
        }
      }
    } catch (e, stack) {
      log('❌ Submit date response error: $e');
      log(stack.toString());
      emit(DateRequestErrorState(error: e.toString()));
    }
  }

  FutureOr<void> _onFinalizeRequestResponse(
    FinalizeRequestResponseEvent event,
    Emitter<DateRequestState> emit,
  ) async {
    try {
      emit(DateRequestLoadingState());

      log('========================================');
      log('Finalizing date response after payment');
      log('Payment Reference: ${event.paymentReference}');
      log('========================================');

      // Payment was successful, finalize the request
      // The backend should handle payment verification via webhook
      emit(
        DateResponseSubmittedState(
          message: 'Payment successful! Date response submitted.',
          paymentData: null,
        ),
      );

      log('✅ Date response finalized after successful payment');
    } catch (e, stack) {
      log('❌ Finalize request response error: $e');
      log(stack.toString());
      emit(DateRequestErrorState(error: e.toString()));
    }
  }

  FutureOr<void> _onFetchBudgetRanges(
    FetchBudgetRangesEvent event,
    Emitter<DateRequestState> emit,
  ) async {
    if (state is! DateResponsePlanningState) return;

    final currentState = state as DateResponsePlanningState;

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

  // Update _onSelectBudget to store the budget range ID
  FutureOr<void> _onSelectBudget(
    SelectBudgetEvent event,
    Emitter<DateRequestState> emit,
  ) {
    if (state is DateResponsePlanningState) {
      final currentState = state as DateResponsePlanningState;

      emit(currentState.copyWith(selectedBudget: event.budget));

      log('Budget selected: ${event.budget}');
    }
  }

  FutureOr<void> _onCheckUserLocation(
    CheckUserLocationEvent event,
    Emitter<DateRequestState> emit,
  ) async {
    if (state is! DateResponsePlanningState) return;

    final currentState = state as DateResponsePlanningState;

    try {
      emit(
        currentState.copyWith(isCheckingLocation: true, locationError: null),
      );

      // Check if location services are enabled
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

      // Check location permissions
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

      // Get current position with timeout and retry logic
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

      // Check if user is in Nigeria (latitude: 4° to 14° N, longitude: 3° to 15° E)
      final bool isInNigeria =
          position.latitude >= 4.0 &&
          position.latitude <= 14.0 &&
          position.longitude >= 3.0 &&
          position.longitude <= 15.0;

      log('📍 User location: ${position.latitude}, ${position.longitude}');
      log(
        '✅ Location detected: ${isInNigeria ? "Nigeria (₦)" : "International (€)"}',
      );

      // Update state with location info
      emit(
        currentState.copyWith(
          isInNigeria: isInNigeria,
          isCheckingLocation: false,
          locationCheckAttempts: 0,
          locationError: null,
        ),
      );

      // Auto-fetch budget ranges after successful location detection
      add(FetchBudgetRangesEvent());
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
}
