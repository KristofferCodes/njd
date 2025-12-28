import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:notjustdating/navigator/navigator_helper.dart';
import 'package:notjustdating/navigator/routes_arguments.dart';
import 'package:notjustdating/services/session_manager.dart';

import '../../../app_initialiser.dart';
import '../../../navigator/routes.dart';
import '../../../utils/theme.dart';

class SplashScreen extends HookWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final animationController = useAnimationController(
      duration: const Duration(seconds: 3),
    );

    final animation = useAnimation(
      Tween<double>(begin: 0, end: 1).animate(
        CurvedAnimation(parent: animationController, curve: Curves.easeInOut),
      ),
    );

    useEffect(() {
      // Start animation
      animationController.repeat(reverse: true);

      // Initialize app and navigate
      _initializeAndNavigate(context);

      return () {
        // Cleanup
        animationController.dispose();
      };
    }, []);

    return Scaffold(
      body: AnimatedBuilder(
        animation: animationController,
        builder: (context, child) {
          return Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.lerp(
                    AppTheme.gradientColor1,
                    AppTheme.gradientColor2,
                    animation,
                  )!,
                  Color.lerp(
                    AppTheme.gradientColor2,
                    AppTheme.gradientColor1,
                    animation,
                  )!,
                ],
              ),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // App Logo
                  Image.asset(
                    'assets/png/logo.png',
                    width: 200.w,
                    height: 200.h,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 200.w,
                        height: 200.h,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Icon(
                          Icons.favorite,
                          size: 80.sp,
                          color: Colors.white,
                        ),
                      );
                    },
                  ),

                  // SizedBox(height: 40.h),

                  // // Loading indicator
                  // SizedBox(
                  //   width: 40.w,
                  //   height: 40.h,
                  //   child: CircularProgressIndicator(
                  //     valueColor: AlwaysStoppedAnimation<Color>(
                  //       Colors.white.withOpacity(0.8),
                  //     ),
                  //     strokeWidth: 3.0,
                  //   ),
                  // ),

                  // SizedBox(height: 20.h),

                  // // Loading text
                  // Text(
                  //   'Loading...',
                  //   style: TextStyle(
                  //     color: Colors.white.withOpacity(0.9),
                  //     fontSize: 16.sp,
                  //     fontFamily: 'Inter',
                  //     fontWeight: FontWeight.w400,
                  //   ),
                  // ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Initialize app and navigate to appropriate screen
  Future<void> _initializeAndNavigate(BuildContext context) async {
    try {
      print('Starting app initialization from splash...');

      // Get the target route from initialization
      final initialRoute = await SplashController.handleSplashNavigation();

      // Debug: Print app state
      AppInitializer.instance.debugPrintAppState();

      // Navigate to determined route if widget is still mounted
      if (context.mounted) {
        print('Navigating to: $initialRoute');
        if (initialRoute == Routes.confirmEmail) {
          context.navigateTo(
            Routes.confirmEmail,
            arguments: EmailConfirmArgs(
              userType: 'user',
              email: SessionManager.instance.email ?? '',
              action: "noProfile",
            ),
          );
        } else if (initialRoute == Routes.server) {
          context.navigateTo(
            Routes.server,
            arguments: ServerArgs(
              initialIndex: 0, // Start at Feed tab
              checkForDrafts: true, // Pass the flag
            ),
          );
        } else {
          context.navigateToAndClearAll(initialRoute);
        }
      }
    } catch (e) {
      print('Error during splash initialization: $e');

      // Fallback navigation
      if (context.mounted) {
        print('Fallback navigation to user selection');
        context.navigateToAndClearAll('/selection'); // Fallback route
      }
    }
  }
}
