import 'dart:async';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:notjustdating/navigator/navigator_helper.dart';
import 'package:notjustdating/navigator/routes_arguments.dart';

import '../../../navigator/routes.dart';
import '../../../services/network_service.dart';
import '../../../services/session_manager.dart';
import '../../../utils/theme.dart';
import '../../data/repository/repo_impl.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/app_appbar.dart';
import '../widgets/custom_btn.dart';
import '../widgets/gradient.dart';

Future<void> _verifyEmail(BuildContext context) async {
  await SessionManager.instance.verifyEmail();
}

class EmailConfirmationScreen extends HookWidget {
  const EmailConfirmationScreen({
    super.key,
    this.email,
    this.userType,
    this.action,
  });

  final String? email;
  final String? userType;
  final String? action;

  @override
  Widget build(BuildContext context) {
    // Initialize BLoC
    final authBloc = useMemoized(
      () => AuthBloc(AuthRepositoryImpl(NetworkService())),
    );

    // Handle BLoC disposal
    useEffect(() {
      return () => authBloc.close();
    }, []);

    final formKey = useMemoized(() => GlobalKey<FormState>());
    final otpCountDown = useState(180);
    final showButton = useState(false);
    final isButtonActive = useState(false);
    final isResending = useState(false);

    /// OTP controllers + focus nodes (5 digits based on your screen)
    final controllers = useMemoized(
      () => List.generate(5, (_) => TextEditingController()),
    );
    final focusNodes = useMemoized(() => List.generate(5, (_) => FocusNode()));

    // Listen to BLoC state changes
    useEffect(() {
      final subscription = authBloc.stream.listen((state) {
        if (state is VerifyEmailSuccessState) {
          // Navigate to create password screen
          _verifyEmail(context);
          context.navigateTo(
            Routes.createPassword,
            arguments: CreatePasswordArgs(
              userType: userType ?? '',
              email: email ?? '',
            ),
          );
        } else if (state is VerifyEmailFailureState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.error), backgroundColor: Colors.red),
          );
        } else if (state is ResendOtpSuccessState) {
          isResending.value = false;
          otpCountDown.value = 180;
          showButton.value = false;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Verification code sent successfully'),
              backgroundColor: Colors.green,
            ),
          );
        } else if (state is ResendOtpFailureState) {
          isResending.value = false;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.error), backgroundColor: Colors.red),
          );
        }
      });

      return () => subscription.cancel();
    }, []);

    useEffect(() {
      if (action == "noProfile" && email != null && userType != null) {
        isResending.value = true;
        authBloc.add(ResendOtpEvent(email: email!, userType: userType!));
      }
      return null;
    }, []);

    useEffect(() {
      if (!showButton.value) {
        Timer? timer;
        timer = Timer.periodic(const Duration(seconds: 1), (_) {
          if (otpCountDown.value == 0) {
            showButton.value = true;
            timer?.cancel();
          } else {
            otpCountDown.value--;
          }
        });

        return () {
          timer?.cancel();
        };
      }
      return null;
    }, [showButton.value]);

    // Helper function to get OTP code - declare before use
    String getOtpCode() => controllers.map((c) => c.text).join();

    void verifyEmail() {
      final otpCode = getOtpCode();
      if (otpCode.length == 5) {
        authBloc.add(VerifyEmailEvent(verificationCode: int.parse(otpCode)));
      }
    }

    void resendOtp() {
      if (!isResending.value && email != null && userType != null) {
        isResending.value = true;
        authBloc.add(ResendOtpEvent(email: email!, userType: userType!));
      }
    }

    void onOtpChanged(String value, int index) {
      if (value.isNotEmpty && index < 4) {
        FocusScope.of(context).requestFocus(focusNodes[index + 1]);
      } else if (value.isEmpty && index > 0) {
        FocusScope.of(context).requestFocus(focusNodes[index - 1]);
      }
      // enable button when all 5 fields are filled
      isButtonActive.value = controllers.every(
        (controller) => controller.text.isNotEmpty,
      );
    }

    String getOtpCodes() => controllers.map((c) => c.text).join();

    return Scaffold(
      appBar: const OfWhichAppBar(
        titleText: "Email Confirmation",
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 17.0.w, vertical: 20.h),
          child: Form(
            key: formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Enter confirmation code",
                  style: TextStyle(
                    fontSize: 24.sp,
                    fontFamily: 'Inter',
                    color: Colors.black,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 6.h),
                Text.rich(
                  TextSpan(
                    text: "Enter the code we sent to the email address $email",
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 16.sp,
                      fontFamily: "Inter",
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
                SizedBox(height: 35.h),

                /// Custom OTP Row (5 digits)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(5, (index) {
                    return SizedBox(
                      width: 60,
                      height: 56,
                      child: TextFormField(
                        controller: controllers[index],
                        focusNode: focusNodes[index],
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        maxLength: 1,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Inter',
                        ),
                        decoration: InputDecoration(
                          counterText: '',
                          filled: true,
                          fillColor: AppTheme.primaryColor.withOpacity(.1),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey[300]!),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: Colors.grey[300]!),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: AppTheme.primaryColor,
                              width: 2,
                            ),
                          ),
                        ),
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(1),
                        ],
                        onChanged: (value) => onOtpChanged(value, index),
                        onFieldSubmitted: (val) {
                          if (index == 4 && isButtonActive.value) {
                            verifyEmail();
                          }
                        },
                      ),
                    );
                  }),
                ),

                SizedBox(height: 20.h),

                // Resend OTP + Countdown
                GestureDetector(
                  onTap: showButton.value && !isResending.value
                      ? resendOtp
                      : null,
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Row(
                      children: [
                        if (isResending.value) ...[
                          SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            "Sending...",
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontFamily: 'Inter',
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ] else if (showButton.value) ...[
                          Text(
                            "Resend code",
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontFamily: 'Inter',
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ] else ...[
                          Text.rich(
                            TextSpan(
                              text: "Resend code in ",
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontFamily: 'Inter',
                                color: Colors.black,
                                fontWeight: FontWeight.w400,
                              ),
                              children: [
                                WidgetSpan(
                                  alignment: PlaceholderAlignment.baseline,
                                  baseline: TextBaseline.alphabetic,
                                  child: GradientText(
                                    "${(otpCountDown.value ~/ 60).toString().padLeft(2, '0')}:${(otpCountDown.value % 60).toString().padLeft(2, '0')}",
                                    style: TextStyle(
                                      fontSize: 16.sp,
                                      fontFamily: 'Inter',
                                      fontWeight: FontWeight.w700,
                                    ),
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color.fromRGBO(196, 0, 0, 1),
                                        Color.fromRGBO(254, 151, 56, 1),
                                      ],
                                      begin: Alignment.centerLeft,
                                      end: Alignment.centerRight,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 20.h),

                // Confirm Button with StreamBuilder
                StreamBuilder<AuthState>(
                  stream: authBloc.stream,
                  initialData: authBloc.state,
                  builder: (context, snapshot) {
                    final state = snapshot.data!;
                    final isLoading = state is VerifyingEmailState;

                    return CustomButton(
                      onPressed: isButtonActive.value && !isLoading
                          ? verifyEmail
                          : null,
                      height: 65.h,
                      bgColor: AppTheme.primaryColor,
                      borderRadius: BorderRadius.circular(15.r),
                      child: isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              "Confirm",
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 16.sp,
                                color: Colors.white,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
