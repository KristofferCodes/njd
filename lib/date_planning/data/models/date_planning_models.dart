// lib/features/date/data/models/date_planning_models.dart

import 'package:equatable/equatable.dart';

// Location Model
class DateLocation extends Equatable {
  final int id;
  final String name;
  final String? country;
  final String? city;

  const DateLocation({
    required this.id,
    required this.name,
    this.country,
    this.city,
  });

  factory DateLocation.fromJson(Map<String, dynamic> json) {
    return DateLocation(
      id: json['id'] as int,
      name: json['name'] as String,
      country: json['country'] as String?,
      city: json['city'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      if (country != null) 'country': country,
      if (city != null) 'city': city,
    };
  }

  @override
  List<Object?> get props => [id, name, country, city];
}

// Combined Location with Date/Time
class LocationDateTimeSelection extends Equatable {
  final DateLocation location;
  final String date; // Format: YYYY-MM-DD
  final String time; // Format: HH:mm

  const LocationDateTimeSelection({
    required this.location,
    required this.date,
    required this.time,
  });

  Map<String, dynamic> toJson() {
    return {'location_id': location.id, 'date': date, 'time': time};
  }

  @override
  List<Object?> get props => [location, date, time];
}

// Budget Options
enum BudgetRange {
  budget0k('0', '₦0 - ₦50,000', 'Economy'),
  budget50k('50000', '₦50,000 - ₦200,000', 'Budget friendly'),
  budget200k('200000', '₦200,000 - ₦500,000', 'Moderate pricing'),
  budget500k('500000', '₦500,000 - ₦1,000,000', 'Expensive'),
  budget1m('1000000', '₦1,000,000 & Above', 'Luxury'),

  // Euro options
  budget0euro('0', '€0 - €50', 'Economy'),
  budget50euro('50', '€50 - €200', 'Budget friendly'),
  budget200euro('200', '€200 - €500', 'Moderate pricing'),
  budget500euro('500', '€500 - €1,000', 'Expensive'),
  budget1000euro('1000', '€1,000 & Above', 'Luxury');

  final String value;
  final String displayValue;
  final String description;

  const BudgetRange(this.value, this.displayValue, this.description);

  String get rangeText {
    switch (this) {
      case BudgetRange.budget0k:
        return '0 - 50,000';
      case BudgetRange.budget50k:
        return '50,000 - 200,000';
      case BudgetRange.budget200k:
        return '200,000 - 500,000';
      case BudgetRange.budget500k:
        return '500,000 - 1,000,000';
      case BudgetRange.budget1m:
        return '1,000,000 and above';
      case BudgetRange.budget0euro:
        return '0 - 50';
      case BudgetRange.budget50euro:
        return '50 - 200';
      case BudgetRange.budget200euro:
        return '200 - 500';
      case BudgetRange.budget500euro:
        return '500 - 1,000';
      case BudgetRange.budget1000euro:
        return '1,000 and above';
    }
  }
}

// Updated Date Request Payload
class DateRequest extends Equatable {
  final String requestInitiatorType;
  final String budget;
  final String paymentMethod;
  final int requestedId;
  final List<LocationDateTimeSelection> requesterOptions; // Changed to array
  final String paymentGateway;

  const DateRequest({
    required this.requestInitiatorType,
    required this.budget,
    required this.paymentMethod,
    required this.requestedId,
    required this.requesterOptions,
    required this.paymentGateway,
  });

  Map<String, dynamic> toJson() {
    return {
      'request_initiator_type': requestInitiatorType,
      'budget': budget,
      'payment_method': paymentMethod,
      'requested_id': requestedId,
      'requester_options': requesterOptions.map((e) => e.toJson()).toList(),
      'payment_gateway': paymentGateway,
    };
  }

  @override
  List<Object?> get props => [
    requestInitiatorType,
    budget,
    paymentMethod,
    requestedId,
    requesterOptions,
    paymentGateway,
  ];
}

// User Profile Model
class UserProfile extends Equatable {
  final int id;
  final bool isActive;
  final String userType;
  final String? fullName;
  final String? email;
  final String? gender;
  final String? dob;
  final String? photo;
  final UserAddress address;
  final double walletBalance;

  const UserProfile({
    required this.id,
    required this.isActive,
    required this.userType,
    this.fullName,
    this.email,
    this.gender,
    this.dob,
    this.photo,
    required this.address,
    required this.walletBalance,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as int,
      isActive: json['is_active'] as bool,
      userType: json['user_type'] as String,
      fullName: json['full_name'] as String?,
      email: json['email'] as String?,
      gender: json['gender'] as String?,
      dob: json['dob'] as String?,
      photo: json['photo'] as String?,
      address: UserAddress.fromJson(json['address'] as Map<String, dynamic>),
      walletBalance: (json['wallet_balance'] as num).toDouble(),
    );
  }

  @override
  List<Object?> get props => [
    id,
    isActive,
    userType,
    fullName,
    email,
    gender,
    dob,
    photo,
    address,
    walletBalance,
  ];
}

class UserAddress extends Equatable {
  final String? address;
  final String? latitude;
  final String? longitude;

  const UserAddress({this.address, this.latitude, this.longitude});

  factory UserAddress.fromJson(Map<String, dynamic> json) {
    return UserAddress(
      address: json['address'] as String?,
      latitude: json['latitude'] as String?,
      longitude: json['longitude'] as String?,
    );
  }

  @override
  List<Object?> get props => [address, latitude, longitude];
}

// Responses
class DateRequestResponse {
  final int status;
  final String message;
  final DateRequestData? data;
  final List<dynamic> error;

  DateRequestResponse({
    required this.status,
    required this.message,
    required this.data,
    required this.error,
  });

  factory DateRequestResponse.fromJson(Map<String, dynamic> json) {
    return DateRequestResponse(
      status: json['status'] as int,
      message: json['message'] as String,
      data: json['data'] != null
          ? DateRequestData.fromJson(json['data'])
          : null,
      error: json['error'] as List<dynamic>,
    );
  }
}

class DateRequestData {
  final Map<String, dynamic>? paymentData;
  final Map<String, dynamic>? dateRequest;

  DateRequestData({this.paymentData, this.dateRequest});

  factory DateRequestData.fromJson(Map<String, dynamic> json) {
    return DateRequestData(
      paymentData: json['payment_data'],
      dateRequest: json['date_request'],
    );
  }
}

class UserProfileResponse {
  final int status;
  final String message;
  final UserProfile data;
  final List<dynamic> error;

  UserProfileResponse({
    required this.status,
    required this.message,
    required this.data,
    required this.error,
  });

  factory UserProfileResponse.fromJson(Map<String, dynamic> json) {
    return UserProfileResponse(
      status: json['status'] as int,
      message: json['message'] as String,
      data: UserProfile.fromJson(json['data'] as Map<String, dynamic>),
      error: json['error'] as List<dynamic>,
    );
  }
}

// Add these classes to your date_planning_models.dart file

class BudgetRangeFromApi {
  final int id;
  final String name;
  final String description;
  final int minSpend;
  final int maxSpend;
  final String type;
  final String currencySymbol;
  final String formattedRange;

  BudgetRangeFromApi({
    required this.id,
    required this.name,
    required this.description,
    required this.minSpend,
    required this.maxSpend,
    required this.type,
    required this.currencySymbol,
    required this.formattedRange,
  });

  factory BudgetRangeFromApi.fromJson(Map<String, dynamic> json) {
    return BudgetRangeFromApi(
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

class BudgetRangesApiResponse {
  final int status;
  final String message;
  final BudgetRangesApiData? data;
  final List<dynamic> error;

  BudgetRangesApiResponse({
    required this.status,
    required this.message,
    this.data,
    required this.error,
  });

  factory BudgetRangesApiResponse.fromJson(Map<String, dynamic> json) {
    return BudgetRangesApiResponse(
      status: json['status'] ?? 0,
      message: json['message'] ?? '',
      data: json['data'] != null
          ? BudgetRangesApiData.fromJson(json['data'])
          : null,
      error: json['error'] ?? [],
    );
  }
}

class BudgetRangesApiData {
  final String type;
  final List<BudgetRangeFromApi> ranges;
  final int currentPage;
  final int perPage;
  final int total;

  BudgetRangesApiData({
    required this.type,
    required this.ranges,
    required this.currentPage,
    required this.perPage,
    required this.total,
  });

  factory BudgetRangesApiData.fromJson(Map<String, dynamic> json) {
    return BudgetRangesApiData(
      type: json['type'] ?? '',
      ranges:
          (json['ranges'] as List<dynamic>?)
              ?.map((range) => BudgetRangeFromApi.fromJson(range))
              .toList() ??
          [],
      currentPage: json['current_page'] ?? 1,
      perPage: json['per_page'] ?? 20,
      total: json['total'] ?? 0,
    );
  }
}

// Add this to your date_planning_models.dart or update the existing BudgetRange enum

// Keep your existing BudgetRange enum but add a method to create from API data
extension BudgetRangeFromApiExtension on BudgetRange {
  static BudgetRange fromApiData(
    BudgetRangeFromApi apiRange,
    bool isInNigeria,
  ) {
    if (isInNigeria) {
      if (apiRange.maxSpend <= 50000) {
        return BudgetRange.budget0k;
      } else if (apiRange.maxSpend <= 200000) {
        return BudgetRange.budget50k;
      } else if (apiRange.maxSpend <= 500000) {
        return BudgetRange.budget200k;
      } else if (apiRange.maxSpend <= 1000000) {
        return BudgetRange.budget500k;
      } else {
        return BudgetRange.budget1m;
      }
    } else {
      if (apiRange.maxSpend <= 50) {
        return BudgetRange.budget0euro;
      } else if (apiRange.maxSpend <= 200) {
        return BudgetRange.budget50euro;
      } else if (apiRange.maxSpend <= 500) {
        return BudgetRange.budget200euro;
      } else if (apiRange.maxSpend <= 1000) {
        return BudgetRange.budget500euro;
      } else {
        return BudgetRange.budget1000euro;
      }
    }
  }
}
