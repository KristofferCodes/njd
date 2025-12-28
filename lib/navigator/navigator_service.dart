// lib/core/navigation/navigation_service.dart

import 'package:flutter/material.dart';

import '../utils/color.dart';
import 'routes.dart';

class NavigationService {
  static final NavigationService _instance = NavigationService._internal();

  factory NavigationService() {
    return _instance;
  }

  NavigationService._internal();

  // 🔑 Global Navigator Key
  static GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  // Get the current context
  static BuildContext? get currentContext => navigatorKey.currentContext;

  // Get the navigator state
  static NavigatorState? get _navigator => navigatorKey.currentState;

  // ============================================================================
  // NAVIGATION METHODS (Using your existing RouteGenerator)
  // ============================================================================

  // Navigate to a route using your RouteGenerator
  static Future<T?> navigateTo<T extends Object?>(
    String routeName, {
    Object? arguments,
  }) {
    return _navigator!.pushNamed<T>(routeName, arguments: arguments);
  }

  static Future<T?> navigateToHomeTab<T extends Object?>([int tabIndex = 0]) {
    return navigateAndClearAll<T>(
      Routes.home,
      arguments: {'initialIndex': tabIndex},
    );
  }

  // Navigate and replace current route
  static Future<T?> navigateAndReplace<T extends Object?, TO extends Object?>(
    String routeName, {
    Object? arguments,
  }) {
    return _navigator!.pushReplacementNamed<T, TO>(
      routeName,
      arguments: arguments,
    );
  }

  // Navigate and clear all previous routes
  static Future<T?> navigateAndClearAll<T extends Object?>(
    String routeName, {
    Object? arguments,
  }) {
    return _navigator!.pushNamedAndRemoveUntil<T>(
      routeName,
      (route) => false,
      arguments: arguments,
    );
  }

  // Navigate back
  static void goBack<T extends Object?>([T? result]) {
    if (_navigator!.canPop()) {
      _navigator!.pop<T>(result);
    }
  }

  // Pop to specific route (using your existing logic)
  static void popToRoute(String routeName) {
    _navigator!.popUntil(ModalRoute.withName(routeName));
  }

  // Check if can go back
  static bool canGoBack() {
    return _navigator?.canPop() ?? false;
  }

  // ============================================================================
  // DIRECT WIDGET NAVIGATION (Bypass RouteGenerator)
  // ============================================================================

  // Push a widget directly (useful for dynamic pages)
  static Future<T?> push<T extends Object?>(Widget page) {
    return _navigator!.push<T>(MaterialPageRoute(builder: (context) => page));
  }

  // Push and replace with widget
  static Future<T?> pushReplacement<T extends Object?, TO extends Object?>(
    Widget page,
  ) {
    return _navigator!.pushReplacement<T, TO>(
      MaterialPageRoute(builder: (context) => page),
    );
  }

  static Future<T?> navigateToHomeTabHome<T extends Object?>() {
    return navigateToHomeTab<T>(0);
  }

  static Future<T?> navigateToHomeTabSpace<T extends Object?>() {
    return navigateToHomeTab<T>(1);
  }

  static Future<T?> navigateToHomeTabCreate<T extends Object?>() {
    return navigateToHomeTab<T>(2);
  }

  static Future<T?> navigateToHomeTabMessage<T extends Object?>() {
    return navigateToHomeTab<T>(3);
  }

  static Future<T?> navigateToHomeTabNotifications<T extends Object?>() {
    return navigateToHomeTab<T>(4);
  }

  // ============================================================================
  // DIALOG & BOTTOM SHEET METHODS
  // ============================================================================

  // Show dialog from anywhere
  static Future<T?> showCustomDialog<T>({
    required Widget dialog,
    bool barrierDismissible = true,
    Color? barrierColor,
  }) {
    final context = currentContext;
    if (context == null) {
      print('⚠️ Cannot show dialog: No valid context available');
      return Future.value(null);
    }

    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      barrierColor: barrierColor,
      builder: (context) => dialog,
    );
  }

  // Show bottom sheet from anywhere
  static Future<T?> showCustomBottomSheet<T>({
    required Widget content,
    bool isScrollControlled = false,
    bool isDismissible = true,
  }) {
    final context = currentContext;
    if (context == null) {
      print('⚠️ Cannot show bottom sheet: No valid context available');
      return Future.value(null);
    }

    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: isScrollControlled,
      isDismissible: isDismissible,
      builder: (context) => content,
    );
  }

  // ============================================================================
  // SNACKBAR METHODS
  // ============================================================================

  // Show snackbar from anywhere
  static void showSnackBar({
    required String message,
    Color? backgroundColor,
    Duration duration = const Duration(seconds: 3),
    SnackBarAction? action,
  }) {
    final context = currentContext;
    if (context != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: backgroundColor,
          duration: duration,
          action: action,
        ),
      );
    } else {
      print('⚠️ Cannot show snackbar: No valid context available');
    }
  }

  // Show error snackbar
  static void showErrorSnackBar(String message) {
    showSnackBar(
      message: message,
      backgroundColor: kSecondaryColor,
      duration: Duration(seconds: 4),
    );
  }

  // Show success snackbar
  static void showSuccessSnackBar(String message) {
    showSnackBar(
      message: message,
      backgroundColor: Colors.green,
      duration: Duration(seconds: 3),
    );
  }

  // ============================================================================
  // UTILITY METHODS
  // ============================================================================

  // Check if a specific route exists in the stack
  static bool hasRoute(String routeName) {
    bool found = false;
    _navigator?.popUntil((route) {
      if (route.settings.name == routeName) {
        found = true;
      }
      return true;
    });
    return found;
  }

  // Get current route name
  static String? getCurrentRouteName() {
    String? currentRouteName;
    _navigator?.popUntil((route) {
      currentRouteName = route.settings.name;
      return true;
    });
    return currentRouteName;
  }
}

// onTap: () {
//   NavigationService.navigateToHomeTabHome();
// },

// // Or navigate to specific tabs
// NavigationService.navigateToHomeTabCreate(); // Go to Create tab
// NavigationService.navigateToHomeTabSpace();
