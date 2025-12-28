part of 'date_bloc.dart';

@immutable
abstract class DateRequestState extends Equatable {}

class DateRequestInitial extends DateRequestState {
  @override
  List<Object?> get props => [];
}

class DateRequestLoadingState extends DateRequestState {
  @override
  List<Object?> get props => [];
}

class DateRequestLoadedState extends DateRequestState {
  final List<DateRequest> dateRequests;
  final String currentFilter;
  final int total;

  DateRequestLoadedState({
    required this.dateRequests,
    required this.currentFilter,
    required this.total,
  });

  @override
  List<Object?> get props => [dateRequests, currentFilter, total];
}

class DateRequestErrorState extends DateRequestState {
  final String error;

  DateRequestErrorState({required this.error});

  @override
  List<Object?> get props => [error];
}

// Add to date_state.dart
class DateMetadataSubmittedState extends DateRequestState {
  @override
  List<Object?> get props => [];
}

class DateRequestRejectedState extends DateRequestState {
  @override
  List<Object?> get props => [];
}

// Add this new state

// class DateResponsePlanningState extends DateRequestState {
//   final int requestId;
//   final int requestedUserId;
//   final List<Map<String, dynamic>> availableLocations;
//   final List<Map<String, dynamic>> selectedLocations;
//   final String? selectedBudget;
//   final List<Map<String, String>> selectedDateTimes;
//   final String? selectedPaymentMethod;
//   final bool isInNigeria;
//   final int walletBalance;

//   DateResponsePlanningState({
//     required this.requestId,
//     required this.requestedUserId,
//     required this.availableLocations,
//     this.selectedLocations = const [],
//     this.selectedBudget,
//     this.selectedDateTimes = const [],
//     this.selectedPaymentMethod,
//     required this.isInNigeria,
//     required this.walletBalance,
//   });

//   DateResponsePlanningState copyWith({
//     List<Map<String, dynamic>>? selectedLocations,
//     String? selectedBudget,
//     List<Map<String, String>>? selectedDateTimes,
//     String? selectedPaymentMethod,
//   }) {
//     return DateResponsePlanningState(
//       requestId: requestId,
//       requestedUserId: requestedUserId,
//       availableLocations: availableLocations,
//       selectedLocations: selectedLocations ?? this.selectedLocations,
//       selectedBudget: selectedBudget ?? this.selectedBudget,
//       selectedDateTimes: selectedDateTimes ?? this.selectedDateTimes,
//       selectedPaymentMethod:
//           selectedPaymentMethod ?? this.selectedPaymentMethod,
//       isInNigeria: isInNigeria,
//       walletBalance: walletBalance,
//     );
//   }

//   bool get canProceedFromLocations => selectedLocations.length == 3;
//   bool get canProceedFromBudget => selectedBudget != null;
//   bool get canProceedFromDateTime => selectedDateTimes.length == 3;
//   bool get canSubmit =>
//       selectedLocations.length == 3 &&
//       selectedBudget != null &&
//       selectedDateTimes.length == 3 &&
//       selectedPaymentMethod != null;

//   @override
//   List<Object?> get props => [
//     requestId,
//     requestedUserId,
//     availableLocations,
//     selectedLocations,
//     selectedBudget,
//     selectedDateTimes,
//     selectedPaymentMethod,
//     isInNigeria,
//     walletBalance,
//   ];
// }

class DateResponseSubmittedState extends DateRequestState {
  final String message;
  final Map<String, dynamic>? paymentData;

  DateResponseSubmittedState({required this.message, this.paymentData});

  @override
  List<Object?> get props => [message, paymentData];
}

class DateResponseAwaitingPaymentState extends DateRequestState {
  final String message;
  final Map<String, dynamic> paymentData;
  final Map<String, dynamic> requestData; // Store this to submit after payment

  DateResponseAwaitingPaymentState({
    required this.message,
    required this.paymentData,
    required this.requestData,
  });

  @override
  List<Object?> get props => [message, paymentData, requestData];
}

// class DateResponsePlanningState extends DateRequestState {
//   final int requestId;
//   final int requestedUserId;
//   final List<Map<String, dynamic>> availableLocations;
//   final bool isInNigeria;
//   final double walletBalance;

//   // NEW: Single selected option instead of arrays
//   final DateResponseOption? selectedOption;
//   final String? selectedBudget;
//   final String? selectedPaymentMethod;

//   DateResponsePlanningState({
//     required this.requestId,
//     required this.requestedUserId,
//     required this.availableLocations,
//     required this.isInNigeria,
//     required this.walletBalance,
//     this.selectedOption,
//     this.selectedBudget,
//     this.selectedPaymentMethod,
//   });

//   DateResponsePlanningState copyWith({
//     int? requestId,
//     int? requestedUserId,
//     List<Map<String, dynamic>>? availableLocations,
//     bool? isInNigeria,
//     double? walletBalance,
//     DateResponseOption? selectedOption,
//     String? selectedBudget,
//     String? selectedPaymentMethod,
//   }) {
//     return DateResponsePlanningState(
//       requestId: requestId ?? this.requestId,
//       requestedUserId: requestedUserId ?? this.requestedUserId,
//       availableLocations: availableLocations ?? this.availableLocations,
//       isInNigeria: isInNigeria ?? this.isInNigeria,
//       walletBalance: walletBalance ?? this.walletBalance,
//       selectedOption: selectedOption ?? this.selectedOption,
//       selectedBudget: selectedBudget ?? this.selectedBudget,
//       selectedPaymentMethod:
//           selectedPaymentMethod ?? this.selectedPaymentMethod,
//     );
//   }

//   // Updated validation
//   bool get canSubmit =>
//       selectedOption != null &&
//       selectedBudget != null &&
//       selectedPaymentMethod != null;

//   @override
//   List<Object?> get props => [
//     requestId,
//     requestedUserId,
//     availableLocations,
//     isInNigeria,
//     walletBalance,
//     selectedOption,
//     selectedBudget,
//     selectedPaymentMethod,
//   ];
// }

// Update DateResponsePlanningState in date_state.dart

// Update in date_state.dart

class DateResponsePlanningState extends DateRequestState {
  final int requestId;
  final int requestedUserId;
  final List<Map<String, dynamic>> availableLocations;
  final bool isInNigeria;
  final double walletBalance;
  final List<BudgetRange> budgetRanges;
  final bool isLoadingBudgets;
  final bool isCheckingLocation; // Add this
  final int locationCheckAttempts; // Add this
  final String? locationError; // Add this

  final DateResponseOption? selectedOption;
  final String? selectedBudget;
  final String? selectedPaymentMethod;

  DateResponsePlanningState({
    required this.requestId,
    required this.requestedUserId,
    required this.availableLocations,
    required this.isInNigeria,
    required this.walletBalance,
    this.budgetRanges = const [],
    this.isLoadingBudgets = false,
    this.isCheckingLocation = false,
    this.locationCheckAttempts = 0,
    this.locationError,
    this.selectedOption,
    this.selectedBudget,
    this.selectedPaymentMethod,
  });

  DateResponsePlanningState copyWith({
    int? requestId,
    int? requestedUserId,
    List<Map<String, dynamic>>? availableLocations,
    bool? isInNigeria,
    double? walletBalance,
    List<BudgetRange>? budgetRanges,
    bool? isLoadingBudgets,
    bool? isCheckingLocation,
    int? locationCheckAttempts,
    String? locationError,
    DateResponseOption? selectedOption,
    String? selectedBudget,
    String? selectedPaymentMethod,
  }) {
    return DateResponsePlanningState(
      requestId: requestId ?? this.requestId,
      requestedUserId: requestedUserId ?? this.requestedUserId,
      availableLocations: availableLocations ?? this.availableLocations,
      isInNigeria: isInNigeria ?? this.isInNigeria,
      walletBalance: walletBalance ?? this.walletBalance,
      budgetRanges: budgetRanges ?? this.budgetRanges,
      isLoadingBudgets: isLoadingBudgets ?? this.isLoadingBudgets,
      isCheckingLocation: isCheckingLocation ?? this.isCheckingLocation,
      locationCheckAttempts:
          locationCheckAttempts ?? this.locationCheckAttempts,
      locationError: locationError ?? this.locationError,
      selectedOption: selectedOption ?? this.selectedOption,
      selectedBudget: selectedBudget ?? this.selectedBudget,
      selectedPaymentMethod:
          selectedPaymentMethod ?? this.selectedPaymentMethod,
    );
  }

  bool get canSubmit =>
      selectedOption != null &&
      selectedBudget != null &&
      selectedPaymentMethod != null;

  @override
  List<Object?> get props => [
    requestId,
    requestedUserId,
    availableLocations,
    isInNigeria,
    walletBalance,
    budgetRanges,
    isLoadingBudgets,
    isCheckingLocation,
    locationCheckAttempts,
    locationError,
    selectedOption,
    selectedBudget,
    selectedPaymentMethod,
  ];
}
