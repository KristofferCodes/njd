// lib/features/profile/data/models/profile_models.dart
import 'dart:io';

import 'package:equatable/equatable.dart';

class ProfileResponse extends Equatable {
  final int status;
  final String message;
  final ProfileData? data;
  final List<dynamic> error;

  const ProfileResponse({
    required this.status,
    required this.message,
    this.data,
    required this.error,
  });

  factory ProfileResponse.fromJson(Map<String, dynamic> json) {
    return ProfileResponse(
      status: json['status'] ?? 0,
      message: json['message'] ?? '',
      data: json['data'] != null ? ProfileData.fromJson(json['data']) : null,
      error: json['error'] ?? [],
    );
  }

  @override
  List<Object?> get props => [status, message, data, error];
}

class ProfileData extends Equatable {
  final int id;
  final bool isActive;
  final String userType;
  final String fullName;
  final String? username;
  final String email;
  final String gender;
  final String dob;
  final String? phone;
  final String? photo;
  final String preference;
  final String relationshipStatus;
  final int mustChangePassword;
  final String emailVerifiedAt;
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
  final List<String>? languages;
  final List<String>? interests;
  final dynamic pictures;
  final int walletBalance;
  final AddressData address;
  final ProfileCompleteness profileCompleteness;

  const ProfileData({
    required this.id,
    required this.isActive,
    required this.userType,
    required this.fullName,
    this.username,
    required this.email,
    required this.gender,
    required this.dob,
    this.phone,
    this.photo,
    required this.preference,
    required this.relationshipStatus,
    required this.mustChangePassword,
    required this.emailVerifiedAt,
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
    required this.interests,
    this.pictures,
    required this.walletBalance,
    required this.address,
    required this.profileCompleteness,
  });

  factory ProfileData.fromJson(Map<String, dynamic> json) {
    return ProfileData(
      id: json['id'] ?? 0,
      isActive: json['is_active'] ?? false,
      userType: json['user_type'] ?? '',
      fullName: json['full_name'] ?? '',
      username: json['username'],
      email: json['email'] ?? '',
      gender: json['gender'] ?? '',
      dob: json['dob'] ?? '',
      phone: json['phone'],
      photo: json['photo'],
      preference: json['preference'] ?? '',
      relationshipStatus: json['relationship_status'] ?? '',
      mustChangePassword: json['must_change_password'] ?? 0,
      emailVerifiedAt: json['email_verified_at'] ?? '',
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
          ? (json['languages'] is List
                ? List<String>.from(json['languages'])
                : (json['languages'] as String)
                      .split(',')
                      .map((e) => e.trim())
                      .toList())
          : null,
      interests: json['interests'] != null
          ? (json['interests'] is List
                ? List<String>.from(json['interests'])
                : (json['interests'] as String)
                      .split(',')
                      .map((e) => e.trim())
                      .toList())
          : null,
      pictures: json['pictures'],
      walletBalance: json['wallet_balance'] ?? 0,
      address: AddressData.fromJson(json['address'] ?? {}),
      profileCompleteness: ProfileCompleteness.fromJson(
        json['profile_completeness'] ?? {},
      ),
    );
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

class AddressData extends Equatable {
  final String? address;
  final String latitude;
  final String longitude;

  const AddressData({
    this.address,
    required this.latitude,
    required this.longitude,
  });

  factory AddressData.fromJson(Map<String, dynamic> json) {
    return AddressData(
      address: json['address'],
      latitude: json['latitude'] ?? '0.0000000',
      longitude: json['longitude'] ?? '0.0000000',
    );
  }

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

  factory ProfileCompleteness.fromJson(Map<String, dynamic> json) {
    return ProfileCompleteness(
      percentage: json['percentage'] ?? 0,
      completedFields: json['completed_fields'] ?? {},
      missingFields: json['missing_fields'] ?? {},
    );
  }

  @override
  List<Object?> get props => [percentage, completedFields, missingFields];
}

// lib/features/profile/data/models/profile_models.dart
// Add these classes to your existing profile_models.dart file

class UpdateProfileRequest {
  final String? fullName;
  final String? gender;
  final String? dob;
  final String? username;
  final String? preference;
  final String? relationshipStatus;
  final String? height;
  final String? noOfKids;
  final String? address;
  final double? latitude;
  final double? longitude;
  final String? sexualOrientation;
  final String? exercise;
  final String? educationLevel;
  final String? drinks;
  final String? smokes;
  final String? religion;
  final List<String>? languages;
  final List<String>? interests;
  final String? bio;
  final String? jobTitle;
  final String? employer;
  final String? pets;
  final File? profilePicture; // Add this field

  UpdateProfileRequest({
    this.fullName,
    this.gender,
    this.dob,
    this.username,
    this.preference,
    this.relationshipStatus,
    this.height,
    this.noOfKids,
    this.address,
    this.latitude,
    this.longitude,
    this.sexualOrientation,
    this.exercise,
    this.educationLevel,
    this.drinks,
    this.smokes,
    this.religion,
    this.languages,
    this.interests,
    this.bio,
    this.jobTitle,
    this.employer,
    this.pets,
    this.profilePicture, // Add this parameter
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};

    if (fullName != null) data['full_name'] = fullName;
    if (gender != null) data['gender'] = gender;
    if (dob != null) data['dob'] = dob;
    if (username != null) data['username'] = username;
    if (preference != null) data['preference'] = preference;
    if (relationshipStatus != null)
      data['relationship_status'] = relationshipStatus;
    if (height != null) data['height'] = height;
    if (noOfKids != null) data['no_of_kids'] = noOfKids;
    if (address != null) data['address'] = address;
    if (latitude != null) data['latitude'] = latitude;
    if (longitude != null) data['longitude'] = longitude;
    if (sexualOrientation != null)
      data['sexual_orientation'] = sexualOrientation;
    if (exercise != null) data['exercise'] = exercise;
    if (educationLevel != null) data['education_level'] = educationLevel;
    if (drinks != null) data['drinks'] = drinks;
    if (smokes != null) data['smokes'] = smokes;
    if (religion != null) data['religion'] = religion;
    if (languages != null) data['languages'] = languages;
    if (interests != null) data['interests'] = interests;
    if (bio != null) data['bio'] = bio;
    if (jobTitle != null) data['job_title'] = jobTitle;
    if (employer != null) data['employer'] = employer;
    if (pets != null) data['pets'] = pets;

    return data;
  }
}

class UpdateProfileResponse {
  final int status;
  final String message;
  final ProfileData? data;
  final List<dynamic> error;

  UpdateProfileResponse({
    required this.status,
    required this.message,
    this.data,
    required this.error,
  });

  factory UpdateProfileResponse.fromJson(Map<String, dynamic> json) {
    return UpdateProfileResponse(
      status: json['status'] ?? 0,
      message: json['message'] ?? '',
      data: json['data'] != null ? ProfileData.fromJson(json['data']) : null,
      error: json['error'] ?? [],
    );
  }
}
