// part of 'date_planning_bloc.dart';

import 'package:equatable/equatable.dart';

import '../../data/models/date_planning_models.dart';

abstract class DatePlanningState extends Equatable {
  const DatePlanningState();

  @override
  List<Object?> get props => [];
}

class DatePlanningInitial extends DatePlanningState {}

class DatePlanningLoading extends DatePlanningState {}

// Update in date_planning_state.dart

class DatePlanningDataLoaded extends DatePlanningState {
  final UserProfile currentUser;
  final int requestedUserId;
  final int? requestId;
  final List<DateLocation> availableLocations;
  final List<LocationDateTimeSelection> selectedLocationDateTimes;
  final BudgetRange? selectedBudget;
  final String? selectedPaymentMethod;
  final bool isInNigeria;
  final List<BudgetRangeFromApi> budgetRanges; // Add this
  final bool isLoadingBudgets; // Add this
  final bool isCheckingLocation; // Add this
  final int locationCheckAttempts; // Add this
  final String? locationError; // Add this

  const DatePlanningDataLoaded({
    required this.currentUser,
    required this.requestedUserId,
    this.requestId,
    required this.availableLocations,
    this.selectedLocationDateTimes = const [],
    this.selectedBudget,
    this.selectedPaymentMethod,
    required this.isInNigeria,
    this.budgetRanges = const [],
    this.isLoadingBudgets = false,
    this.isCheckingLocation = false,
    this.locationCheckAttempts = 0,
    this.locationError,
  });

  bool get canProceedFromLocations => selectedLocationDateTimes.isNotEmpty;
  bool get canProceedFromBudget => selectedBudget != null;
  bool get canProceedToPayment =>
      selectedLocationDateTimes.isNotEmpty && selectedBudget != null;

  DatePlanningDataLoaded copyWith({
    UserProfile? currentUser,
    int? requestedUserId,
    int? requestId,
    List<DateLocation>? availableLocations,
    List<LocationDateTimeSelection>? selectedLocationDateTimes,
    BudgetRange? selectedBudget,
    String? selectedPaymentMethod,
    bool? isInNigeria,
    List<BudgetRangeFromApi>? budgetRanges,
    bool? isLoadingBudgets,
    bool? isCheckingLocation,
    int? locationCheckAttempts,
    String? locationError,
  }) {
    return DatePlanningDataLoaded(
      currentUser: currentUser ?? this.currentUser,
      requestedUserId: requestedUserId ?? this.requestedUserId,
      requestId: requestId ?? this.requestId,
      availableLocations: availableLocations ?? this.availableLocations,
      selectedLocationDateTimes:
          selectedLocationDateTimes ?? this.selectedLocationDateTimes,
      selectedBudget: selectedBudget ?? this.selectedBudget,
      selectedPaymentMethod:
          selectedPaymentMethod ?? this.selectedPaymentMethod,
      isInNigeria: isInNigeria ?? this.isInNigeria,
      budgetRanges: budgetRanges ?? this.budgetRanges,
      isLoadingBudgets: isLoadingBudgets ?? this.isLoadingBudgets,
      isCheckingLocation: isCheckingLocation ?? this.isCheckingLocation,
      locationCheckAttempts:
          locationCheckAttempts ?? this.locationCheckAttempts,
      locationError: locationError ?? this.locationError,
    );
  }

  @override
  List<Object?> get props => [
    currentUser,
    requestedUserId,
    requestId,
    availableLocations,
    selectedLocationDateTimes,
    selectedBudget,
    selectedPaymentMethod,
    isInNigeria,
    budgetRanges,
    isLoadingBudgets,
    isCheckingLocation,
    locationCheckAttempts,
    locationError,
  ];
}

class DatePlanningError extends DatePlanningState {
  final String message;

  const DatePlanningError(this.message);

  @override
  List<Object?> get props => [message];
}

class ProcessingPayment extends DatePlanningState {
  final String paymentGateway;

  const ProcessingPayment(this.paymentGateway);

  @override
  List<Object?> get props => [paymentGateway];
}

class PaymentFailed extends DatePlanningState {
  final String message;

  const PaymentFailed(this.message);

  @override
  List<Object?> get props => [message];
}

class DateRequestSubmitted extends DatePlanningState {
  final String message;

  const DateRequestSubmitted(this.message);

  @override
  List<Object?> get props => [message];
}

class DateRequestSubmittedAwaitingPayment extends DatePlanningState {
  final String message;
  final Map<String, dynamic> paymentData;

  const DateRequestSubmittedAwaitingPayment({
    required this.message,
    required this.paymentData,
  });

  @override
  List<Object?> get props => [message, paymentData];
}
