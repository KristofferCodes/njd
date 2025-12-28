import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:notjustdating/utils/theme.dart';

import '../widgets/app_appbar.dart';
import '../widgets/custom_btn.dart';
import '../widgets/custom_text_field.dart';

class ForgotPassswordScreen extends HookWidget {
  const ForgotPassswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final formKey = useMemoized(() => GlobalKey<FormState>());
    final emailController = useTextEditingController();
    final isButtonActive = useState(false);
    final isLoading = useState(false);

    void onFormChanged() {
      final valid = formKey.currentState?.validate() ?? false;
      isButtonActive.value = valid;
    }

    return Scaffold(
      appBar: const OfWhichAppBar(
        backgroundColor: Colors.white,
        titleText: "Reset Password",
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
                  "Forgot password?",
                  style: TextStyle(
                    fontSize: 24.sp,
                    fontFamily: 'Inter',
                    color: Colors.black,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  "Enter the email address with your account and we’ll send an email with confirmation to reset your password.",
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

                /// Continue button
                CustomButton(
                  bgColor: AppTheme.primaryColor,
                  height: 59.h,
                  borderRadius: BorderRadius.circular(15.r),
                  width: MediaQuery.of(context).size.width,
                  onPressed: isButtonActive.value
                      ? () {
                          // isLoading.value = true;
                          // await Future.delayed(const Duration(seconds: 2));
                          // isLoading.value = false;
                          // // Example signup action
                          // debugPrint(
                          //   "Signing up with: ${emailController.text}",
                          // );
                          // context.navigateTo(
                          //   Routes.confirmEmail,
                          //   arguments: EmailConfirmArgs(
                          //     userType: userType,
                          //     email: emailController.text.trim(),
                          //   ),
                          // );
                        }
                      : null,
                  child: isLoading.value
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          "Send code",
                          style: TextStyle(
                            fontSize: 16.sp,
                            color: Colors.white,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                ),
                SizedBox(height: 20.h),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
