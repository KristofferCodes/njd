// lib/features/date/data/models/draft_date_models.dart

import 'package:equatable/equatable.dart';
import '../../../feed/data/models/feed_models.dart';

/// Response model for draft date requests
class DraftDateRequestsResponse extends Equatable {
  final int status;
  final String message;
  final DraftDateRequestsData data;
  final List<dynamic> error;

  const DraftDateRequestsResponse({
    required this.status,
    required this.message,
    required this.data,
    required this.error,
  });

  factory DraftDateRequestsResponse.fromJson(Map<String, dynamic> json) {
    return DraftDateRequestsResponse(
      status: json['status'] as int,
      message: json['message'] as String,
      data: DraftDateRequestsData.fromJson(
        json['data'] as Map<String, dynamic>,
      ),
      error: json['error'] as List<dynamic>,
    );
  }

  @override
  List<Object?> get props => [status, message, data, error];
}

class DraftDateRequestsData extends Equatable {
  final List<DraftDateRequest> dateRequests;
  final int currentPage;
  final int perPage;
  final int total;
  final String? firstPageUrl;
  final String? prevPageUrl;
  final String? nextPageUrl;
  final String? lastPageUrl;
  final DraftInfo draftInfo;

  const DraftDateRequestsData({
    required this.dateRequests,
    required this.currentPage,
    required this.perPage,
    required this.total,
    this.firstPageUrl,
    this.prevPageUrl,
    this.nextPageUrl,
    this.lastPageUrl,
    required this.draftInfo,
  });

  factory DraftDateRequestsData.fromJson(Map<String, dynamic> json) {
    return DraftDateRequestsData(
      dateRequests: (json['date_requests'] as List<dynamic>)
          .map((x) => DraftDateRequest.fromJson(x as Map<String, dynamic>))
          .toList(),
      currentPage: json['current_page'] as int,
      perPage: json['per_page'] as int,
      total: json['total'] as int,
      firstPageUrl: json['first_page_url'] as String?,
      prevPageUrl: json['prev_page_url'] as String?,
      nextPageUrl: json['next_page_url'] as String?,
      lastPageUrl: json['last_page_url'] as String?,
      draftInfo: DraftInfo.fromJson(json['draft_info'] as Map<String, dynamic>),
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
    draftInfo,
  ];
}

class DraftDateRequest extends Equatable {
  final int id;
  final FeedUser requester;
  final FeedUser requested;
  final String requesterBudget;
  final String? requestedBudget;
  final List<DateOption> requesterOptions;
  final DateOption? selectedOption;
  final String status;
  final String statusActionMessage;
  final String requesterPaymentStatus;
  final String? requestedPaymentStatus;
  final String requesterPaymentReference;
  final String? requestedPaymentReference;
  final String? declineReason;
  final dynamic approvalDetails;
  final dynamic requesterMetadata;
  final dynamic requestedMetadata;
  final String createdAt;
  final String updatedAt;

  const DraftDateRequest({
    required this.id,
    required this.requester,
    required this.requested,
    required this.requesterBudget,
    this.requestedBudget,
    required this.requesterOptions,
    this.selectedOption,
    required this.status,
    required this.statusActionMessage,
    required this.requesterPaymentStatus,
    this.requestedPaymentStatus,
    required this.requesterPaymentReference,
    this.requestedPaymentReference,
    this.declineReason,
    this.approvalDetails,
    this.requesterMetadata,
    this.requestedMetadata,
    required this.createdAt,
    required this.updatedAt,
  });

  factory DraftDateRequest.fromJson(Map<String, dynamic> json) {
    return DraftDateRequest(
      id: json['id'] as int,
      requester: FeedUser.fromJson(json['requester'] as Map<String, dynamic>),
      requested: FeedUser.fromJson(json['requested'] as Map<String, dynamic>),
      requesterBudget: json['requester_budget'] as String,
      requestedBudget: json['requested_budget'] as String?,
      requesterOptions: (json['requester_options'] as List<dynamic>)
          .map((x) => DateOption.fromJson(x as Map<String, dynamic>))
          .toList(),
      selectedOption: json['selected_option'] != null
          ? DateOption.fromJson(json['selected_option'] as Map<String, dynamic>)
          : null,
      status: json['status'] as String,
      statusActionMessage: json['status_action_message'] as String,
      requesterPaymentStatus: json['requester_payment_status'] as String,
      requestedPaymentStatus: json['requested_payment_status'] as String?,
      requesterPaymentReference: json['requester_payment_reference'] as String,
      requestedPaymentReference: json['requested_payment_reference'] as String?,
      declineReason: json['decline_reason'] as String?,
      approvalDetails: json['approval_details'],
      requesterMetadata: json['requester_metadata'],
      requestedMetadata: json['requested_metadata'],
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
    );
  }

  @override
  List<Object?> get props => [
    id,
    requester,
    requested,
    requesterBudget,
    requestedBudget,
    requesterOptions,
    selectedOption,
    status,
    statusActionMessage,
    requesterPaymentStatus,
    requestedPaymentStatus,
    requesterPaymentReference,
    requestedPaymentReference,
    declineReason,
    approvalDetails,
    requesterMetadata,
    requestedMetadata,
    createdAt,
    updatedAt,
  ];
}

class DateOption extends Equatable {
  final int locationId;
  final String date;
  final String time;
  final String locationName;

  const DateOption({
    required this.locationId,
    required this.date,
    required this.time,
    required this.locationName,
  });

  factory DateOption.fromJson(Map<String, dynamic> json) {
    return DateOption(
      locationId: json['location_id'] as int,
      date: json['date'] as String,
      time: json['time'] as String,
      locationName: json['location_name'] as String,
    );
  }

  @override
  List<Object?> get props => [locationId, date, time, locationName];
}

class DraftInfo extends Equatable {
  final String message;
  final String actionRequired;
  final String autoCleanupNotice;
  final String paymentContinuation;

  const DraftInfo({
    required this.message,
    required this.actionRequired,
    required this.autoCleanupNotice,
    required this.paymentContinuation,
  });

  factory DraftInfo.fromJson(Map<String, dynamic> json) {
    return DraftInfo(
      message: json['message'] as String,
      actionRequired: json['action_required'] as String,
      autoCleanupNotice: json['auto_cleanup_notice'] as String,
      paymentContinuation: json['payment_continuation'] as String,
    );
  }

  @override
  List<Object?> get props => [
    message,
    actionRequired,
    autoCleanupNotice,
    paymentContinuation,
  ];
}

/// Request model for continuing payment on a draft
class ContinueDraftPaymentRequest extends Equatable {
  final int dateRequestId;
  final String paymentMethod;
  final String paymentGateway;

  const ContinueDraftPaymentRequest({
    required this.dateRequestId,
    required this.paymentMethod,
    required this.paymentGateway,
  });

  Map<String, dynamic> toJson() {
    return {
      'date_request_id': dateRequestId,
      'payment_method': paymentMethod,
      'payment_gateway': paymentGateway,
    };
  }

  @override
  List<Object?> get props => [dateRequestId, paymentMethod, paymentGateway];
}
