part of 'auth_bloc.dart';

@immutable
abstract class AuthState extends Equatable {}

class AuthInitial extends AuthState {
  @override
  List<Object?> get props => [];
}

// Registration States
class RegisteringState extends AuthState {
  @override
  List<Object?> get props => [];
}

class RegisterSuccessState extends AuthState {
  final RegisterResponse response;
  final UserRegistrationData userData;

  RegisterSuccessState({required this.response, required this.userData});

  @override
  List<Object?> get props => [response, userData];
}

class RegisterFailureState extends AuthState {
  final String error;

  RegisterFailureState({required this.error});

  @override
  List<Object?> get props => [error];
}

// Email Verification States
class VerifyingEmailState extends AuthState {
  @override
  List<Object?> get props => [];
}

class VerifyEmailSuccessState extends AuthState {
  final VerifyEmailResponse response;
  final UserRegistrationData userData;

  VerifyEmailSuccessState({required this.response, required this.userData});

  @override
  List<Object?> get props => [response, userData];
}

class VerifyEmailFailureState extends AuthState {
  final String error;

  VerifyEmailFailureState({required this.error});

  @override
  List<Object?> get props => [error];
}

// Change Password States
class ChangingPasswordState extends AuthState {
  @override
  List<Object?> get props => [];
}

class ChangePasswordSuccessState extends AuthState {
  final ChangePasswordResponse response;
  final UserRegistrationData userData;

  ChangePasswordSuccessState({required this.response, required this.userData});

  @override
  List<Object?> get props => [response, userData];
}

class ChangePasswordFailureState extends AuthState {
  final String error;

  ChangePasswordFailureState({required this.error});

  @override
  List<Object?> get props => [error];
}

// Personal Info Update States
class UpdatingPersonalInfoState extends AuthState {
  @override
  List<Object?> get props => [];
}

class UpdatePersonalInfoSuccessState extends AuthState {
  final UpdateProfileResponse profileResponse;
  final UploadProfilePictureResponse? pictureResponse;

  UpdatePersonalInfoSuccessState({
    required this.profileResponse,
    this.pictureResponse,
  });

  @override
  List<Object?> get props => [profileResponse, pictureResponse];
}

class UpdatePersonalInfoFailureState extends AuthState {
  final String error;

  UpdatePersonalInfoFailureState({required this.error});

  @override
  List<Object?> get props => [error];
}

// Local Storage States (no API calls)
class DataStoredState extends AuthState {
  final UserRegistrationData userData;

  DataStoredState({required this.userData});

  @override
  List<Object?> get props => [userData];
}

// Complete Registration Success State
class RegistrationCompleteState extends AuthState {
  final String message;

  RegistrationCompleteState({required this.message});

  @override
  List<Object?> get props => [message];
}

class ResendingOtpState extends AuthState {
  @override
  List<Object?> get props => [];
}

class ResendOtpSuccessState extends AuthState {
  final String message;

  ResendOtpSuccessState({required this.message});

  @override
  List<Object?> get props => [message];
}

class ResendOtpFailureState extends AuthState {
  final String error;

  ResendOtpFailureState({required this.error});

  @override
  List<Object?> get props => [error];
}

class LoginState extends AuthState {
  @override
  List<Object?> get props => [];
}

class VerifyEmailState extends AuthState {
  final String reason;

  VerifyEmailState({required this.reason});

  @override
  List<Object> get props => [reason];
}

class LoginSuccessState extends AuthState {
  final LoginResponse response;
  final LoginUser user;
  final bool shouldCheckDrafts;

  LoginSuccessState({
    required this.response,
    required this.user,
    this.shouldCheckDrafts = false,
  });

  @override
  List<Object> get props => [response, user, shouldCheckDrafts];
}

class LoginFailureState extends AuthState {
  final String error;

  LoginFailureState({required this.error});

  @override
  List<Object> get props => [error];
}
