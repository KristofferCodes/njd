import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:notjustdating/navigator/navigator_helper.dart';
import '../../../navigator/routes.dart';
import '../../../navigator/routes_arguments.dart';
import '../../../utils/theme.dart';

class GetStartedScreen extends HookWidget {
  const GetStartedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isChecked = useState(false);
    final isDarkMode = useState(false); // Toggle this for dark mode

    return Scaffold(
      body: SafeArea(
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage('assets/png/get_started.png'),
              fit: BoxFit.cover,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.6), // dark shadow
                blurRadius: 12, // softness
                spreadRadius: -2, // tighten shadow
                offset: const Offset(
                  0,
                  8,
                ), // pushes it downward (like your gradient bottom fade)
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Back button and title
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Align(
                  alignment: Alignment.topRight,
                  child: Image.asset('assets/png/logo.png', scale: 5),
                ),
              ),

              // Main content
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent, // top is invisible
                        Colors.black.withOpacity(1), // bottom fade to black
                      ],
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 15),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // Title text
                        Text(
                          'Meet genuine singles and develop your relationship with our amazing resources and chat groups',
                          textAlign: TextAlign.left,
                          style: TextStyle(
                            fontSize: 26.sp,
                            fontWeight: FontWeight.w700,
                            color: isDarkMode.value
                                ? Colors.white
                                : Colors.white,
                            height: 1.3,
                            letterSpacing: -0.1,
                          ),
                        ),
                        SizedBox(height: 12),

                        // Get Started button
                        SizedBox(
                          width: double.infinity,
                          height: 56.h,
                          child: ElevatedButton(
                            onPressed: isChecked.value
                                ? () {
                                    context.navigateTo(
                                      Routes.register,
                                      arguments: RegisterArgs(userType: 'user'),
                                    );
                                  }
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryColor,
                              disabledBackgroundColor: isDarkMode.value
                                  ? AppTheme.primaryColor.withOpacity(0.3)
                                  : AppTheme.primaryColor.withOpacity(0.3),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10.r),
                              ),
                              elevation: 0,
                            ),
                            child: Text(
                              'Get Started',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withOpacity(
                                  isChecked.value ? 1.0 : 0.6,
                                ),
                              ),
                            ),
                          ),
                        ),

                        SizedBox(height: 20.h),

                        // Terms checkbox
                        Row(
                          children: [
                            SizedBox(
                              width: 20.w,
                              height: 20.h,
                              child: Checkbox(
                                value: isChecked.value,
                                onChanged: (value) =>
                                    isChecked.value = value ?? false,
                                activeColor: AppTheme.primaryColor,
                                checkColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4.r),
                                ),
                                side: BorderSide(
                                  color: isDarkMode.value
                                      ? Colors.white.withOpacity(0.5)
                                      : AppTheme.textGrey,
                                  width: 1.5,
                                ),
                              ),
                            ),
                            SizedBox(width: 12.w),
                            Expanded(
                              child: RichText(
                                textAlign: TextAlign.left,
                                text: TextSpan(
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    fontWeight: FontWeight.w400,
                                    color: isDarkMode.value
                                        ? Colors.white70
                                        : AppTheme.textGrey,
                                    height: 1.4,
                                    fontFamily: 'Inter',
                                  ),
                                  children: [
                                    const TextSpan(
                                      text:
                                          'By Signing up for not just dating, you agree to our ',
                                    ),
                                    TextSpan(
                                      text: 'Terms of services.',
                                      style: TextStyle(
                                        color: isDarkMode.value
                                            ? Colors.white
                                            : Colors.white,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      recognizer: TapGestureRecognizer()
                                        ..onTap = () {
                                          // Navigate to Terms of Service
                                        },
                                    ),
                                    const TextSpan(
                                      text:
                                          ' Learn how we use your data in our ',
                                    ),
                                    TextSpan(
                                      text: 'Privacy Policy.',
                                      style: TextStyle(
                                        color: isDarkMode.value
                                            ? Colors.white
                                            : Colors.white,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      recognizer: TapGestureRecognizer()
                                        ..onTap = () {
                                          // Navigate to Privacy Policy
                                        },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 30.h),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
