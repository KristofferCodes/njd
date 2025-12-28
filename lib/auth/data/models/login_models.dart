// lib/features/auth/data/models/login_models.dart
import 'package:equatable/equatable.dart';

import '../../../feed/data/models/feed_models.dart';

// Login Request
class LoginRequest extends Equatable {
  final String email;
  final String password;

  const LoginRequest({required this.email, required this.password});

  Map<String, dynamic> toJson() {
    return {'email': email, 'password': password};
  }

  @override
  List<Object> get props => [email, password];
}

// Login Response
class LoginResponse extends Equatable {
  final int status;
  final String message;
  final LoginData? data;
  final List<dynamic> error;

  const LoginResponse({
    required this.status,
    required this.message,
    this.data,
    required this.error,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
    status: json['status'] ?? 0,
    message: json['message'] ?? '',
    data: json['data'] != null ? LoginData.fromJson(json['data']) : null,
    error: json['error'] ?? [],
  );

  @override
  List<Object?> get props => [status, message, data, error];
}

class LoginData extends Equatable {
  final LoginUser user;
  final String timeOfDay;
  final String accessToken;
  final String tokenType;
  final String? expiresIn;

  const LoginData({
    required this.user,
    required this.timeOfDay,
    required this.accessToken,
    required this.tokenType,
    this.expiresIn,
  });

  factory LoginData.fromJson(Map<String, dynamic> json) => LoginData(
    user: LoginUser.fromJson(json['user']),
    timeOfDay: json['time_of_day'] ?? '',
    accessToken: json['access_token'] ?? '',
    tokenType: json['token_type'] ?? '',
    expiresIn: json['expires_in']?.toString(),
  );

  @override
  List<Object?> get props => [
    user,
    timeOfDay,
    accessToken,
    tokenType,
    expiresIn,
  ];
}

class LoginUser extends Equatable {
  final int id;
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
  final int mustChangePassword;
  final String? emailVerifiedAt;
  final String? bio;
  final String? jobTitle;
  final String? employer;
  final int height;
  final int weight;
  final String sexualOrientation;
  final String exercise;
  final String educationLevel;
  final int noOfKids;
  final String? drinks;
  final String? smokes;
  final String? pets;
  final String? religion;
  final String? value;
  final List<String> languages;
  final List<String> interests;
  final List<Picture>? pictures;
  final int walletBalance;
  final LoginUserAddress address;
  final LoginProfileCompleteness profileCompleteness;

  const LoginUser({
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
    required this.languages,
    required this.interests,
    this.pictures,
    required this.walletBalance,
    required this.address,
    required this.profileCompleteness,
  });

  factory LoginUser.fromJson(Map<String, dynamic> json) => LoginUser(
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
    height: json['height'] ?? 0,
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
        : [],
    interests: json['interests'] != null
        ? List<String>.from(json['interests'])
        : [],
    pictures: json['pictures'] != null
        ? (json['pictures'] as List)
              .map((pic) => Picture.fromJson(pic as Map<String, dynamic>))
              .toList()
        : null,
    walletBalance: json['wallet_balance'] ?? 0,
    address: LoginUserAddress.fromJson(json['address'] ?? {}),
    profileCompleteness: LoginProfileCompleteness.fromJson(
      json['profile_completeness'] ?? {},
    ),
  );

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

class LoginUserAddress extends Equatable {
  final String? address;
  final String? latitude;
  final String? longitude;

  const LoginUserAddress({this.address, this.latitude, this.longitude});

  factory LoginUserAddress.fromJson(Map<String, dynamic> json) =>
      LoginUserAddress(
        address: json['address'],
        latitude: json['latitude'],
        longitude: json['longitude'],
      );

  @override
  List<Object?> get props => [address, latitude, longitude];
}

class LoginProfileCompleteness extends Equatable {
  final int percentage;
  final Map<String, dynamic> completedFields;
  final Map<String, dynamic> missingFields;

  const LoginProfileCompleteness({
    required this.percentage,
    required this.completedFields,
    required this.missingFields,
  });

  factory LoginProfileCompleteness.fromJson(Map<String, dynamic> json) =>
      LoginProfileCompleteness(
        percentage: json['percentage'] ?? 0,
        completedFields: json['completed_fields'] ?? {},
        missingFields: json['missing_fields'] ?? {},
      );

  @override
  List<Object> get props => [percentage, completedFields, missingFields];
}
