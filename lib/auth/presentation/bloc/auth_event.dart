part of 'auth_bloc.dart';

@immutable
abstract class AuthEvent extends Equatable {}

class RegisterUserEvent extends AuthEvent {
  final String email;
  final String userType;

  RegisterUserEvent({required this.email, required this.userType});

  @override
  List<Object?> get props => [email, userType];
}

class VerifyEmailEvent extends AuthEvent {
  final int verificationCode;

  VerifyEmailEvent({required this.verificationCode});

  @override
  List<Object?> get props => [verificationCode];
}

class ChangePasswordEvent extends AuthEvent {
  final String password;

  ChangePasswordEvent({required this.password});

  @override
  List<Object?> get props => [password];
}

class UpdatePersonalInfoEvent extends AuthEvent {
  final String relationshipStatus;
  final String fullName;
  final String preference;
  final String gender;
  final String dob;
  final List<String> selectedImages;

  UpdatePersonalInfoEvent({
    required this.relationshipStatus,
    required this.fullName,
    required this.preference,
    required this.gender,
    required this.dob,
    required this.selectedImages,
  });

  @override
  List<Object?> get props => [
    relationshipStatus,
    fullName,
    preference,
    gender,
    dob,
    selectedImages,
  ];
}

// Local events for storing data without API calls
class StoreRelationshipStatusEvent extends AuthEvent {
  final String relationshipStatus;

  StoreRelationshipStatusEvent({required this.relationshipStatus});

  @override
  List<Object?> get props => [relationshipStatus];
}

class StoreFullNameEvent extends AuthEvent {
  final String fullName;

  StoreFullNameEvent({required this.fullName});

  @override
  List<Object?> get props => [fullName];
}

class StorePreferenceEvent extends AuthEvent {
  final String preference;

  StorePreferenceEvent({required this.preference});

  @override
  List<Object?> get props => [preference];
}

class StoreSelectedImagesEvent extends AuthEvent {
  final List<String> selectedImages;

  StoreSelectedImagesEvent({required this.selectedImages});

  @override
  List<Object?> get props => [selectedImages];
}

class StoreDateOfBirthEvent extends AuthEvent {
  final String dob;

  StoreDateOfBirthEvent({required this.dob});

  @override
  List<Object?> get props => [dob];
}

class StoreGenderEvent extends AuthEvent {
  final String gender;

  StoreGenderEvent({required this.gender});

  @override
  List<Object?> get props => [gender];
}

class ResetAuthStateEvent extends AuthEvent {
  @override
  List<Object?> get props => [];
}

class ResendOtpEvent extends AuthEvent {
  final String email;
  final String userType;

  ResendOtpEvent({required this.email, required this.userType});

  @override
  List<Object?> get props => [email, userType];
}

class LoginUserEvent extends AuthEvent {
  final String email;
  final String password;

  LoginUserEvent({required this.email, required this.password});

  @override
  List<Object> get props => [email, password];
}
