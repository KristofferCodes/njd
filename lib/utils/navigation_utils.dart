import 'package:flutter/material.dart';

class NavigationUtils {
  static Route<T> fadeRoute<T>(Widget page) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
    );
  }

  static Route<T> slideRoute<T>(Widget page, {bool fromBottom = false}) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final begin = fromBottom
            ? const Offset(0.0, 1.0)
            : const Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOut;

        var tween = Tween(
          begin: begin,
          end: end,
        ).chain(CurveTween(curve: curve));

        return SlideTransition(position: animation.drive(tween), child: child);
      },
    );
  }

  static Route<T> scaleRoute<T>(Widget page) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => page,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return ScaleTransition(
          scale: Tween<double>(begin: 0.0, end: 1.0).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeInOut),
          ),
          child: child,
        );
      },
    );
  }

  static void navigateWithFade(BuildContext context, Widget page) {
    Navigator.of(context).push(fadeRoute(page));
  }

  static void navigateWithSlide(
    BuildContext context,
    Widget page, {
    bool fromBottom = false,
  }) {
    Navigator.of(context).push(slideRoute(page, fromBottom: fromBottom));
  }

  static void navigateWithScale(BuildContext context, Widget page) {
    Navigator.of(context).push(scaleRoute(page));
  }

  static void replaceWithFade(BuildContext context, Widget page) {
    Navigator.of(context).pushReplacement(fadeRoute(page));
  }

  static void replaceWithSlide(
    BuildContext context,
    Widget page, {
    bool fromBottom = false,
  }) {
    Navigator.of(
      context,
    ).pushReplacement(slideRoute(page, fromBottom: fromBottom));
  }

  static void replaceAll(BuildContext context, Widget page) {
    Navigator.of(context).pushAndRemoveUntil(fadeRoute(page), (route) => false);
  }
}
