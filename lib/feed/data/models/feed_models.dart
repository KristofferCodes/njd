// lib/features/feed/data/models/feed_models.dart
import 'package:equatable/equatable.dart';

// User Feed Response Models
class FeedResponse extends Equatable {
  final int status;
  final String message;
  final FeedData data;
  final List<dynamic> error;

  const FeedResponse({
    required this.status,
    required this.message,
    required this.data,
    required this.error,
  });

  factory FeedResponse.fromJson(Map<String, dynamic> json) => FeedResponse(
    status: json['status'] ?? 0,
    message: json['message'] ?? '',
    data: FeedData.fromJson(json['data'] ?? {}),
    error: json['error'] ?? [],
  );

  @override
  List<Object?> get props => [status, message, data, error];
}

class FeedData extends Equatable {
  final List<FeedUser> users;
  final int currentPage;
  final int perPage; // Changed to int
  final int total;
  final String? firstPageUrl;
  final String? prevPageUrl;
  final String? nextPageUrl;
  final String? lastPageUrl;

  const FeedData({
    required this.users,
    required this.currentPage,
    required this.perPage,
    required this.total,
    this.firstPageUrl,
    this.prevPageUrl,
    this.nextPageUrl,
    this.lastPageUrl,
  });

  factory FeedData.fromJson(Map<String, dynamic> json) {
    // Handle perPage as either String or int
    int parsePerPage(dynamic value) {
      if (value == null) return 50;
      if (value is int) return value;
      if (value is String) return int.tryParse(value) ?? 50;
      return 50;
    }

    return FeedData(
      users:
          (json['users'] as List<dynamic>?)
              ?.map((x) => FeedUser.fromJson(x))
              .toList() ??
          [],
      currentPage: json['current_page'] ?? 1,
      perPage: parsePerPage(json['per_page']),
      total: json['total'] ?? 0,
      firstPageUrl: json['first_page_url'],
      prevPageUrl: json['prev_page_url'],
      nextPageUrl: json['next_page_url'],
      lastPageUrl: json['last_page_url'],
    );
  }

  // Map<String, dynamic> toJson() => {
  //       'users': users.map((x) => x.toJson()).toList(),
  //       'current_page': currentPage,
  //       'per_page': perPage,
  //       'total': total,
  //       'first_page_url': firstPageUrl,
  //       'prev_page_url': prevPageUrl,
  //       'next_page_url': nextPageUrl,
  //       'last_page_url': lastPageUrl,
  //     };

  @override
  List<Object?> get props => [
    users,
    currentPage,
    perPage,
    total,
    firstPageUrl,
    prevPageUrl,
    nextPageUrl,
    lastPageUrl,
  ];
}

class FeedUser extends Equatable {
  final num id;
  final bool isActive;
  final String userType;
  final String? fullName;
  final String? username;
  final String email;
  final String gender;
  final String? dob;
  final String? phone;
  final String? photo;
  final String preference;
  final String relationshipStatus;
  final num mustChangePassword;
  final String? emailVerifiedAt;
  final String? bio;
  final String? jobTitle;
  final String? employer;
  final num height;
  final num weight;
  final String sexualOrientation;
  final String exercise;
  final String educationLevel;
  final num noOfKids;
  final String? drinks;
  final String? smokes;
  final String? pets;
  final String? religion;
  final String? value;
  final List<String>? languages;
  final List<String>? interests;
  final List<Picture>? pictures;
  final num walletBalance;
  final UserAddress address;
  final ProfileCompleteness profileCompleteness;

  const FeedUser({
    required this.id,
    required this.isActive,
    required this.userType,
    this.fullName,
    this.username,
    required this.email,
    required this.gender,
    this.dob,
    this.phone,
    this.photo,
    required this.preference,
    required this.relationshipStatus,
    required this.mustChangePassword,
    this.emailVerifiedAt,
    this.bio,
    this.jobTitle,
    this.employer,
    required this.height,
    required this.weight,
    required this.sexualOrientation,
    required this.exercise,
    required this.educationLevel,
    required this.noOfKids,
    this.drinks,
    this.smokes,
    this.pets,
    this.religion,
    this.value,
    this.languages,
    this.interests,
    this.pictures,
    required this.walletBalance,
    required this.address,
    required this.profileCompleteness,
  });

  factory FeedUser.fromJson(Map<String, dynamic> json) => FeedUser(
    id: json['id'] ?? 0,
    isActive: json['is_active'] ?? false,
    userType: json['user_type'] ?? '',
    fullName: json['full_name'],
    username: json['username'],
    email: json['email'] ?? '',
    gender: json['gender'] ?? '',
    dob: json['dob'],
    phone: json['phone'],
    photo: json['photo'],
    preference: json['preference'] ?? '',
    relationshipStatus: json['relationship_status'] ?? '',
    mustChangePassword: json['must_change_password'] ?? 0,
    emailVerifiedAt: json['email_verified_at'],
    bio: json['bio'],
    jobTitle: json['job_title'],
    employer: json['employer'],
    height: json['height'] ?? 0.0,
    weight: json['weight'] ?? 0,
    sexualOrientation: json['sexual_orientation'] ?? '',
    exercise: json['exercise'] ?? '',
    educationLevel: json['education_level'] ?? '',
    noOfKids: json['no_of_kids'] ?? 0,
    drinks: json['drinks'],
    smokes: json['smokes'],
    pets: json['pets'],
    religion: json['religion'],
    value: json['value'],
    languages: json['languages'] != null
        ? List<String>.from(json['languages'])
        : null,
    interests: json['interests'] != null
        ? List<String>.from(json['interests'])
        : null,
    pictures: json['pictures'] != null
        ? (json['pictures'] as List)
              .map((pic) => Picture.fromJson(pic as Map<String, dynamic>))
              .toList()
        : null,
    walletBalance: json['wallet_balance'] ?? 0,
    address: UserAddress.fromJson(json['address'] ?? {}),
    profileCompleteness: ProfileCompleteness.fromJson(
      json['profile_completeness'] ?? {},
    ),
  );

  int get age {
    if (dob == null) return 0;
    try {
      final birthDate = DateTime.parse(dob!);
      final today = DateTime.now();
      int age = today.year - birthDate.year;
      if (today.month < birthDate.month ||
          (today.month == birthDate.month && today.day < birthDate.day)) {
        age--;
      }
      return age;
    } catch (e) {
      return 0;
    }
  }

  // Get all image URLs including photo and pictures
  List<String> get allImages {
    final List<String> images = [];

    // Add main photo if available
    if (photo != null && photo!.isNotEmpty) {
      images.add(photo!);
    }

    // Add all pictures
    if (pictures != null && pictures!.isNotEmpty) {
      images.addAll(pictures!.map((p) => p.fileUrl));
    }

    return images;
  }

  @override
  List<Object?> get props => [
    id,
    isActive,
    userType,
    fullName,
    username,
    email,
    gender,
    dob,
    phone,
    photo,
    preference,
    relationshipStatus,
    mustChangePassword,
    emailVerifiedAt,
    bio,
    jobTitle,
    employer,
    height,
    weight,
    sexualOrientation,
    exercise,
    educationLevel,
    noOfKids,
    drinks,
    smokes,
    pets,
    religion,
    value,
    languages,
    interests,
    pictures,
    walletBalance,
    address,
    profileCompleteness,
  ];
}

class Picture extends Equatable {
  final int id;
  final String fileUrl;

  const Picture({required this.id, required this.fileUrl});

  factory Picture.fromJson(Map<String, dynamic> json) =>
      Picture(id: json['id'] ?? 0, fileUrl: json['file_url'] ?? '');

  Map<String, dynamic> toJson() => {'id': id, 'file_url': fileUrl};

  @override
  List<Object?> get props => [id, fileUrl];
}

class UserAddress extends Equatable {
  final String? address;
  final String? latitude;
  final String? longitude;

  const UserAddress({this.address, this.latitude, this.longitude});

  factory UserAddress.fromJson(Map<String, dynamic> json) => UserAddress(
    address: json['address'],
    latitude: json['latitude'],
    longitude: json['longitude'],
  );

  @override
  List<Object?> get props => [address, latitude, longitude];
}

class ProfileCompleteness extends Equatable {
  final int percentage;
  final Map<String, dynamic> completedFields;
  final Map<String, dynamic> missingFields;

  const ProfileCompleteness({
    required this.percentage,
    required this.completedFields,
    required this.missingFields,
  });

  factory ProfileCompleteness.fromJson(Map<String, dynamic> json) =>
      ProfileCompleteness(
        percentage: json['percentage'] ?? 0,
        completedFields: json['completed_fields'] ?? {},
        missingFields: json['missing_fields'] ?? {},
      );

  @override
  List<Object?> get props => [percentage, completedFields, missingFields];
}

// Location Models
class LocationResponse extends Equatable {
  final int status;
  final String message;
  final List<Location> data;
  final List<dynamic> error;

  const LocationResponse({
    required this.status,
    required this.message,
    required this.data,
    required this.error,
  });

  factory LocationResponse.fromJson(Map<String, dynamic> json) =>
      LocationResponse(
        status: json['status'] ?? 0,
        message: json['message'] ?? '',
        data:
            (json['data'] as List<dynamic>?)
                ?.map((x) => Location.fromJson(x))
                .toList() ??
            [],
        error: json['error'] ?? [],
      );

  @override
  List<Object?> get props => [status, message, data, error];
}

class Location extends Equatable {
  final int id;
  final String name;

  const Location({required this.id, required this.name});

  factory Location.fromJson(Map<String, dynamic> json) =>
      Location(id: json['id'] ?? 0, name: json['name'] ?? '');

  @override
  List<Object?> get props => [id, name];
}

// Filter Request Model
// In feed_models.dart - Update FeedFilterRequest class

class FeedFilterRequest extends Equatable {
  final String? gender;
  final String? locationId;
  final String? ageRangeStart;
  final String? ageRangeEnd;
  final String? radiusStart;
  final String? radiusEnd;
  final List<String>? cities;
  final String? heightPreference;
  final List<String>? languages;
  final String? userType;
  final String? search;
  final int? paginationCount;
  final int? page; // Add this

  const FeedFilterRequest({
    this.gender,
    this.locationId,
    this.ageRangeStart,
    this.ageRangeEnd,
    this.radiusStart,
    this.radiusEnd,
    this.cities,
    this.heightPreference,
    this.languages,
    this.userType,
    this.search,
    this.paginationCount,
    this.page, // Add this
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};

    if (gender != null) data['gender'] = gender;
    if (locationId != null) data['location_id'] = locationId;
    if (ageRangeStart != null) data['age_range_start'] = ageRangeStart;
    if (ageRangeEnd != null) data['age_range_end'] = ageRangeEnd;
    if (radiusStart != null) data['radius_start'] = radiusStart;
    if (radiusEnd != null) data['radius_end'] = radiusEnd;
    if (cities != null && cities!.isNotEmpty) data['cities'] = cities;
    if (heightPreference != null) data['height_preference'] = heightPreference;
    if (languages != null && languages!.isNotEmpty)
      data['languages'] = languages;
    if (userType != null) data['user_type'] = userType;
    if (search != null) data['search'] = search;
    if (paginationCount != null) data['pagination_count'] = paginationCount;
    if (page != null) data['page'] = page; // Add this

    return data;
  }

  factory FeedFilterRequest.fromJson(Map<String, dynamic> json) {
    return FeedFilterRequest(
      gender: json['gender'],
      locationId: json['location_id'],
      ageRangeStart: json['age_range_start'],
      ageRangeEnd: json['age_range_end'],
      radiusStart: json['radius_start'],
      radiusEnd: json['radius_end'],
      cities: json['cities'] != null ? List<String>.from(json['cities']) : null,
      heightPreference: json['height_preference'],
      languages: json['languages'] != null
          ? List<String>.from(json['languages'])
          : null,
      userType: json['user_type'],
      search: json['search'],
      paginationCount: json['pagination_count'],
      page: json['page'], // Add this
    );
  }

  FeedFilterRequest copyWith({
    int? paginationCount,
    String? radiusStart,
    String? radiusEnd,
    String? locationId,
    String? ageRangeStart,
    String? ageRangeEnd,
    String? search,
    String? userType,
    String? gender,
    List<String>? cities,
    String? heightPreference,
    List<String>? languages,
    int? page, // Add this
  }) {
    return FeedFilterRequest(
      paginationCount: paginationCount ?? this.paginationCount,
      radiusStart: radiusStart ?? this.radiusStart,
      radiusEnd: radiusEnd ?? this.radiusEnd,
      locationId: locationId ?? this.locationId,
      ageRangeStart: ageRangeStart ?? this.ageRangeStart,
      ageRangeEnd: ageRangeEnd ?? this.ageRangeEnd,
      search: search ?? this.search,
      userType: userType ?? this.userType,
      gender: gender ?? this.gender,
      cities: cities ?? this.cities,
      heightPreference: heightPreference ?? this.heightPreference,
      languages: languages ?? this.languages,
      page: page ?? this.page, // Add this
    );
  }

  @override
  List<Object?> get props => [
    paginationCount,
    radiusStart,
    radiusEnd,
    locationId,
    ageRangeStart,
    ageRangeEnd,
    search,
    userType,
    gender,
    cities,
    heightPreference,
    languages,
    page, // Add this
  ];
}
