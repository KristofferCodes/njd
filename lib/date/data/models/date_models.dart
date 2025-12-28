// lib/features/dates/data/models/date_request_models.dart
import 'package:equatable/equatable.dart';

import '../../../date_planning/data/models/date_planning_models.dart';
import 'date_response_model.dart';

class DateRequestResponse extends Equatable {
  final int status;
  final String message;
  final DateRequestData? data;
  final List<dynamic> error;

  const DateRequestResponse({
    required this.status,
    required this.message,
    this.data,
    required this.error,
  });

  factory DateRequestResponse.fromJson(Map<String, dynamic> json) {
    return DateRequestResponse(
      status: json['status'] ?? 0,
      message: json['message'] ?? '',
      data: json['data'] != null
          ? DateRequestData.fromJson(json['data'])
          : null,
      error: json['error'] ?? [],
    );
  }

  @override
  List<Object?> get props => [status, message, data, error];
}

class DateRequestData extends Equatable {
  final List<DateRequest> dateRequests;
  final int currentPage;
  final int perPage;
  final int total;
  final String? firstPageUrl;
  final String? prevPageUrl;
  final String? nextPageUrl;
  final String? lastPageUrl;

  const DateRequestData({
    required this.dateRequests,
    required this.currentPage,
    required this.perPage,
    required this.total,
    this.firstPageUrl,
    this.prevPageUrl,
    this.nextPageUrl,
    this.lastPageUrl,
  });

  factory DateRequestData.fromJson(Map<String, dynamic> json) {
    return DateRequestData(
      dateRequests:
          (json['date_requests'] as List<dynamic>?)
              ?.map((item) => DateRequest.fromJson(item))
              .toList() ??
          [],
      currentPage: json['current_page'] ?? 1,
      perPage: json['per_page'] ?? 10,
      total: json['total'] ?? 0,
      firstPageUrl: json['first_page_url'],
      prevPageUrl: json['prev_page_url'],
      nextPageUrl: json['next_page_url'],
      lastPageUrl: json['last_page_url'],
    );
  }

  @override
  List<Object?> get props => [
    dateRequests,
    currentPage,
    perPage,
    total,
    firstPageUrl,
    prevPageUrl,
    nextPageUrl,
    lastPageUrl,
  ];
}

// lib/features/dates/data/models/date_models.dart (update/add these classes)

class ApprovalDetails {
  final String? date;
  final String? time;
  final String? location;

  ApprovalDetails({this.date, this.time, this.location});

  factory ApprovalDetails.fromJson(Map<String, dynamic> json) {
    return ApprovalDetails(
      date: json['date'],
      time: json['time'],
      location: json['venue'],
    );
  }

  Map<String, dynamic> toJson() {
    return {'date': date, 'time': time, 'location': location};
  }
}

// Update DateRequest class to include:
class DateRequest {
  final int id;
  final User requester;
  final User requested;
  final String? requesterBudget;
  final String? requestedBudget;
  final List<String>? requesterLocations;
  final List<String>? requestedLocations;
  final List<DateAvailabilityOption>? requesterAvailabilityOptions;
  final List<AvailabilityOption>? requestedAvailabilityOptions;
  final String status;
  final String statusActionMessage;
  final ApprovalDetails approvalDetails;
  final String createdAt;
  final String updatedAt;
  final List<DateResponseOption>? requesterOptions;

  DateRequest({
    required this.id,
    required this.requester,
    required this.requested,
    this.requesterBudget,
    this.requestedBudget,
    this.requesterLocations,
    this.requestedLocations,
    this.requesterAvailabilityOptions,
    this.requestedAvailabilityOptions,
    required this.status,
    required this.statusActionMessage,
    required this.approvalDetails,
    required this.createdAt,
    required this.updatedAt,
    this.requesterOptions,
  });

  // Convenience getters
  User get partner => requested; // or logic to determine who is the partner
  User get user => requester; // or logic to determine who is the current user
  String? get date => approvalDetails.date;
  String? get time => approvalDetails.time;
  String? get location => approvalDetails.location;

  factory DateRequest.fromJson(Map<String, dynamic> json) {
    return DateRequest(
      id: json['id'],
      requester: User.fromJson(json['requester']),
      requested: User.fromJson(json['requested']),
      requesterBudget: json['requester_budget'],
      requestedBudget: json['requested_budget'],
      requesterLocations: json['requester_locations'] != null
          ? List<String>.from(json['requester_locations'])
          : null,
      requestedLocations: json['requested_locations'] != null
          ? List<String>.from(json['requested_locations'])
          : null,
      requesterAvailabilityOptions:
          json['requester_availability_options'] != null
          ? (json['requester_availability_options'] as List)
                .map((e) => DateAvailabilityOption.fromJson(e))
                .toList()
          : null,
      requestedAvailabilityOptions:
          json['requested_availability_options'] != null
          ? (json['requested_availability_options'] as List)
                .map((e) => AvailabilityOption.fromJson(e))
                .toList()
          : null,
      status: json['status'],
      statusActionMessage: json['status_action_message'] != null
          ? json['status_action_message']
          : "",
      approvalDetails: ApprovalDetails.fromJson(json['approval_details'] ?? {}),
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
      requesterOptions: json['requester_options'] != null
          ? (json['requester_options'] as List)
                .map((option) => DateResponseOption.fromJson(option))
                .toList()
          : null,
    );
  }
}

class AvailabilityOption {
  final int locationId;
  final String locationName;
  final String date;
  final String time;

  AvailabilityOption({
    required this.locationId,
    required this.locationName,
    required this.date,
    required this.time,
  });

  factory AvailabilityOption.fromJson(Map<String, dynamic> json) {
    return AvailabilityOption(
      locationId: json['location_id'] ?? 0,
      locationName: json['location_name'] ?? '',
      date: json['date'] ?? '',
      time: json['time'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'location_id': locationId,
      'location_name': locationName,
      'date': date,
      'time': time,
    };
  }

  // Helper getter to create a simple location object for compatibility
  SimpleLocation get location =>
      SimpleLocation(id: locationId, name: locationName);
}

// Simple location class for compatibility with the UI
class SimpleLocation {
  final int id;
  final String name;
  final String? city;
  final String? country;

  SimpleLocation({
    required this.id,
    required this.name,
    this.city,
    this.country,
  });
}

class User extends Equatable {
  final int id;
  final String fullName;
  final String? photo;

  const User({required this.id, required this.fullName, this.photo});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] ?? 0,
      fullName: json['full_name'] ?? '',
      photo: json['photo'],
    );
  }

  @override
  List<Object?> get props => [id, fullName, photo];
}

class DateAvailabilityOption {
  final DateLocation location;
  final String date; // Format: 'yyyy-MM-dd'
  final String time; // Format: 'HH:mm'

  DateAvailabilityOption({
    required this.location,
    required this.date,
    required this.time,
  });

  factory DateAvailabilityOption.fromJson(Map<String, dynamic> json) {
    return DateAvailabilityOption(
      location: DateLocation.fromJson(json['location']),
      date: json['date'],
      time: json['time'],
    );
  }

  Map<String, dynamic> toJson() {
    return {'location': location.toJson(), 'date': date, 'time': time};
  }
}

// Add to your date_models.dart file

// Add these classes to your date_models.dart file

class BudgetRange {
  final int id;
  final String name;
  final String description;
  final int minSpend;
  final int maxSpend;
  final String type;
  final String currencySymbol;
  final String formattedRange;

  BudgetRange({
    required this.id,
    required this.name,
    required this.description,
    required this.minSpend,
    required this.maxSpend,
    required this.type,
    required this.currencySymbol,
    required this.formattedRange,
  });

  factory BudgetRange.fromJson(Map<String, dynamic> json) {
    return BudgetRange(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      minSpend: json['min_spend'] ?? 0,
      maxSpend: json['max_spend'] ?? 0,
      type: json['type'] ?? '',
      currencySymbol: json['currency_symbol'] ?? '',
      formattedRange: json['formatted_range'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'min_spend': minSpend,
      'max_spend': maxSpend,
      'type': type,
      'currency_symbol': currencySymbol,
      'formatted_range': formattedRange,
    };
  }
}

class BudgetRangesResponse {
  final int status;
  final String message;
  final BudgetRangesData? data;
  final List<dynamic> error;

  BudgetRangesResponse({
    required this.status,
    required this.message,
    this.data,
    required this.error,
  });

  factory BudgetRangesResponse.fromJson(Map<String, dynamic> json) {
    return BudgetRangesResponse(
      status: json['status'] ?? 0,
      message: json['message'] ?? '',
      data: json['data'] != null
          ? BudgetRangesData.fromJson(json['data'])
          : null,
      error: json['error'] ?? [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'message': message,
      'data': data?.toJson(),
      'error': error,
    };
  }
}

class BudgetRangesData {
  final String type;
  final List<BudgetRange> ranges;
  final int currentPage;
  final int perPage;
  final int total;
  final String? firstPageUrl;
  final String? prevPageUrl;
  final String? nextPageUrl;
  final String? lastPageUrl;

  BudgetRangesData({
    required this.type,
    required this.ranges,
    required this.currentPage,
    required this.perPage,
    required this.total,
    this.firstPageUrl,
    this.prevPageUrl,
    this.nextPageUrl,
    this.lastPageUrl,
  });

  factory BudgetRangesData.fromJson(Map<String, dynamic> json) {
    return BudgetRangesData(
      type: json['type'] ?? '',
      ranges:
          (json['ranges'] as List<dynamic>?)
              ?.map((range) => BudgetRange.fromJson(range))
              .toList() ??
          [],
      currentPage: json['current_page'] ?? 1,
      perPage: json['per_page'] ?? 20,
      total: json['total'] ?? 0,
      firstPageUrl: json['first_page_url'],
      prevPageUrl: json['prev_page_url'],
      nextPageUrl: json['next_page_url'],
      lastPageUrl: json['last_page_url'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'ranges': ranges.map((range) => range.toJson()).toList(),
      'current_page': currentPage,
      'per_page': perPage,
      'total': total,
      'first_page_url': firstPageUrl,
      'prev_page_url': prevPageUrl,
      'next_page_url': nextPageUrl,
      'last_page_url': lastPageUrl,
    };
  }
}
