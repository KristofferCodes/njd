import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:notjustdating/navigator/navigator_helper.dart';
import 'package:notjustdating/utils/theme.dart';

import '../../../navigator/routes.dart';
import '../../../services/network_service.dart';
import '../../../services/session_manager.dart';
import '../../data/repository/repo_impl.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/app_appbar.dart';
import '../widgets/custom_btn.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/validators.dart';
import 'reusable_success_page.dart';

Future<void> _setPasswordl(BuildContext context) async {
  await SessionManager.instance.setPassword();
}

class CreatePasswordScreen extends HookWidget {
  const CreatePasswordScreen({super.key, this.userType, this.email});
  final String? userType;
  final String? email;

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
    final passwordController = useTextEditingController();
    final confirmPasswordController = useTextEditingController();

    // States
    final obscurePassword = useState(true);
    final obscureConfirmPassword = useState(true);
    final isButtonActive = useState(false);

    final passwordStrength = useState("");
    final passwordStrengthLevel = useState<double>(0);
    final passwordStrengthColor = useState<Color>(Colors.grey);

    // Listen to BLoC state changes
    useEffect(() {
      final subscription = authBloc.stream.listen((state) {
        if (state is ChangePasswordSuccessState) {
          _setPasswordl(context);
          // Navigate to success screen
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => SuccessPage(
                title: "Password Created Successfully!",
                description:
                    "Your password has been set. You can now proceed to complete your profile.",
                onPressed: () {
                  context.navigateTo(Routes.orientation);
                },
              ),
            ),
          );
        } else if (state is ChangePasswordFailureState) {
          // Show error message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.error), backgroundColor: Colors.red),
          );
        }
      });

      return () => subscription.cancel();
    }, []);

    // Password checker
    void checkPasswordStrength(String value) {
      if (value.isEmpty) {
        passwordStrength.value = "";
        passwordStrengthLevel.value = 0;
        passwordStrengthColor.value = Colors.grey;
      } else if (value.length < 6) {
        passwordStrength.value = "weak";
        passwordStrengthLevel.value = 0.3;
        passwordStrengthColor.value = Colors.red;
      } else if (value.length < 10) {
        passwordStrength.value = "moderate";
        passwordStrengthLevel.value = 0.65;
        passwordStrengthColor.value = Colors.yellow;
      } else {
        passwordStrength.value = "good";
        passwordStrengthLevel.value = 1.0;
        passwordStrengthColor.value = Colors.green;
      }
    }

    void submitPassword() {
      if (formKey.currentState!.validate()) {
        authBloc.add(ChangePasswordEvent(password: passwordController.text));
      }
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const OfWhichAppBar(
        leadingIcon: true,
        titleText: "Create Password",
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.0.w),
          child: Form(
            key: formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            onChanged: () {
              isButtonActive.value = formKey.currentState!.validate();
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Create password",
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
                    text: "Lets create a password to secure your account",
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 16.sp,
                      fontFamily: "Inter",
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
                SizedBox(height: 35.h),

                // Password field
                CustomTextFieldWidget(
                  obscureText: obscurePassword.value,
                  controller: passwordController,
                  contentPadding: EdgeInsets.zero,
                  suffix: GestureDetector(
                    onTap: () => obscurePassword.value = !obscurePassword.value,
                    child: obscurePassword.value
                        ? SvgPicture.asset(
                            "assets/images/svgs/password_hide.svg",
                          )
                        : SvgPicture.asset(
                            "assets/images/svgs/password_show.svg",
                          ),
                  ),
                  onChanged: checkPasswordStrength,
                  label: "Password",
                  hintText: "Enter your password",
                  //validator: (value) => OfWhichValidator().password(value),
                  labelTextStyle: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14.sp,
                    color: Colors.black,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                SizedBox(height: 19.h),

                // Confirm password field
                CustomTextFieldWidget(
                  obscureText: obscureConfirmPassword.value,
                  controller: confirmPasswordController,
                  contentPadding: EdgeInsets.zero,
                  suffix: GestureDetector(
                    onTap: () => obscureConfirmPassword.value =
                        !obscureConfirmPassword.value,
                    child: obscureConfirmPassword.value
                        ? SvgPicture.asset("assets/svg/password_hide.svg")
                        : SvgPicture.asset("assets/svg/password_show.svg"),
                  ),
                  label: "Confirm Password",
                  hintText: "Enter your password",
                  validator: (value) => OfWhichValidator().confirmPassword(
                    passwordController.text,
                    confirmPasswordController.text,
                  ),
                  labelTextStyle: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14.sp,
                    color: Colors.black,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                SizedBox(height: 30.h),

                // Password strength indicator
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          "Password strength: ",
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w700,
                            fontSize: 14.sp,
                          ),
                        ),
                        SizedBox(width: 8.w),
                        Text(
                          passwordStrength.value,
                          style: TextStyle(
                            color: passwordStrengthColor.value,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10.h),
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.5,
                      child: LinearProgressIndicator(
                        value: passwordStrengthLevel.value,
                        color: passwordStrengthColor.value,
                        backgroundColor: Color(0xffeaeaea),
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 30.h),

                // Submit button with StreamBuilder
                StreamBuilder<AuthState>(
                  stream: authBloc.stream,
                  initialData: authBloc.state,
                  builder: (context, snapshot) {
                    final state = snapshot.data!;
                    final isLoading = state is ChangingPasswordState;

                    return CustomButton(
                      height: 59.h,
                      bgColor: AppTheme.primaryColor,
                      borderRadius: BorderRadius.circular(15.r),
                      width: MediaQuery.of(context).size.width,
                      onPressed:
                          passwordController.text ==
                              confirmPasswordController.text
                          ? submitPassword
                          : null,
                      child: isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : Text(
                              "Submit",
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}
