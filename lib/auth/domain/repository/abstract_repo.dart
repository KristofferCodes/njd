import '../../data/models/auth_models.dart';
import '../../data/models/login_models.dart';

abstract class AuthRepository {
  Future<RegisterResponse> registerUser(RegisterRequest request);
  Future<VerifyEmailResponse> verifyEmail(VerifyEmailRequest request);
  Future<ChangePasswordResponse> changePassword(ChangePasswordRequest request);
  Future<UpdateProfileResponse> updateProfile(UpdateProfileRequest request);
  Future<UploadProfilePictureResponse> uploadProfilePictures(
    List<String> imagePaths,
  );
  Future<ResendOtpResponse> resendOtp(ResendOtpRequest request);
  Future<LoginResponse> loginUser(LoginRequest request);
}
