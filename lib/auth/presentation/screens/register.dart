import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:notjustdating/navigator/navigator_helper.dart';
import 'package:notjustdating/navigator/routes_arguments.dart';
import 'package:notjustdating/utils/theme.dart';

import '../../../navigator/routes.dart';
import '../../../services/network_service.dart';
import '../../data/repository/repo_impl.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/app_appbar.dart';
import '../widgets/custom_btn.dart';
import '../widgets/custom_text_field.dart';

class RegisterScreen extends HookWidget {
  const RegisterScreen({super.key, required this.userType});
  final String userType;

  @override
  Widget build(BuildContext context) {
    // Initialize BLoC using useMemoized
    final authBloc = useMemoized(
      () => AuthBloc(AuthRepositoryImpl(NetworkService())),
    );

    // Handle BLoC disposal
    useEffect(() {
      return () => authBloc.close();
    }, []);

    final formKey = useMemoized(() => GlobalKey<FormState>());
    final emailController = useTextEditingController();
    final isButtonActive = useState(false);

    // Listen to BLoC state changes for navigation and error handling
    useEffect(() {
      final subscription = authBloc.stream.listen((state) {
        if (state is RegisterSuccessState) {
          context.navigateTo(
            Routes.confirmEmail,
            arguments: EmailConfirmArgs(
              userType: userType,
              email: emailController.text.trim(),
            ),
          );
        } else if (state is RegisterFailureState) {
          if (state.error == 'Invalid Request') {
            context.navigateTo(
              Routes.confirmEmail,
              arguments: EmailConfirmArgs(
                userType: userType,
                email: emailController.text.trim(),
              ),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.error), backgroundColor: Colors.red),
            );
          }
        }
      });

      return () => subscription.cancel();
    }, []);

    void onFormChanged() {
      final valid = formKey.currentState?.validate() ?? false;
      isButtonActive.value = valid;
    }

    return Scaffold(
      appBar: const OfWhichAppBar(
        backgroundColor: Colors.white,
        titleText: "Register",
      ),
      body: SingleChildScrollView(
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
                  "Welcome here",
                  style: TextStyle(
                    fontSize: 24.sp,
                    fontFamily: 'Inter',
                    color: Colors.black,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  "Sign up with one of the following.",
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

                /// Continue button with StreamBuilder
                StreamBuilder<AuthState>(
                  stream: authBloc.stream,
                  initialData: authBloc.state,
                  builder: (context, snapshot) {
                    final state = snapshot.data!;
                    final isLoading = state is RegisteringState;

                    return CustomButton(
                      bgColor: AppTheme.primaryColor,
                      height: 59.h,
                      borderRadius: BorderRadius.circular(15.r),
                      width: MediaQuery.of(context).size.width,
                      onPressed: isButtonActive.value && !isLoading
                          ? () {
                              authBloc.add(
                                RegisterUserEvent(
                                  email: emailController.text.trim(),
                                  userType: userType,
                                ),
                              );
                            }
                          : null,
                      child: isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              "Continue",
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

                /// Google Button
                CustomButton(
                  onPressed: () {
                    debugPrint("Google sign in tapped");
                  },
                  height: 60.h,
                  bgColor: Colors.white,
                  borderColor: Color(0xffcacaca),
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
                        SizedBox(width: 10),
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

                /// Apple Button
                CustomButton(
                  onPressed: () {
                    debugPrint("Apple sign in tapped");
                  },
                  height: 60.h,
                  borderRadius: BorderRadius.circular(15.r),
                  bgColor: Colors.white,
                  borderColor: Color(0xffcacaca),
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
                        SizedBox(width: 10),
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

                /// Already have account
                Align(
                  alignment: Alignment.bottomCenter,
                  child: GestureDetector(
                    onTap: () {
                      context.navigateTo(Routes.login);
                    },
                    child: Text.rich(
                      TextSpan(
                        text: "Already have an account? ",
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 16.sp,
                          color: Colors.black,
                          fontWeight: FontWeight.w400,
                        ),
                        children: [
                          TextSpan(
                            text: "Sign In",
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 16.sp,
                              color: Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
