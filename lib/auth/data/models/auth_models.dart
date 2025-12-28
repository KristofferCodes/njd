// auth_models.dart
import 'package:equatable/equatable.dart';

// Register Request/Response
class RegisterRequest extends Equatable {
  final String email;
  final String userType;

  const RegisterRequest({required this.email, required this.userType});

  Map<String, dynamic> toJson() => {'email': email, 'user_type': userType};

  @override
  List<Object?> get props => [email, userType];
}

class RegisterResponse extends Equatable {
  final String message;
  final int status;
  final RegisterData? data;
  final List<dynamic> error;

  const RegisterResponse({
    required this.message,
    required this.status,
    this.data,
    required this.error,
  });

  factory RegisterResponse.fromJson(Map<String, dynamic> json) =>
      RegisterResponse(
        message: json['message'] ?? '',
        status: json['status'] ?? 200,
        data: json['data'] != null ? RegisterData.fromJson(json['data']) : null,
        error: json['error'] ?? [],
      );

  @override
  List<Object?> get props => [message, status, data, error];
}

class RegisterData extends Equatable {
  final UserData user;
  final String timeOfDay;
  final String accessToken;
  final String tokenType;
  final String? expiresIn;

  const RegisterData({
    required this.user,
    required this.timeOfDay,
    required this.accessToken,
    required this.tokenType,
    this.expiresIn,
  });

  factory RegisterData.fromJson(Map<String, dynamic> json) => RegisterData(
    user: UserData.fromJson(json['user']),
    timeOfDay: json['time_of_day'] ?? '',
    accessToken: json['access_token'] ?? '',
    tokenType: json['token_type'] ?? 'bearer',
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

class UserData extends Equatable {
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

  const UserData({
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
  });

  factory UserData.fromJson(Map<String, dynamic> json) => UserData(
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
  ];
}

// Verify Email Request/Response
class VerifyEmailRequest extends Equatable {
  final int verificationCode;

  const VerifyEmailRequest({required this.verificationCode});

  Map<String, dynamic> toJson() => {'verification_code': verificationCode};

  @override
  List<Object?> get props => [verificationCode];
}

class VerifyEmailResponse extends Equatable {
  final String message;
  final int status;
  final VerifyEmailData? data;

  const VerifyEmailResponse({
    required this.message,
    required this.status,
    this.data,
  });

  factory VerifyEmailResponse.fromJson(Map<String, dynamic> json) =>
      VerifyEmailResponse(
        message: json['message'] ?? '',
        status: json['status'] ?? 200,
        data: json['data'] != null
            ? VerifyEmailData.fromJson(json['data'])
            : null,
      );

  @override
  List<Object?> get props => [message, status, data];
}

class VerifyEmailData extends Equatable {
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
  final String? lastLoginAt;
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
  final String? languages;
  final List<dynamic>? interests;
  final List<Picture>? pictures;
  final int walletBalance;
  final UserAddress? address;
  final ProfileCompleteness? profileCompleteness;

  const VerifyEmailData({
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
    this.lastLoginAt,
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
    this.address,
    this.profileCompleteness,
  });

  factory VerifyEmailData.fromJson(Map<String, dynamic> json) =>
      VerifyEmailData(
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
        lastLoginAt: json['last_login_at'],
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
        languages: json['languages'],
        interests: json['interests'] as List<dynamic>?,
        pictures: json['pictures'] != null
            ? (json['pictures'] as List)
                  .map((e) => Picture.fromJson(e))
                  .toList()
            : null,
        walletBalance: json['wallet_balance'] ?? 0,
        address: json['address'] != null
            ? UserAddress.fromJson(json['address'])
            : null,
        profileCompleteness: json['profile_completeness'] != null
            ? ProfileCompleteness.fromJson(json['profile_completeness'])
            : null,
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
    lastLoginAt,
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

  @override
  List<Object?> get props => [id, fileUrl];
}

class UserAddress extends Equatable {
  final String? address;
  final double? latitude;
  final double? longitude;

  const UserAddress({this.address, this.latitude, this.longitude});

  factory UserAddress.fromJson(Map<String, dynamic> json) => UserAddress(
    address: json['address'],
    latitude: json['latitude'] != null
        ? double.tryParse(json['latitude'].toString())
        : null,
    longitude: json['longitude'] != null
        ? double.tryParse(json['longitude'].toString())
        : null,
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

// class ProfileCompleteness extends Equatable {
//   final int percentage;
//   final Map<String, dynamic> completedFields;
//   final Map<String, dynamic> missingFields;

//   const ProfileCompleteness({
//     required this.percentage,
//     required this.completedFields,
//     required this.missingFields,
//   });

//   factory ProfileCompleteness.fromJson(Map<String, dynamic> json) =>
//       ProfileCompleteness(
//         percentage: json['percentage'] ?? 0,
//         completedFields: Map<String, dynamic>.from(
//           json['completed_fields'] ?? {},
//         ),
//         missingFields: Map<String, dynamic>.from(json['missing_fields'] ?? {}),
//       );

//   @override
//   List<Object?> get props => [percentage, completedFields, missingFields];
// }

// Change Password Request/Response
class ChangePasswordRequest extends Equatable {
  final String password;

  const ChangePasswordRequest({required this.password});

  Map<String, dynamic> toJson() => {'password': password};

  @override
  List<Object?> get props => [password];
}

class ChangePasswordResponse extends Equatable {
  final String message;
  final int status;
  final List<dynamic> data;
  final List<dynamic> error;

  const ChangePasswordResponse({
    required this.message,
    required this.status,
    required this.data,
    required this.error,
  });

  factory ChangePasswordResponse.fromJson(Map<String, dynamic> json) =>
      ChangePasswordResponse(
        message: json['message'] ?? '',
        status: json['status'] ?? 200,
        data: List<dynamic>.from(json['data'] ?? []),
        error: List<dynamic>.from(json['error'] ?? []),
      );

  @override
  List<Object?> get props => [message, status, data, error];
}

class UpdateProfileRequest extends Equatable {
  final String? preference;
  final String? relationshipStatus;
  final String? fullName;
  final String? gender;
  final String? dob;
  final String? username;
  final String? height;
  final String? noOfKids;
  final String? address;
  final double? latitude;
  final double? longitude;

  const UpdateProfileRequest({
    this.preference,
    this.relationshipStatus,
    this.fullName,
    this.gender,
    this.dob,
    this.username,
    this.height,
    this.noOfKids,
    this.address,
    this.latitude,
    this.longitude,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    if (preference != null) data['preference'] = preference;
    if (relationshipStatus != null)
      data['relationship_status'] = relationshipStatus;
    if (fullName != null) data['full_name'] = fullName;
    if (gender != null) data['gender'] = gender;
    if (dob != null) data['dob'] = dob;
    if (username != null) data['username'] = username;
    if (height != null) data['height'] = height;
    if (noOfKids != null) data['no_of_kids'] = noOfKids;
    if (address != null) data['address'] = address;
    if (latitude != null) data['latitude'] = latitude;
    if (longitude != null) data['longitude'] = longitude;
    return data;
  }

  @override
  List<Object?> get props => [
    preference,
    relationshipStatus,
    fullName,
    gender,
    dob,
    username,
    height,
    noOfKids,
    address,
    latitude,
    longitude,
  ];
}

class UpdateProfileResponse extends Equatable {
  final String message;
  final int status; // Changed from bool to int
  final UpdateProfileData? data;
  final List<dynamic> error;

  const UpdateProfileResponse({
    required this.message,
    required this.status,
    this.data,
    this.error = const [],
  });

  factory UpdateProfileResponse.fromJson(Map<String, dynamic> json) =>
      UpdateProfileResponse(
        message: json['message'] ?? '',
        status: json['status'] ?? 0, // Handle as int
        data: json['data'] != null
            ? UpdateProfileData.fromJson(json['data'])
            : null,
        error: json['error'] ?? [],
      );

  @override
  List<Object?> get props => [message, status, data, error];
}

class UpdateProfileData extends Equatable {
  final int? id;
  final bool? isActive;
  final String? userType;
  final String? fullName;
  final String? username;
  final String? email;
  final String? gender;
  final String? dob;
  final String? phone;
  final String? photo;
  final String? preference;
  final String? relationshipStatus;
  final int? mustChangePassword;
  final String? emailVerifiedAt;
  final String? bio;
  final String? jobTitle;
  final String? employer;
  final double? height;
  final int? weight;
  final String? sexualOrientation;
  final String? exercise;
  final String? educationLevel;
  final int? noOfKids;
  final String? drinks;
  final String? smokes;
  final String? pets;
  final String? religion;
  final String? value;
  final String? languages;
  final List<String>? interests;
  final List<Picture>? pictures;
  final int? walletBalance;
  final ProfileAddress? address;
  final ProfileCompleteness? profileCompleteness;

  const UpdateProfileData({
    this.id,
    this.isActive,
    this.userType,
    this.fullName,
    this.username,
    this.email,
    this.gender,
    this.dob,
    this.phone,
    this.photo,
    this.preference,
    this.relationshipStatus,
    this.mustChangePassword,
    this.emailVerifiedAt,
    this.bio,
    this.jobTitle,
    this.employer,
    this.height,
    this.weight,
    this.sexualOrientation,
    this.exercise,
    this.educationLevel,
    this.noOfKids,
    this.drinks,
    this.smokes,
    this.pets,
    this.religion,
    this.value,
    this.languages,
    this.interests,
    this.pictures,
    this.walletBalance,
    this.address,
    this.profileCompleteness,
  });

  factory UpdateProfileData.fromJson(Map<String, dynamic> json) =>
      UpdateProfileData(
        id: json['id'],
        isActive: json['is_active'],
        userType: json['user_type'],
        fullName: json['full_name'],
        username: json['username'],
        email: json['email'],
        gender: json['gender'],
        dob: json['dob'],
        phone: json['phone'],
        photo: json['photo'],
        preference: json['preference'],
        relationshipStatus: json['relationship_status'],
        mustChangePassword: json['must_change_password'],
        emailVerifiedAt: json['email_verified_at'],
        bio: json['bio'],
        jobTitle: json['job_title'],
        employer: json['employer'],
        height: json['height']?.toDouble(),
        weight: json['weight'],
        sexualOrientation: json['sexual_orientation'],
        exercise: json['exercise'],
        educationLevel: json['education_level'],
        noOfKids: json['no_of_kids'],
        drinks: json['drinks'],
        smokes: json['smokes'],
        pets: json['pets'],
        religion: json['religion'],
        value: json['value'],
        languages: json['languages'],
        interests: json['interests']?.cast<String>(),
        pictures: json['pictures'] != null
            ? (json['pictures'] as List)
                  .map((e) => Picture.fromJson(e))
                  .toList()
            : null,
        walletBalance: json['wallet_balance'],
        address: json['address'] != null
            ? ProfileAddress.fromJson(json['address'])
            : null,
        profileCompleteness: json['profile_completeness'] != null
            ? ProfileCompleteness.fromJson(json['profile_completeness'])
            : null,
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

// class Picture extends Equatable {
//   final int id;
//   final String fileUrl;

//   const Picture({
//     required this.id,
//     required this.fileUrl,
//   });

//   factory Picture.fromJson(Map<String, dynamic> json) => Picture(
//     id: json['id'] ?? 0,
//     fileUrl: json['file_url'] ?? '',
//   );

//   @override
//   List<Object?> get props => [id, fileUrl];
// }

class ProfileAddress extends Equatable {
  final String? address;
  final String? latitude;
  final String? longitude;

  const ProfileAddress({this.address, this.latitude, this.longitude});

  factory ProfileAddress.fromJson(Map<String, dynamic> json) => ProfileAddress(
    address: json['address'],
    latitude: json['latitude'],
    longitude: json['longitude'],
  );

  @override
  List<Object?> get props => [address, latitude, longitude];
}

// class ProfileCompleteness extends Equatable {
//   final int? percentage;
//   final Map<String, dynamic>? completedFields;
//   final Map<String, dynamic>? missingFields;

//   const ProfileCompleteness({
//     this.percentage,
//     this.completedFields,
//     this.missingFields,
//   });

//   factory ProfileCompleteness.fromJson(Map<String, dynamic> json) =>
//       ProfileCompleteness(
//         percentage: json['percentage'],
//         completedFields: json['completed_fields'],
//         missingFields: json['missing_fields'],
//       );

//   @override
//   List<Object?> get props => [percentage, completedFields, missingFields];
// }

// Upload Profile Picture Response
class UploadProfilePictureResponse extends Equatable {
  final String message;
  final int status;
  final String? data; // Changed to String (single URL)
  final List<dynamic> error;

  const UploadProfilePictureResponse({
    required this.message,
    required this.status,
    this.data,
    this.error = const [],
  });

  factory UploadProfilePictureResponse.fromJson(Map<String, dynamic> json) =>
      UploadProfilePictureResponse(
        message: json['message'] ?? '',
        status: json['status'] ?? 0,
        data: json['data'] as String?, // Direct string URL
        error: json['error'] != null ? List.from(json['error']) : [],
      );

  Map<String, dynamic> toJson() => {
    'message': message,
    'status': status,
    'data': data,
    'error': error,
  };

  @override
  List<Object?> get props => [message, status, data, error];
}

// Local data model for storing user registration data
class UserRegistrationData extends Equatable {
  final String email;
  final String userType;
  final String? relationshipStatus;
  final String? fullName;
  final String? preference;
  final String? gender;
  final String? dob;
  final List<String>? selectedImages;

  const UserRegistrationData({
    required this.email,
    required this.userType,
    this.relationshipStatus,
    this.fullName,
    this.preference,
    this.gender,
    this.dob,
    this.selectedImages,
  });

  UserRegistrationData copyWith({
    String? email,
    String? userType,
    String? relationshipStatus,
    String? fullName,
    String? preference,
    String? gender,
    String? dob,
    List<String>? selectedImages,
  }) {
    return UserRegistrationData(
      email: email ?? this.email,
      userType: userType ?? this.userType,
      relationshipStatus: relationshipStatus ?? this.relationshipStatus,
      fullName: fullName ?? this.fullName,
      preference: preference ?? this.preference,
      gender: gender ?? this.gender,
      dob: dob ?? this.dob,
      selectedImages: selectedImages ?? this.selectedImages,
    );
  }

  @override
  List<Object?> get props => [
    email,
    userType,
    relationshipStatus,
    fullName,
    preference,
    gender,
    dob,
    selectedImages,
  ];
}

// Resend OTP Request/Response
class ResendOtpRequest extends Equatable {
  final String email;
  final String userType;

  const ResendOtpRequest({required this.email, required this.userType});

  Map<String, dynamic> toJson() => {'email': email, 'user_type': userType};

  @override
  List<Object?> get props => [email, userType];
}

class ResendOtpResponse extends Equatable {
  final String message;
  final int status;
  final dynamic data;

  const ResendOtpResponse({
    required this.message,
    required this.status,
    this.data,
  });

  factory ResendOtpResponse.fromJson(Map<String, dynamic> json) =>
      ResendOtpResponse(
        message: json['message'] ?? '',
        status: json['status'] ?? 200,
        data: json['data'],
      );

  @override
  List<Object?> get props => [message, status, data];
}
