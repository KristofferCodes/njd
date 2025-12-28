enum Environment { development, staging, qa, production }

class UrlConfig {
  static Environment environment = Environment.staging;

  static late String STAGING_URL;
  static late String PRODUCTION_URL;
  static late String imageBaseUrl;
  static late String dojahTestAppId;
  static late String dojahTestPublicKey;

  static String get coreBaseUrl => 'https://njd.findartisansnigeria.com';

  static String get signin => '$coreBaseUrl/user/auth/login';
  static String get cloudinary =>
      '$coreBaseUrl/system/cloudinary/upload-signature';
  static String get userContent => '$coreBaseUrl/user/content';
}
