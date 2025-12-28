import '../navigator/routes.dart';
import '../services/session_manager.dart';

class AppInitializer {
  static final AppInitializer _instance = AppInitializer._internal();
  static AppInitializer get instance => _instance;

  AppInitializer._internal();

  bool _isInitialized = false;

  /// Initialize the app and determine initial route
  Future<String> initialize() async {
    try {
      print('🚀 Initializing Not Just Dating app...');

      // 1. Initialize session manager (load from storage)
      await SessionManager.instance.initialize();

      // 2. Check authentication state and determine route
      final initialRoute = await _determineInitialRoute();

      _isInitialized = true;
      print('✅ App initialization complete - routing to: $initialRoute');

      return initialRoute;
    } catch (e) {
      print('❌ Error during app initialization: $e');
      _isInitialized = true;
      return Routes.selection; // Fallback to user selection
    }
  }

  /// Determine where the user should start based on their state
  Future<String> _determineInitialRoute() async {
    final sessionManager = SessionManager.instance;

    print('🔍 Determining initial route:');
    print('   Has onboarded: ${sessionManager.hasOnboarded}');
    print('   Is logged in: ${sessionManager.isLoggedIn}');
    print('   Has valid token: ${sessionManager.hasValidToken}');
    print('   Auth token present: ${sessionManager.authToken != null}');

    // 1. Check if user has completed onboarding
    if (!sessionManager.hasOnboarded) {
      print('📚 User has not completed onboarding');
      return Routes.onboarding;
    }

    // 2. Check if user is authenticated with valid token
    if (sessionManager.isAuthenticated &&
        sessionManager.authToken != null &&
        sessionManager.authToken!.isNotEmpty &&
        sessionManager.hasCompletedProfile) {
      print('🏠 User is authenticated - routing to main app');
      return Routes.server; // Your main app screen
    }

    if (sessionManager.isAuthenticated &&
        sessionManager.authToken != null &&
        sessionManager.authToken!.isNotEmpty &&
        !sessionManager.hasCompletedProfile &&
        !sessionManager.hasEmailVerified) {
      print(
        '🏠 User is authenticated - profile not complete - email not verified',
      );
      return Routes.confirmEmail; // Your main app screen
    }

    if (sessionManager.isAuthenticated &&
        sessionManager.authToken != null &&
        sessionManager.authToken!.isNotEmpty &&
        !sessionManager.hasCompletedProfile &&
        sessionManager.hasEmailVerified) {
      print('🏠 User is authenticated - routing to ot');
      return Routes.orientation; // Your main app screen
    }

    // 3. User has onboarded but is not logged in
    print('🔐 User needs to log in - routing to login');
    return Routes.login; // Account type selection screen
  }

  /// Check if app is initialized
  bool get isInitialized => _isInitialized;

  /// Handle app state changes (e.g., when app comes from background)
  Future<void> handleAppStateChange() async {
    try {
      print('🔄 Handling app state change...');

      final sessionManager = SessionManager.instance;

      // Re-check authentication status
      if (sessionManager.isAuthenticated) {
        // Check if token expired while app was in background
        if (!sessionManager.hasValidToken) {
          print('⏰ Token expired while app was in background');
          await _handleSessionExpiry();
          return;
        }

        // Check if token is expiring soon
        if (sessionManager.tokenExpiringSoon) {
          print('⚠️ Token expiring soon');
          // You could trigger a token refresh here
          await _refreshTokenIfNeeded();
        }
      }
    } catch (e) {
      print('❌ Error handling app state change: $e');
    }
  }

  /// Handle session expiry
  Future<void> _handleSessionExpiry() async {
    try {
      print('⏰ Handling session expiry...');

      // Clear authentication data but keep onboarding status
      await SessionManager.instance.logout();

      // Notify user about session expiry
      // You might want to show a dialog or navigate to login
      print('🔐 Session expired - user needs to log in again');
    } catch (e) {
      print('❌ Error handling session expiry: $e');
    }
  }

  /// Refresh token if needed
  Future<void> _refreshTokenIfNeeded() async {
    try {
      print('🔄 Attempting token refresh...');

      // Implement token refresh logic here
      // This would typically involve calling your auth API

      // For now, just extend the token expiry
      SessionManager.instance.refreshTokenExpiry();
    } catch (e) {
      print('❌ Error refreshing token: $e');
      await _handleSessionExpiry();
    }
  }

  /// Force re-initialize (useful for testing or troubleshooting)
  Future<String> reinitialize() async {
    _isInitialized = false;
    return await initialize();
  }

  /// Get current app state for debugging
  Map<String, dynamic> getAppState() {
    final sessionManager = SessionManager.instance;
    return {
      'isInitialized': _isInitialized,
      'isAuthenticated': sessionManager.isAuthenticated,
      'hasValidToken': sessionManager.hasValidToken,
      'hasOnboarded': sessionManager.hasOnboarded,
      'tokenExpiringSoon': sessionManager.tokenExpiringSoon,
      'userId': sessionManager.userId,
      'userEmail': sessionManager.userEmail,
      'authTokenPresent': sessionManager.authToken != null,
    };
  }

  /// Debug method to print app state
  void debugPrintAppState() {
    print('🔍 App State:');
    final state = getAppState();
    state.forEach((key, value) {
      print('   $key: $value');
    });
  }
}

// ============================================================================
// SPLASH SCREEN CONTROLLER (Use this in your SplashScreen)
// ============================================================================

class SplashController {
  static Future<String> handleSplashNavigation() async {
    try {
      // Show splash for minimum duration (for UX)
      final initFuture = AppInitializer.instance.initialize();
      final delayFuture = Future.delayed(
        Duration(seconds: 3),
      ); // Minimum splash time

      // Wait for both initialization and minimum delay
      final results = await Future.wait([initFuture, delayFuture]);
      final initialRoute = results[0] as String;

      print('🎯 Navigation target determined: $initialRoute');
      return initialRoute;
    } catch (e) {
      print('❌ Error in splash navigation: $e');
      // Fallback to user selection
      return Routes.selection;
    }
  }
}
