// lib/features/auth/presentation/screens/login_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:notjustdating/navigator/navigator_helper.dart';
import 'package:notjustdating/navigator/routes_arguments.dart';
import 'package:notjustdating/utils/theme.dart';

import '../../../navigator/routes.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/app_appbar.dart';
import '../widgets/custom_btn.dart';
import '../widgets/custom_text_field.dart';

class LoginScreen extends HookWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final formKey = useMemoized(() => GlobalKey<FormState>());
    final emailController = useTextEditingController();
    final passwordController = useTextEditingController();
    final isButtonActive = useState(false);
    final obscurePassword = useState(true);

    void onFormChanged() {
      final valid = formKey.currentState?.validate() ?? false;
      isButtonActive.value =
          valid &&
          emailController.text.isNotEmpty &&
          passwordController.text.isNotEmpty;
    }

    // Listen to text changes
    useEffect(() {
      void listener() => onFormChanged();
      emailController.addListener(listener);
      passwordController.addListener(listener);
      return () {
        emailController.removeListener(listener);
        passwordController.removeListener(listener);
      };
    }, [emailController, passwordController]);

    return Scaffold(
      appBar: const OfWhichAppBar(
        backgroundColor: Colors.white,
        titleText: "Log in",
      ),
      backgroundColor: Colors.white,
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is LoginSuccessState) {
            // Navigate to success page or main app
            context.navigateTo(
              Routes.successPage,
              arguments: SuccessPageArgs(
                title: 'Welcome Back!',
                description:
                    'You have successfully logged into your Not Just Dating account',
                onPressed: () {
                  // Navigate to feed or main app
                  context.navigateTo(
                    Routes.server,
                    arguments: ServerArgs(
                      initialIndex: 0, // Start at Feed tab
                      checkForDrafts: state.shouldCheckDrafts, // Pass the flag
                    ),
                  );
                },
              ),
            );
          } else if (state is VerifyEmailState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.reason),
                backgroundColor: Colors.red,
                duration: const Duration(seconds: 5),
              ),
            );
            context.navigateTo(
              Routes.confirmEmail,
              arguments: EmailConfirmArgs(
                userType: 'user',
                email: emailController.text.trim(),
                action: "noProfile",
              ),
            );
          } else if (state is LoginFailureState) {
            // Show error message
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.error),
                backgroundColor: Colors.red,
                duration: const Duration(seconds: 5),
              ),
            );
          }
        },
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.0.w),
            child: Form(
              key: formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              onChanged: onFormChanged,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 16.h),
                  Text(
                    "Welcome back",
                    style: TextStyle(
                      fontSize: 24.sp,
                      fontFamily: 'Inter',
                      color: Colors.black,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    "Sign in your existing Not just dating account",
                    style: TextStyle(
                      fontSize: 14.sp,
                      color: const Color(0xFF646464),
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  SizedBox(height: 40.h),

                  /// Email field
                  CustomTextFieldWidget(
                    controller: emailController,
                    filled: true,
                    label: "Email Address",
                    hintText: "Enter Email",
                    inputType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Email is required";
                      }
                      final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
                      if (!emailRegex.hasMatch(value)) {
                        return "Enter a valid email";
                      }
                      return null;
                    },
                    labelTextStyle: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14.sp,
                      color: Colors.black,
                      fontWeight: FontWeight.w400,
                    ),
                  ),

                  SizedBox(height: 20.h),

                  /// Password field
                  CustomTextFieldWidget(
                    controller: passwordController,
                    filled: true,
                    label: "Password",
                    hintText: "Enter your password",
                    obscureText: obscurePassword.value,
                    // suffixIcon: IconButton(
                    //   icon: Icon(
                    //     obscurePassword.value
                    //         ? Icons.visibility_off
                    //         : Icons.visibility,
                    //     color: Colors.grey,
                    //   ),
                    //   onPressed: () {
                    //     obscurePassword.value = !obscurePassword.value;
                    //   },
                    // ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Password is required";
                      }
                      if (value.length < 6) {
                        return "Password must be at least 6 characters";
                      }
                      return null;
                    },
                    labelTextStyle: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14.sp,
                      color: Colors.black,
                      fontWeight: FontWeight.w400,
                    ),
                  ),

                  SizedBox(height: 30.h),

                  /// Login button
                  BlocBuilder<AuthBloc, AuthState>(
                    builder: (context, state) {
                      final isLoading = state is LoginState;

                      return CustomButton(
                        bgColor: isButtonActive.value && !isLoading
                            ? AppTheme.primaryColor
                            : Colors.grey,
                        height: 59.h,
                        borderRadius: BorderRadius.circular(15.r),
                        width: MediaQuery.of(context).size.width,
                        onPressed: isButtonActive.value && !isLoading
                            ? () {
                                if (formKey.currentState?.validate() ?? false) {
                                  context.read<AuthBloc>().add(
                                    LoginUserEvent(
                                      email: emailController.text.trim(),
                                      password: passwordController.text.trim(),
                                    ),
                                  );
                                }
                              }
                            : null,
                        child: isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              )
                            : Text(
                                "Log in",
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  color: Colors.white,
                                  fontFamily: 'Inter',
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                      );
                    },
                  ),
                  SizedBox(height: 20.h),

                  /// Divider with OR
                  Row(
                    children: [
                      const Expanded(
                        child: Divider(
                          color: Colors.grey,
                          thickness: 1,
                          endIndent: 10,
                        ),
                      ),
                      SizedBox(
                        width: 30,
                        child: Align(
                          child: Text(
                            "or",
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 16.sp,
                              color: Colors.black,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ),
                      const Expanded(
                        child: Divider(
                          color: Colors.grey,
                          thickness: 1,
                          indent: 10,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 20.h),

                  /// Google Button
                  CustomButton(
                    onPressed: () {
                      debugPrint("Google sign in tapped");
                      // Implement Google Sign In
                    },
                    height: 60.h,
                    bgColor: Colors.white,
                    borderColor: const Color(0xffcacaca),
                    borderRadius: BorderRadius.circular(15.r),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            "assets/png/googlr_logo.png",
                            width: 24,
                            height: 24,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            "Continue with Google",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 16.sp,
                              color: Colors.black,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 16.h),

                  /// Apple Button
                  CustomButton(
                    onPressed: () {
                      debugPrint("Apple sign in tapped");
                      // Implement Apple Sign In
                    },
                    height: 60.h,
                    borderRadius: BorderRadius.circular(15.r),
                    bgColor: Colors.white,
                    borderColor: const Color(0xffcacaca),
                    child: Container(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Image.asset(
                            "assets/png/apple_logo.png",
                            width: 24,
                            height: 24,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            "Continue with Apple",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 16.sp,
                              color: Colors.black,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 50.h),

                  /// Don't have account
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: GestureDetector(
                      onTap: () {
                        context.navigateTo(
                          Routes.register,
                          arguments: RegisterArgs(userType: 'user'),
                        );
                        // debugPrint("Navigate to Register screen");
                      },
                      child: Text.rich(
                        TextSpan(
                          text: "Don't have an account? ",
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 16.sp,
                            color: Colors.black,
                            fontWeight: FontWeight.w400,
                          ),
                          children: [
                            TextSpan(
                              text: "Sign Up",
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 16.sp,
                                color: AppTheme.primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 30.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
