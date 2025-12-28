// lib/features/profile/domain/repository/profile_repository.dart
import '../../data/models/profile_models.dart';

abstract class ProfileRepository {
  Future<ProfileResponse> fetchProfile();
  Future<UpdateProfileResponse> updateProfile(UpdateProfileRequest request);
  Future<dynamic> deleteAccount(String reason);
}
