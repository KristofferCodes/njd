import 'package:equatable/equatable.dart';

import '../../data/models/date_planning_models.dart';

abstract class DatePlanningEvent extends Equatable {
  const DatePlanningEvent();

  @override
  List<Object?> get props => [];
}

// Load user profile and locations
class LoadDatePlanningDataEvent extends DatePlanningEvent {
  final int requestedUserId;

  const LoadDatePlanningDataEvent({required this.requestedUserId});

  @override
  List<Object?> get props => [requestedUserId];
}

class AddLocationDateTimeEvent extends DatePlanningEvent {
  final LocationDateTimeSelection selection;

  const AddLocationDateTimeEvent({required this.selection});

  @override
  List<Object?> get props => [selection];
}

// Remove a location with its date/time
class RemoveLocationDateTimeEvent extends DatePlanningEvent {
  final int locationId;

  const RemoveLocationDateTimeEvent({required this.locationId});

  @override
  List<Object?> get props => [locationId];
}

// Budget Selection Event
class SelectBudgetEvent extends DatePlanningEvent {
  final BudgetRange budget;

  const SelectBudgetEvent({required this.budget});

  @override
  List<Object?> get props => [budget];
}

// Date/Time Selection Events
// class AddDateTimeEvent extends DatePlanningEvent {
//   final DateTimeOption dateTime;

//   const AddDateTimeEvent({required this.dateTime});

//   @override
//   List<Object?> get props => [dateTime];
// }

class RemoveDateTimeEvent extends DatePlanningEvent {
  final String date;
  final String time;

  const RemoveDateTimeEvent({required this.date, required this.time});

  @override
  List<Object?> get props => [date, time];
}

// Payment Method Selection Event
class SelectPaymentMethodEvent extends DatePlanningEvent {
  final String paymentMethod; // "card" or "wallet"

  const SelectPaymentMethodEvent({required this.paymentMethod});

  @override
  List<Object?> get props => [paymentMethod];
}

// Submit Date Request Event
class SubmitDateRequestEvent extends DatePlanningEvent {
  const SubmitDateRequestEvent();
}

// Process Payment Event
class ProcessPaymentEvent extends DatePlanningEvent {
  final String paymentGateway; // "stripe" or "selar"
  final String paymentMethod; // "card" or "wallet"

  const ProcessPaymentEvent({
    required this.paymentGateway,
    required this.paymentMethod,
  });

  @override
  List<Object?> get props => [paymentGateway, paymentMethod];
}

// Reset State Event
class ResetDatePlanningEvent extends DatePlanningEvent {
  const ResetDatePlanningEvent();
}

// Add this new event for loading data when responding to a request
class LoadDatePlanningDataForRequestEvent extends DatePlanningEvent {
  final int requestId;
  final int requestedUserId;

  const LoadDatePlanningDataForRequestEvent({
    required this.requestId,
    required this.requestedUserId,
  });

  @override
  List<Object?> get props => [requestId, requestedUserId];
}

// Add to date_planning_event.dart

class FetchBudgetRangesEvent extends DatePlanningEvent {
  const FetchBudgetRangesEvent();
}

class CheckUserLocationEvent extends DatePlanningEvent {
  const CheckUserLocationEvent();
}
