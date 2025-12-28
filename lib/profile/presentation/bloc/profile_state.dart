part of 'profile_bloc.dart';

@immutable
abstract class ProfileState extends Equatable {}

class ProfileInitial extends ProfileState {
  @override
  List<Object?> get props => [];
}

class ProfileLoadingState extends ProfileState {
  @override
  List<Object?> get props => [];
}

class ProfileLoadedState extends ProfileState {
  final ProfileData profileData;

  ProfileLoadedState({required this.profileData});

  @override
  List<Object?> get props => [profileData];
}

class ProfileErrorState extends ProfileState {
  final String error;

  ProfileErrorState({required this.error});

  @override
  List<Object?> get props => [error];
}

class ProfileUpdatingState extends ProfileState {
  @override
  List<Object?> get props => [];
}

class ProfileUpdatedState extends ProfileState {
  final ProfileData profileData;

  ProfileUpdatedState({required this.profileData});

  @override
  List<Object?> get props => [profileData];
}

class ProfileUpdateErrorState extends ProfileState {
  final String error;

  ProfileUpdateErrorState({required this.error});

  @override
  List<Object?> get props => [error];
}

class ProfileDeletingState extends ProfileState {
  @override
  List<Object?> get props => [];
}

class ProfileDeletedState extends ProfileState {
  @override
  List<Object?> get props => [];
}

class ProfileDeleteErrorState extends ProfileState {
  final String error;

  ProfileDeleteErrorState({required this.error});

  @override
  List<Object?> get props => [error];
}
