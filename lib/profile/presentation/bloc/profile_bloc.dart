import 'dart:async';
import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import '../../data/models/profile_models.dart';
import '../../domain/repository/repo.dart';

part 'profile_event.dart';
part 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final ProfileRepository _repository;

  ProfileBloc(this._repository) : super(ProfileInitial()) {
    on<FetchProfileEvent>(_mapFetchProfileEventToState);
    on<RefreshProfileEvent>(_mapRefreshProfileEventToState);
    on<UpdateProfileEvent>(_mapUpdateProfileEventToState);
    on<DeleteAccountEvent>(_mapDeleteAccountEventToState);
  }

  FutureOr<void> _mapFetchProfileEventToState(
    FetchProfileEvent event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      emit(ProfileLoadingState());

      final response = await _repository.fetchProfile();

      if (response.status == 200 && response.data != null) {
        emit(ProfileLoadedState(profileData: response.data!));
        log("Profile fetched successfully");
      } else {
        final errorMessage = response.error.isNotEmpty
            ? response.error.first.toString()
            : response.message.isNotEmpty
            ? response.message
            : 'Failed to fetch profile';
        emit(ProfileErrorState(error: errorMessage));
      }
    } catch (e, stack) {
      log("Fetch profile error: ${e.toString()}");
      log(stack.toString());
      emit(ProfileErrorState(error: e.toString()));
    }
  }

  FutureOr<void> _mapRefreshProfileEventToState(
    RefreshProfileEvent event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      // Don't emit loading state for refresh to avoid UI flicker
      final response = await _repository.fetchProfile();

      if (response.status == 200 && response.data != null) {
        emit(ProfileLoadedState(profileData: response.data!));
        log("Profile refreshed successfully");
      } else {
        final errorMessage = response.error.isNotEmpty
            ? response.error.first.toString()
            : response.message.isNotEmpty
            ? response.message
            : 'Failed to refresh profile';
        emit(ProfileErrorState(error: errorMessage));
      }
    } catch (e, stack) {
      log("Refresh profile error: ${e.toString()}");
      log(stack.toString());
      emit(ProfileErrorState(error: e.toString()));
    }
  }

  FutureOr<void> _mapUpdateProfileEventToState(
    UpdateProfileEvent event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      emit(ProfileUpdatingState());

      final response = await _repository.updateProfile(event.request);

      if (response.status == 200 && response.data != null) {
        emit(ProfileUpdatedState(profileData: response.data!));
        log("Profile updated successfully");

        // Automatically transition to loaded state after a brief moment
        await Future.delayed(const Duration(milliseconds: 500));
        emit(ProfileLoadedState(profileData: response.data!));
      } else {
        final errorMessage = response.error.isNotEmpty
            ? response.error.first.toString()
            : response.message.isNotEmpty
            ? response.message
            : 'Failed to update profile';
        emit(ProfileUpdateErrorState(error: errorMessage));
      }
    } catch (e, stack) {
      log("Update profile error: ${e.toString()}");
      log(stack.toString());
      emit(ProfileUpdateErrorState(error: e.toString()));
    }
  }

  FutureOr<void> _mapDeleteAccountEventToState(
    DeleteAccountEvent event,
    Emitter<ProfileState> emit,
  ) async {
    try {
      emit(ProfileDeletingState());

      final response = await _repository.deleteAccount(event.reason);

      if (response.status == 200) {
        emit(ProfileDeletedState());
        log("Account deleted successfully");
      } else {
        final errorMessage = response.error.isNotEmpty
            ? response.error.first.toString()
            : response.message.isNotEmpty
            ? response.message
            : 'Failed to delete account';
        emit(ProfileDeleteErrorState(error: errorMessage));
      }
    } catch (e, stack) {
      log("Delete account error: ${e.toString()}");
      log(stack.toString());
      emit(ProfileDeleteErrorState(error: e.toString()));
    }
  }
}
