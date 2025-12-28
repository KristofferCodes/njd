// lib/navigation/navigation_helper.dart

import 'package:flutter/material.dart';

import '../utils/color.dart';

extension NavigationExtension on BuildContext {
  //   Future<T?> navigateTo<T extends Object?>(String routeName, {Object? arguments}) {
  //   return Navigator.of(this).pushNamed<T>(routeName, arguments: arguments);
  // }

  /// Navigate to a route and clear all previous routes
  Future<T?> navigateToAndClearAll<T extends Object?>(
    String routeName, {
    Object? arguments,
  }) {
    return Navigator.of(this).pushNamedAndRemoveUntil<T>(
      routeName,
      (Route<dynamic> route) => false,
      arguments: arguments,
    );
  }

  /// Replace current route with new route
  Future<T?> navigateAndReplace<T extends Object?, TO extends Object?>(
    String routeName, {
    Object? arguments,
    TO? result,
  }) {
    return Navigator.of(this).pushReplacementNamed<T, TO>(
      routeName,
      arguments: arguments,
      result: result,
    );
  }

  /// Pop the current route
  void pop<T extends Object?>([T? result]) {
    Navigator.of(this).pop<T>(result);
  }

  /// Pop until a specific route
  void popUntil(String routeName) {
    Navigator.of(this).popUntil(ModalRoute.withName(routeName));
  }

  /// Check if can pop
  bool canPop() {
    return Navigator.of(this).canPop();
  }

  /// Navigate with custom route
  Future<T?> navigateWithRoute<T extends Object?>(Route<T> route) {
    return Navigator.of(this).push<T>(route);
  }

  /// Navigate to route and remove until predicate
  Future<T?> navigateAndRemoveUntil<T extends Object?>(
    String routeName,
    RoutePredicate predicate, {
    Object? arguments,
  }) {
    return Navigator.of(
      this,
    ).pushNamedAndRemoveUntil<T>(routeName, predicate, arguments: arguments);
  }

  // Navigate to a route
  Future<T?> navigateTo<T>(String routeName, {Object? arguments}) {
    return Navigator.pushNamed<T>(this, routeName, arguments: arguments);
  }

  // Replace current route
  Future<T?> navigateReplacementTo<T, TO>(
    String routeName, {
    Object? arguments,
  }) {
    return Navigator.pushReplacementNamed<T, TO>(
      this,
      routeName,
      arguments: arguments,
    );
  }

  // Clear stack and navigate
  Future<T?> navigateAndClearStack<T>(String routeName, {Object? arguments}) {
    return Navigator.pushNamedAndRemoveUntil<T>(
      this,
      routeName,
      (route) => false,
      arguments: arguments,
    );
  }

  // Pop
  void goBack<T>([T? result]) {
    Navigator.pop(this, result);
  }

  // Pop to specific route
  void popToRoute(String routeName) {
    Navigator.popUntil(this, ModalRoute.withName(routeName));
  }

  Future<T?> pushWidget<T>(Widget page) {
    return Navigator.push<T>(
      this,
      MaterialPageRoute(builder: (context) => page),
    );
  }

  // Push widget with custom transition
  Future<T?> pushWithTransition<T>(
    Widget page, {
    Duration duration = const Duration(milliseconds: 300),
    Curve curve = Curves.easeInOut,
  }) {
    return Navigator.push<T>(
      this,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => page,
        transitionDuration: duration,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: animation.drive(
              Tween(
                begin: const Offset(1.0, 0.0),
                end: Offset.zero,
              ).chain(CurveTween(curve: curve)),
            ),
            child: child,
          );
        },
      ),
    );
  }

  // Show snackbar with context
  void showSnackBar(
    String message, {
    Color? backgroundColor,
    Duration duration = const Duration(seconds: 3),
    SnackBarAction? action,
  }) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
        duration: duration,
        action: action,
      ),
    );
  }

  // Show error snackbar
  void showErrorSnackBar(String message) {
    showSnackBar(message, backgroundColor: kSecondaryColor);
  }

  // Show success snackbar
  void showSuccessSnackBar(String message) {
    showSnackBar(message, backgroundColor: Colors.green);
  }

  // Check if route exists in navigation stack
  bool hasRoute(String routeName) {
    bool found = false;
    Navigator.popUntil(this, (route) {
      if (route.settings.name == routeName) {
        found = true;
      }
      return true;
    });
    return found;
  }

  // Get screen size helpers
  Size get screenSize => MediaQuery.of(this).size;
  double get screenWidth => MediaQuery.of(this).size.width;
  double get screenHeight => MediaQuery.of(this).size.height;

  // Theme helpers
  ThemeData get theme => Theme.of(this);
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;
}
