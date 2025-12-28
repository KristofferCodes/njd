part of 'date_bloc.dart';

@immutable
abstract class DateRequestEvent extends Equatable {}

class FetchDateRequestsEvent extends DateRequestEvent {
  final String? filter; // 'upcoming' or 'request'

  FetchDateRequestsEvent({this.filter});

  @override
  List<Object?> get props => [filter];
}

class RefreshDateRequestsEvent extends DateRequestEvent {
  final String? filter;

  RefreshDateRequestsEvent({this.filter});

  @override
  List<Object?> get props => [filter];
}

class SwitchDateTabEvent extends DateRequestEvent {
  final String status; // 'upcoming' or 'request'

  SwitchDateTabEvent({required this.status});

  @override
  List<Object?> get props => [status];
}

// Add to date_event.dart
class SubmitDateMetadataEvent extends DateRequestEvent {
  final int dateRequestId;
  final String? arrivalTime;
  final String? departureTime;
  final int rating;
  final String comment;

  SubmitDateMetadataEvent({
    required this.dateRequestId,
    this.arrivalTime,
    this.departureTime,
    required this.rating,
    required this.comment,
  });

  @override
  List<Object?> get props => [
    dateRequestId,
    arrivalTime,
    departureTime,
    rating,
    comment,
  ];
}

class RejectDateRequestEvent extends DateRequestEvent {
  final int dateRequestId;

  RejectDateRequestEvent({required this.dateRequestId});

  @override
  List<Object?> get props => [dateRequestId];
}

// Add these new events to your existing file

class LoadRequestResponseDataEvent extends DateRequestEvent {
  final int requestId;
  final int requestedUserId;

  LoadRequestResponseDataEvent({
    required this.requestId,
    required this.requestedUserId,
  });

  @override
  List<Object?> get props => [requestId, requestedUserId];
}

class SelectLocationEvent extends DateRequestEvent {
  final int locationId;
  final String locationName;

  SelectLocationEvent({required this.locationId, required this.locationName});

  @override
  List<Object?> get props => [locationId, locationName];
}

class RemoveLocationEvent extends DateRequestEvent {
  final int locationId;

  RemoveLocationEvent({required this.locationId});

  @override
  List<Object?> get props => [locationId];
}

class SelectBudgetEvent extends DateRequestEvent {
  final String budget;

  SelectBudgetEvent({required this.budget});

  @override
  List<Object?> get props => [budget];
}

class AddDateTimeOptionEvent extends DateRequestEvent {
  final String date;
  final String time;

  AddDateTimeOptionEvent({required this.date, required this.time});

  @override
  List<Object?> get props => [date, time];
}

class RemoveDateTimeOptionEvent extends DateRequestEvent {
  final String date;
  final String time;

  RemoveDateTimeOptionEvent({required this.date, required this.time});

  @override
  List<Object?> get props => [date, time];
}

class SelectPaymentMethodEvent extends DateRequestEvent {
  final String paymentMethod;

  SelectPaymentMethodEvent({required this.paymentMethod});

  @override
  List<Object?> get props => [paymentMethod];
}

class SubmitDateResponseEvent extends DateRequestEvent {
  SubmitDateResponseEvent();

  @override
  List<Object?> get props => [];
}

class FinalizeRequestResponseEvent extends DateRequestEvent {
  final String paymentReference;

  FinalizeRequestResponseEvent({required this.paymentReference});

  @override
  List<Object?> get props => [paymentReference];
}

class SelectLocationOptionEvent extends DateRequestEvent {
  final DateResponseOption option;

  SelectLocationOptionEvent({required this.option});

  @override
  List<Object?> get props => [option];
}

// Add to date_event.dart

class FetchBudgetRangesEvent extends DateRequestEvent {
  FetchBudgetRangesEvent();

  @override
  List<Object?> get props => [];
}

// Add to date_event.dart

class CheckUserLocationEvent extends DateRequestEvent {
  CheckUserLocationEvent();

  @override
  List<Object?> get props => [];
}
