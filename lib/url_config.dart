enum Environment { development, staging, qa, production }

class UrlConfig {
  static Environment environment = Environment.staging;

  static const String facePlusTestApiKey = String.fromEnvironment(
    'FACE_PLUS_TEST_API_KEY',
  );
  static const String facePlusTestApiSecret = String.fromEnvironment(
    'FACE_PLUS_TEST_API_SECRET',
  );
  static const String messageUserEmail = String.fromEnvironment(
    'MESSAGE_USER_EMAIL',
  );
  static const String messageUserPassKey = String.fromEnvironment(
    'MESSAGE_USER_PASSKEY',
  );

  static late String STAGING_URL;
  static late String PRODUCTION_URL;
  static late String imageBaseUrl;
  static late String dojahTestAppId;
  static late String dojahTestPublicKey;

  static String get coreBaseUrl => 'https://dev.api.turrugo.com/api/v1';

  static String get signin => '$coreBaseUrl/user/auth/login';
  static String get cloudinary =>
      '$coreBaseUrl/system/cloudinary/upload-signature';
  static String get userContent => '$coreBaseUrl/user/content';
  static String get userContents => '$coreBaseUrl/user/content/';
  static String get fetchSpace => '$coreBaseUrl/user/space/me';
  static String get postSpace => '$coreBaseUrl/user/space';
  static String get signup => '$coreBaseUrl/user/auth/register';
  static String get resend_otp => '$coreBaseUrl/user/auth/otp/resend';
  static String get forgot_password => '$coreBaseUrl/auth/forgot-password';
  static String get verify_otp => '$coreBaseUrl/user/auth/otp/verify';
  static String get verify_otp2 => '$coreBaseUrl/auth/verify-email/';
  static String get reset_password => '$coreBaseUrl/auth/reset-password';
  static String get updatepassword => '$coreBaseUrl/user/update-password';
  static String get getEmail => '$coreBaseUrl/user/reset-password';
  static String get verifypasswordotp =>
      '$coreBaseUrl/user/password-reset-code';
  static String get changeuserPassword =>
      '$coreBaseUrl/user/reset-password/verify';
  static String get changeUserPassword =>
      '$coreBaseUrl/user/reset-password/change-password';
  static String get createSpace => '$coreBaseUrl/user/space';

  static String get categories => '$coreBaseUrl/system/category';
  static String get userInterest => '$coreBaseUrl/user/interest';

  static String get ticker => '$coreBaseUrl/user/support';
  static String get notification => '$coreBaseUrl/user/notification';
}
