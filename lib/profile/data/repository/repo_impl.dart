// lib/features/profile/data/repository/profile_repository_impl.dart
import 'dart:developer';

import '../../../services/network_service.dart';
import '../../domain/repository/repo.dart';
import '../models/profile_models.dart';

class ProfileRepositoryImpl extends ProfileRepository {
  final NetworkService networkService;

  ProfileRepositoryImpl(this.networkService);

  @override
  Future<ProfileResponse> fetchProfile() async {
    try {
      final response = await networkService.call(
        '/api/user/profile',
        RequestMethod.get,
        requireAuth: true,
      );
      return ProfileResponse.fromJson(response.data);
    } catch (e, stack) {
      log("Fetch profile error: ${e.toString()}");
      log(stack.toString());
      rethrow;
    }
  }

  @override
  Future<UpdateProfileResponse> updateProfile(
    UpdateProfileRequest request,
  ) async {
    try {
      // If there's a profile picture, use multipart request
      if (request.profilePicture != null) {
        log("Updating profile with image");

        final response = await networkService.uploadWithMultipart(
          '/api/user/profile/update',
          fields: request.toJson(),
          files: {'profile_picture': request.profilePicture!},
          requireAuth: true,
        );

        return UpdateProfileResponse.fromJson(response.data);
      } else {
        // Regular JSON request if no file
        log("Updating profile without image");

        final response = await networkService.call(
          '/api/user/profile/update',
          RequestMethod.post,
          data: request.toJson(),
          requireAuth: true,
        );

        return UpdateProfileResponse.fromJson(response.data);
      }
    } catch (e, stack) {
      log("Update profile error: ${e.toString()}");
      log(stack.toString());
      rethrow;
    }
  }

  @override
  Future<dynamic> deleteAccount(String reason) async {
    try {
      final response = await networkService.call(
        '/api/user/account/delete',
        RequestMethod.post,
        data: {"reason": reason},
        requireAuth: true,
      );
      return response.data;
    } catch (e, stack) {
      log("Delete account error: ${e.toString()}");
      log(stack.toString());
      rethrow;
    }
  }
}
