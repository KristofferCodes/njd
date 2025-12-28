// auth_repository_impl.dart
import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';
import '../../../services/network_service.dart';
import '../../domain/repository/abstract_repo.dart';
import '../models/auth_models.dart';
import '../models/login_models.dart';

class AuthRepositoryImpl extends AuthRepository {
  final NetworkService networkService;

  AuthRepositoryImpl(this.networkService);

  @override
  Future<LoginResponse> loginUser(LoginRequest request) async {
    try {
      final response = await networkService.call(
        '/api/login',
        RequestMethod.post,
        data: request.toJson(),
        requireAuth: false, // Login doesn't require existing auth
      );
      return LoginResponse.fromJson(response.data);
    } catch (e, stack) {
      log("Login user error: ${e.toString()}");
      log(stack.toString());
      rethrow;
    }
  }

  @override
  Future<RegisterResponse> registerUser(RegisterRequest request) async {
    try {
      final response = await networkService.call(
        '/api/register',
        RequestMethod.post,
        data: request.toJson(),
      );
      return RegisterResponse.fromJson(response.data);
    } catch (e, stack) {
      log("Register user error: ${e.toString()}");
      log(stack.toString());
      rethrow;
    }
  }

  @override
  Future<VerifyEmailResponse> verifyEmail(VerifyEmailRequest request) async {
    try {
      final response = await networkService.call(
        '/api/user/verify',
        RequestMethod.post,
        data: request.toJson(),
      );
      return VerifyEmailResponse.fromJson(response.data);
    } catch (e, stack) {
      log("Verify email error: ${e.toString()}");
      log(stack.toString());
      rethrow;
    }
  }

  @override
  Future<ChangePasswordResponse> changePassword(
    ChangePasswordRequest request,
  ) async {
    try {
      final response = await networkService.call(
        '/api/user/change-default-password',
        RequestMethod.post,
        data: request.toJson(),
      );
      return ChangePasswordResponse.fromJson(response.data);
    } catch (e, stack) {
      log("Change password error: ${e.toString()}");
      log(stack.toString());
      rethrow;
    }
  }

  @override
  Future<UpdateProfileResponse> updateProfile(
    UpdateProfileRequest request,
  ) async {
    try {
      final response = await networkService.call(
        '/api/user/profile/update',
        RequestMethod.post,
        data: request.toJson(),
      );
      return UpdateProfileResponse.fromJson(response.data);
    } catch (e, stack) {
      log("Update profile error: ${e.toString()}");
      log(stack.toString());
      rethrow;
    }
  }

  // @override
  // Future<UploadProfilePictureResponse> uploadProfilePictures(
  //   List<String> imagePaths,
  // ) async {
  //   try {
  //     FormData formData = FormData();

  //     // Add each image file
  //     for (int i = 0; i < imagePaths.length; i++) {
  //       String fileName = imagePaths[i].split('/').last;
  //       formData.files.add(
  //         MapEntry(
  //           'picture', // The API expects 'file' as the key for images
  //           await MultipartFile.fromFile(
  //             imagePaths[i],
  //             filename: fileName,
  //             contentType: _getContentType(imagePaths[i]),
  //           ),
  //         ),
  //       );
  //     }

  //     final response = await networkService.call(
  //       '/api/user/profile/picture/upload',
  //       RequestMethod.upload,
  //       formData: formData,
  //     );

  //     return UploadProfilePictureResponse.fromJson(response.data);
  //   } catch (e, stack) {
  //     log("Upload profile pictures error: ${e.toString()}");
  //     log(stack.toString());
  //     rethrow;
  //   }
  // }

  @override
  Future<UploadProfilePictureResponse> uploadProfilePictures(
    List<String> imagePaths,
  ) async {
    try {
      final response = await networkService.uploadProfilePicture(imagePaths);
      return UploadProfilePictureResponse.fromJson(response.data);
    } catch (e, stack) {
      log("Upload profile pictures error: ${e.toString()}");
      log(stack.toString());
      rethrow;
    }
  }

  @override
  Future<ResendOtpResponse> resendOtp(ResendOtpRequest request) async {
    try {
      final response = await networkService.call(
        '/api/user/otp/resend',
        RequestMethod.post,
        data: request.toJson(),
        requireAuth: false, // Resend OTP typically doesn't require auth
      );
      return ResendOtpResponse.fromJson(response.data);
    } catch (e, stack) {
      log("Resend OTP error: ${e.toString()}");
      log(stack.toString());
      rethrow;
    }
  }
}

// Helper function to determine content type based on file extension
MediaType _getContentType(String filePath) {
  String extension = filePath.split('.').last.toLowerCase();
  switch (extension) {
    case 'jpg':
    case 'jpeg':
      return MediaType('image', 'jpeg');
    case 'png':
      return MediaType('image', 'png');
    case 'gif':
      return MediaType('image', 'gif');
    case 'webp':
      return MediaType('image', 'webp');
    default:
      return MediaType('image', 'jpeg'); // Default fallback
  }
}
