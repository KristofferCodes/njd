import 'dart:async';
import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import '../../../services/session_manager.dart';
import '../../data/models/auth_models.dart';
import '../../data/models/login_models.dart';
import '../../domain/repository/abstract_repo.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _repository;
  UserRegistrationData _userData = const UserRegistrationData(
    email: '',
    userType: '',
  );

  AuthBloc(this._repository) : super(AuthInitial()) {
    on<RegisterUserEvent>(_mapRegisterUserEventToState);
    on<VerifyEmailEvent>(_mapVerifyEmailEventToState);
    on<ChangePasswordEvent>(_mapChangePasswordEventToState);
    on<UpdatePersonalInfoEvent>(_mapUpdatePersonalInfoEventToState);
    on<ResendOtpEvent>(_mapResendOtpEventToState);
    on<LoginUserEvent>(_mapLoginUserEventToState);

    // Local storage events
    on<StoreRelationshipStatusEvent>(_mapStoreRelationshipStatusEventToState);
    on<StoreFullNameEvent>(_mapStoreFullNameEventToState);
    on<StorePreferenceEvent>(_mapStorePreferenceEventToState);
    on<StoreSelectedImagesEvent>(_mapStoreSelectedImagesEventToState);
    on<StoreDateOfBirthEvent>(_mapStoreDateOfBirthEventToState);
    on<StoreGenderEvent>(_mapStoreGenderEventToState);
    on<ResetAuthStateEvent>(_mapResetAuthStateEventToState);
  }

  FutureOr<void> _mapRegisterUserEventToState(
    RegisterUserEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(RegisteringState());

      final request = RegisterRequest(
        email: event.email,
        userType: event.userType,
      );

      final response = await _repository.registerUser(request);

      // Store user data locally
      _userData = _userData.copyWith(
        email: event.email,
        userType: event.userType,
      );

      // IMPORTANT: Store the access token from registration response
      if (response.data?.accessToken != null
      // &&
      //     response.data!.user.emailVerifiedAt != null
      ) {
        await _storeAuthToken(response.data!.accessToken);
        await _storeEmail(event.email);
      }

      emit(RegisterSuccessState(response: response, userData: _userData));

      log("User registered successfully");
    } catch (e, stack) {
      log("Register user error: ${e.toString()}");
      log(stack.toString());
      emit(RegisterFailureState(error: e.toString()));
    }
  }

  // Helper method to store auth token
  Future<void> _storeAuthToken(String token) async {
    try {
      // Store token in SessionManager
      SessionManager.instance.authToken = token;
      SessionManager.instance.isLoggedIn = true;

      log("Auth token stored successfully in SessionManager");
    } catch (e) {
      log("Failed to store auth token: $e");
    }
  }

  Future<void> _storeEmail(String email) async {
    try {
      // Store token in SessionManager
      SessionManager.instance.email = email;
      SessionManager.instance.initialMail = true;

      log("email stored successfully in SessionManager");
    } catch (e) {
      log("Failed to store email: $e");
    }
  }

  FutureOr<void> _mapVerifyEmailEventToState(
    VerifyEmailEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(VerifyingEmailState());

      final request = VerifyEmailRequest(
        verificationCode: event.verificationCode,
      );

      final response = await _repository.verifyEmail(request);

      emit(VerifyEmailSuccessState(response: response, userData: _userData));

      log("Email verified successfully");
    } catch (e, stack) {
      log("Verify email error: ${e.toString()}");
      log(stack.toString());
      emit(VerifyEmailFailureState(error: e.toString()));
    }
  }

  FutureOr<void> _mapChangePasswordEventToState(
    ChangePasswordEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(ChangingPasswordState());

      final request = ChangePasswordRequest(password: event.password);

      final response = await _repository.changePassword(request);

      // Check if the response indicates success (status 200)
      if (response.status == 200) {
        emit(
          ChangePasswordSuccessState(response: response, userData: _userData),
        );
        log("Password changed successfully");
      } else {
        // Handle API returning non-200 status
        final errorMessage = response.error.isNotEmpty
            ? response.error.first.toString()
            : 'Failed to change password';
        emit(ChangePasswordFailureState(error: errorMessage));
      }
    } catch (e, stack) {
      log("Change password error: ${e.toString()}");
      log(stack.toString());
      emit(ChangePasswordFailureState(error: e.toString()));
    }
  }

  FutureOr<void> _mapUpdatePersonalInfoEventToState(
    UpdatePersonalInfoEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(UpdatingPersonalInfoState());

      // Update profile data
      final profileRequest = UpdateProfileRequest(
        preference: event.preference.toLowerCase(),
        relationshipStatus: event.relationshipStatus.toLowerCase(),
        fullName: event.fullName,
        gender: event.gender.toLowerCase(),
        dob: event.dob,
        // Add other fields like username, height, etc. as needed
        username: _generateUsername(event.fullName),
        height: "0", // Default value
        noOfKids: "0", // Default value
        address: "", // Will be updated later
        latitude: 0.0, // Will be updated later
        longitude: 0.0, // Will be updated later
      );

      final profileResponse = await _repository.updateProfile(profileRequest);

      // Upload profile pictures if any
      UploadProfilePictureResponse? pictureResponse;
      if (event.selectedImages.isNotEmpty) {
        pictureResponse = await _repository.uploadProfilePictures(
          event.selectedImages,
        );
      }

      emit(
        UpdatePersonalInfoSuccessState(
          profileResponse: profileResponse,
          pictureResponse: pictureResponse,
        ),
      );

      // Emit registration complete state
      emit(
        RegistrationCompleteState(
          message: "Registration completed successfully!",
        ),
      );

      log("Personal info updated successfully");
    } catch (e, stack) {
      log("Update personal info error: ${e.toString()}");
      log(stack.toString());
      emit(UpdatePersonalInfoFailureState(error: e.toString()));
    }
  }

  FutureOr<void> _mapResendOtpEventToState(
    ResendOtpEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(ResendingOtpState());

      final request = ResendOtpRequest(
        email: event.email,
        userType: event.userType,
      );

      final response = await _repository.resendOtp(request);

      emit(ResendOtpSuccessState(message: response.message));

      log("OTP resent successfully");
    } catch (e, stack) {
      log("Resend OTP error: ${e.toString()}");
      log(stack.toString());
      emit(ResendOtpFailureState(error: e.toString()));
    }
  }

  FutureOr<void> _mapLoginUserEventToState(
    LoginUserEvent event,
    Emitter<AuthState> emit,
  ) async {
    try {
      emit(LoginState());

      final request = LoginRequest(
        email: event.email,
        password: event.password,
      );

      final response = await _repository.loginUser(request);

      // Check if login was successful
      if (response.status == 200 &&
          response.data != null &&
          response.data!.user.emailVerifiedAt != null) {
        // Store the access token
        await _storeAuthToken(response.data!.accessToken);

        emit(
          LoginSuccessState(
            response: response,
            user: response.data!.user,
            shouldCheckDrafts: true,
          ),
        );

        log("User logged in successfully");
      } else if (response.data!.accessToken.isNotEmpty &&
              response.data!.user.emailVerifiedAt == null ||
          response.data!.accessToken.isNotEmpty &&
              response.data!.user.emailVerifiedAt == "null") {
        emit(VerifyEmailState(reason: 'Verify your email'));
      } else {
        final errorMessage = response.error.isNotEmpty
            ? response.error.first.toString()
            : response.message.isNotEmpty
            ? response.message
            : 'Login failed';
        emit(LoginFailureState(error: errorMessage));
      }
    } catch (e, stack) {
      log("Login user error: ${e.toString()}");
      log(stack.toString());
      emit(LoginFailureState(error: e.toString()));
    }
  }

  // Helper method to generate username from full name
  String _generateUsername(String fullName) {
    return fullName
        .toLowerCase()
        .replaceAll(' ', '')
        .replaceAll(RegExp(r'[^a-zA-Z0-9]'), '');
  }

  // Local storage events (no API calls)
  FutureOr<void> _mapStoreRelationshipStatusEventToState(
    StoreRelationshipStatusEvent event,
    Emitter<AuthState> emit,
  ) async {
    _userData = _userData.copyWith(
      relationshipStatus: event.relationshipStatus,
    );
    emit(DataStoredState(userData: _userData));
  }

  FutureOr<void> _mapStoreFullNameEventToState(
    StoreFullNameEvent event,
    Emitter<AuthState> emit,
  ) async {
    _userData = _userData.copyWith(fullName: event.fullName);
    emit(DataStoredState(userData: _userData));
  }

  FutureOr<void> _mapStorePreferenceEventToState(
    StorePreferenceEvent event,
    Emitter<AuthState> emit,
  ) async {
    _userData = _userData.copyWith(preference: event.preference);
    emit(DataStoredState(userData: _userData));
  }

  FutureOr<void> _mapStoreSelectedImagesEventToState(
    StoreSelectedImagesEvent event,
    Emitter<AuthState> emit,
  ) async {
    _userData = _userData.copyWith(selectedImages: event.selectedImages);
    emit(DataStoredState(userData: _userData));
  }

  FutureOr<void> _mapStoreDateOfBirthEventToState(
    StoreDateOfBirthEvent event,
    Emitter<AuthState> emit,
  ) async {
    _userData = _userData.copyWith(dob: event.dob);
    emit(DataStoredState(userData: _userData));
  }

  FutureOr<void> _mapStoreGenderEventToState(
    StoreGenderEvent event,
    Emitter<AuthState> emit,
  ) async {
    _userData = _userData.copyWith(gender: event.gender);
    emit(DataStoredState(userData: _userData));
  }

  FutureOr<void> _mapResetAuthStateEventToState(
    ResetAuthStateEvent event,
    Emitter<AuthState> emit,
  ) async {
    _userData = const UserRegistrationData(email: '', userType: '');
    emit(AuthInitial());
  }
}
