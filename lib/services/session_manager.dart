import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../navigator/routes.dart';

class SessionManager {
  static final SessionManager _instance = SessionManager._internal();
  static SessionManager get instance => _instance;

  SessionManager._internal();

  // Runtime state
  Map<String, dynamic>? _usersData;
  String? _authToken;
  bool? _isLoggedIn;
  bool? _initialMail;
  bool? _hasOnboarded;
  bool? _hasCompletedProfile;
  bool? _hasEmailVerified;
  bool? _hasPassword;
  DateTime? _tokenExpiry;

  // Keys for persistent storage
  static const String _keyUserData = 'user_data';
  static const String _keyHasEmailVerified = 'has_email_verified';
  static const String _keyAuthToken = 'auth_token';
  static const String _keyHasPassword = 'has_password';
  static const String _keyIsLoggedIn = 'is_logged_in';
  static const String _keyInitialEmail = 'initial_mail';
  static const String _keyHasOnboarded = 'has_onboarded';
  static const String _keyHasCompletedProfile = 'has_completed_profile';
  static const String _keyTokenExpiry = 'token_expiry';

  String? _fcmToken;
  static const String _keyFcmToken = 'fcm_token';
  static const String _keyEmail = 'email';
  String? _email;

  static const String _keyOnboardingPopupSeen = 'onboarding_popup_seen';
  bool? _hasSeenOnboardingPopup;

  bool get hasSeenOnboardingPopup => _hasSeenOnboardingPopup ?? false;

  // ============================================================================
  // GETTERS & SETTERS
  // ============================================================================

  Map<String, dynamic>? get usersData => _usersData;
  set usersData(Map<String, dynamic>? value) {
    _usersData = value;
    _saveToPrefs(_keyUserData, value != null ? jsonEncode(value) : null);
  }

  // FCM Token getter/setter
  String? get fcmToken => _fcmToken;
  set fcmToken(String? value) {
    _fcmToken = value;
    _saveToPrefs(_keyFcmToken, value);
    print('💾 FCM token saved to session: ${value?.substring(0, 20)}...');
  }

  String? get email => _email;
  set email(String? value) {
    _email = value;
    _saveToPrefs(_keyEmail, value);
    print('email saved to session...');
  }

  // Add this to your initialize() method in SessionManager (add after loading other data)
  // In your existing initialize() method, add this line after loading other preferences:

  String? get authToken => _authToken;
  set authToken(String? value) {
    _authToken = value;
    _saveToPrefs(_keyAuthToken, value);

    // Set token expiry (e.g., 24 hours from now)
    if (value != null) {
      tokenExpiry = DateTime.now().add(Duration(hours: 24));
    } else {
      tokenExpiry = null;
    }
  }

  bool get initialMail => _initialMail ?? false;
  set initialMail(bool value) {
    _initialMail = value;
    _saveBoolToPrefs(_keyInitialEmail, value);
  }

  bool get isLoggedIn => _isLoggedIn ?? false;
  set isLoggedIn(bool value) {
    _isLoggedIn = value;
    _saveBoolToPrefs(_keyIsLoggedIn, value);
  }

  bool get hasOnboarded => _hasOnboarded ?? false;
  set hasOnboarded(bool value) {
    _hasOnboarded = value;
    _saveBoolToPrefs(_keyHasOnboarded, value);
  }

  bool get hasCompletedProfile => _hasCompletedProfile ?? false;
  set hasCompletedProfile(bool value) {
    _hasCompletedProfile = value;
    _saveBoolToPrefs(_keyHasCompletedProfile, value);
  }

  bool get hasEmailVerified => _hasEmailVerified ?? false;
  set hasEmailVerified(bool value) {
    _hasEmailVerified = value;
    _saveBoolToPrefs(_keyHasEmailVerified, value);
  }

  bool get hasPassword => _hasPassword ?? false;
  set hasPassword(bool value) {
    _hasPassword = value;
    _saveBoolToPrefs(_keyHasPassword, value);
  }

  DateTime? get tokenExpiry => _tokenExpiry;
  set tokenExpiry(DateTime? value) {
    _tokenExpiry = value;
    _saveToPrefs(_keyTokenExpiry, value?.toIso8601String());
  }

  // ============================================================================
  // AUTHENTICATION STATUS CHECKS
  // ============================================================================

  /// Check if user has a valid (non-expired) token
  bool get hasValidToken {
    if (authToken == null || authToken!.isEmpty) {
      return false;
    }

    if (tokenExpiry == null) {
      return true; // No expiry set, assume valid
    }

    return DateTime.now().isBefore(tokenExpiry!);
  }

  /// Check if user is fully authenticated (logged in with valid token)
  bool get isAuthenticated {
    return isLoggedIn && hasValidToken;
  }

  /// Determine the initial route based on authentication state
  /// Updated to follow new flow: onboarding → home (regardless of auth)
  String getInitialRoute() {
    print('🔍 Determining initial route:');
    print('   Has onboarded: $hasOnboarded');
    print('   Is logged in: $isLoggedIn');
    print('   Has valid token: $hasValidToken');
    print('   Token expiry: $tokenExpiry');

    if (!hasOnboarded) {
      print('   → Routing to onboarding');
      return Routes.welcomePage;
    }

    // Always route to home after onboarding, regardless of auth status
    print('   → Routing to home');
    return Routes.home;
  }

  // ============================================================================
  // SESSION MANAGEMENT
  // ============================================================================

  /// Initialize session from stored data
  Future<void> initialize() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Load user data
      final userDataString = prefs.getString(_keyUserData);
      if (userDataString != null) {
        _usersData = jsonDecode(userDataString);
      }

      // Load auth token
      _authToken = prefs.getString(_keyAuthToken);

      // Load boolean flags
      _isLoggedIn = prefs.getBool(_keyIsLoggedIn) ?? false;
      _hasOnboarded = prefs.getBool(_keyHasOnboarded) ?? false;
      _hasCompletedProfile = prefs.getBool(_keyHasCompletedProfile) ?? false;
      _hasEmailVerified = prefs.getBool(_keyHasEmailVerified) ?? false;
      _hasPassword = prefs.getBool(_keyHasPassword) ?? false;
      _initialMail = prefs.getBool(_keyInitialEmail) ?? false;

      // Load strings
      _email = prefs.getString(_keyEmail);
      _fcmToken = prefs.getString(_keyFcmToken);

      // Load token expiry
      final expiryString = prefs.getString(_keyTokenExpiry);
      if (expiryString != null) {
        _tokenExpiry = DateTime.parse(expiryString);
      }

      _hasSeenOnboardingPopup = prefs.getBool(_keyOnboardingPopupSeen) ?? false;

      print('📱 Session initialized:');
      print('   User data: ${_usersData != null ? 'Loaded' : 'None'}');
      print('   Auth token: ${_authToken != null ? 'Present' : 'None'}');
      print('   Is logged in: $_isLoggedIn');
      print('   Has onboarded: $_hasOnboarded');
      print('   Has completed profile: $_hasCompletedProfile');
      print('   Has email verified: $_hasEmailVerified');
      print('   Has password: $_hasPassword');
      print('   Token expiry: $_tokenExpiry');
      print('   Email: $_email');
      print('   FCM token loaded: ${_fcmToken != null ? 'Present' : 'None'}');
    } catch (e) {
      print('❌ Error initializing session: $e');
    }
  }

  Future<bool> shouldShowOnboardingPopup() async {
    final prefs = await SharedPreferences.getInstance();
    _hasSeenOnboardingPopup = prefs.getBool(_keyOnboardingPopupSeen) ?? false;
    return !_hasSeenOnboardingPopup!;
  }

  Future<void> markOnboardingPopupSeen() async {
    _hasSeenOnboardingPopup = true;
    await _saveBoolToPrefs(_keyOnboardingPopupSeen, true);
    print('✅ Onboarding popup marked as seen');
  }

  Future<void> setAuthToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    // Store token in your preferred storage (SharedPreferences, etc.)
    await prefs.setString('auth_token', token);
  }

  /// Complete onboarding process
  Future<void> completeOnboarding() async {
    hasOnboarded = true;
    print('✅ Onboarding completed');
  }

  Future<void> completeProfile() async {
    hasCompletedProfile = true;
    print('✅ profile completed');
  }

  Future<void> verifyEmail() async {
    hasEmailVerified = true;
    print('✅ email verified');
  }

  Future<void> setPassword() async {
    hasPassword = true;
    print("password verified");
  }

  Future<String?> getFcmTokenWithFallback() async {
    // First check if we have a stored token
    if (_fcmToken != null && _fcmToken!.isNotEmpty) {
      print('✅ Using cached FCM token: ${_fcmToken!.substring(0, 20)}...');
      return _fcmToken;
    }

    // Try to get from NotificationService
    //final notificationService = NotificationService();
    //String? token = notificationService.fcmToken;

    // If still null, try to get it fresh
    // if (token == null) {
    //   print('🔄 Getting fresh FCM token...');
    //   try {
    //     await notificationService.initialize();
    //     token = notificationService.fcmToken;
    //   } catch (e) {
    //     print('❌ Failed to get fresh FCM token: $e');
    //   }
    // }

    // Store the token for future use
    // if (token != null) {
    //   fcmToken = token;
    // }

    // return token;
  }

  /// Set authentication data after successful login/signup
  Future<void> setAuthenticationData({
    required String token,
    required Map<String, dynamic> userData,
    Duration? tokenDuration,
  }) async {
    authToken = token;
    usersData = userData;
    isLoggedIn = true;

    // Set custom token expiry if provided
    if (tokenDuration != null) {
      tokenExpiry = DateTime.now().add(tokenDuration);
    }

    print('✅ Authentication data set');
    print('   User: ${userData['email'] ?? userData['username']}');
    print('   Token expiry: $tokenExpiry');
  }

  /// Clear authentication data (logout but keep onboarding status)
  Future<void> logout() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Clear runtime state
      _usersData = null;
      _authToken = null;
      _isLoggedIn = false;
      _tokenExpiry = null;
      // Note: Keep hasOnboarded = true, user shouldn't see onboarding again

      _fcmToken = null;
      await prefs.remove(_keyFcmToken);

      // Clear persistent storage (except onboarding status)
      await prefs.remove(_keyUserData);
      await prefs.remove(_keyAuthToken);
      await prefs.remove(_keyIsLoggedIn);
      await prefs.remove(_keyTokenExpiry);

      print('🚪 User logged out');
    } catch (e) {
      print('❌ Error during logout: $e');
    }
  }

  /// Clear all session data (complete reset - for testing/troubleshooting)
  Future<void> clearSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Clear runtime state
      _usersData = null;
      _authToken = null;
      _isLoggedIn = false;
      _tokenExpiry = null;
      // _hasOnboarded = false; // Reset onboarding too

      // Clear persistent storage
      await prefs.remove(_keyUserData);
      await prefs.remove(_keyAuthToken);
      await prefs.remove(_keyIsLoggedIn);
      await prefs.remove(_keyTokenExpiry);
      //await prefs.remove(_keyHasOnboarded);

      print('🗑️ Complete session cleared');
    } catch (e) {
      print('❌ Error clearing session: $e');
    }
  }

  /// Refresh token expiry (call when token is refreshed)
  void refreshTokenExpiry({Duration? duration}) {
    if (authToken != null) {
      tokenExpiry = DateTime.now().add(duration ?? Duration(hours: 24));
      print('🔄 Token expiry refreshed: $tokenExpiry');
    }
  }

  /// Check if token will expire soon (within next hour)
  bool get tokenExpiringSoon {
    if (tokenExpiry == null) return false;
    return DateTime.now().add(Duration(hours: 1)).isAfter(tokenExpiry!);
  }

  // ============================================================================
  // PRIVATE HELPER METHODS
  // ============================================================================

  Future<void> _saveToPrefs(String key, String? value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (value != null) {
        await prefs.setString(key, value);
      } else {
        await prefs.remove(key);
      }
    } catch (e) {
      print('❌ Error saving to prefs ($key): $e');
    }
  }

  static const String _keySpaceId = 'space_id';

  // Synchronous getter for cached value (nullable)
  String? get spaceId => _cachedSpaceId;
  String? _cachedSpaceId;

  // Async method to load from storage
  Future<String?> getSpaceId() async {
    _cachedSpaceId = await _getFromPrefs(_keySpaceId);
    return _cachedSpaceId;
  }

  // Setter updates both cache and storage
  set spaceId(String? value) {
    _cachedSpaceId = value;
    _saveToPrefs(_keySpaceId, value);
  }

  Future<String?> _getFromPrefs(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(key);
    } catch (e) {
      print('❌ Error getting from prefs ($key): $e');
      return null;
    }
  }

  Future<void> _saveBoolToPrefs(String key, bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(key, value);
    } catch (e) {
      print('❌ Error saving bool to prefs ($key): $e');
    }
  }

  // ============================================================================
  // UTILITY METHODS
  // ============================================================================

  /// Get user ID from stored user data
  String? get userId {
    return _usersData?['_id'] ?? _usersData?['id'];
  }

  /// Get user email from stored user data
  String? get userEmail {
    return _usersData?['email'];
  }

  /// Get user name from stored user data
  String? get userName {
    return _usersData?['name'] ?? _usersData?['username'];
  }

  /// Get user profile picture URL
  String? get userProfilePicture {
    return _usersData?['profilePicture'] ?? _usersData?['avatar'];
  }

  /// Check if user has specific role
  bool hasRole(String role) {
    final roles = _usersData?['roles'] as List<dynamic>?;
    return roles?.any((r) => r['role']?.contains(role) == true) ?? false;
  }

  /// Check if user needs to verify email
  bool get needsEmailVerification {
    if (!isAuthenticated) return false;
    return !(_usersData?['isEmailVerified'] ?? true);
  }

  /// Debug method to print current session state
  void debugPrintState() {
    print('🔍 Current Session State:');
    print('   Authenticated: $isAuthenticated');
    print('   Logged in: $isLoggedIn');
    print('   Has valid token: $hasValidToken');
    print('   Has onboarded: $hasOnboarded');
    print('   Needs email verification: $needsEmailVerification');
    print('   Token expiry: $tokenExpiry');
    print('   Token expiring soon: $tokenExpiringSoon');
    print('   User ID: $userId');
    print('   User email: $userEmail');
    print('   User name: $userName');
  }
}
