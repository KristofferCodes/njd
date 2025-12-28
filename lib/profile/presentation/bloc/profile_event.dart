part of 'profile_bloc.dart';

@immutable
abstract class ProfileEvent extends Equatable {}

class FetchProfileEvent extends ProfileEvent {
  @override
  List<Object?> get props => [];
}

class RefreshProfileEvent extends ProfileEvent {
  @override
  List<Object?> get props => [];
}

class UpdateProfileEvent extends ProfileEvent {
  final UpdateProfileRequest request;

  UpdateProfileEvent({required this.request});

  @override
  List<Object?> get props => [request];
}

class DeleteAccountEvent extends ProfileEvent {
  final String reason;

  DeleteAccountEvent({required this.reason});

  @override
  List<Object?> get props => [reason];
}
