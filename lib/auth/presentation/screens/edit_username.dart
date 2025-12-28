import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:notjustdating/navigator/navigator_helper.dart';

import '../../../navigator/routes.dart';
import '../../../utils/theme.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/app_appbar.dart';
import '../widgets/custom_btn.dart';
import '../widgets/custom_text_field.dart';

class EditUserName extends HookWidget {
  const EditUserName({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = useTextEditingController();
    final formKey = useMemoized(() => GlobalKey<FormState>());
    final isButtonActive = useState(false);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const OfWhichAppBar(
        leadingIcon: true,
        titleText: "Personal Information",
        backgroundColor: Colors.white,
      ),
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is DataStoredState) {
            // Data stored locally, navigate to next screen
            context.navigateTo(Routes.want);
          }
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Form(
            key: formKey,
            onChanged: () {
              isButtonActive.value = formKey.currentState?.validate() ?? false;
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "What is your name",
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
                        text: "This name will be seen by other users.",
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 16.sp,
                          fontFamily: "Inter",
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    SizedBox(height: 35.h),
                    CustomTextFieldWidget(
                      controller: controller,
                      filled: true,
                      label: "Full name",
                      hintText: "Enter your full name",
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Full name is required";
                        }
                        if (value.trim().length < 2) {
                          return "Name must be at least 2 characters";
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
                    const SizedBox(height: 10),
                    const Text(
                      "Note: this can only be edited once",
                      style: TextStyle(
                        color: Colors.red,
                        fontSize: 16,
                        fontFamily: 'Inter',
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 50.0),
                  child: Column(
                    children: [
                      CustomButton(
                        bgColor: isButtonActive.value
                            ? AppTheme.primaryColor
                            : Colors.grey,
                        height: 59.h,
                        borderRadius: BorderRadius.circular(15.r),
                        width: MediaQuery.of(context).size.width,
                        onPressed: isButtonActive.value
                            ? () {
                                debugPrint(
                                  "Saved name: ${controller.text.trim()}",
                                );

                                // Store full name in BLoC using context.read
                                context.read<AuthBloc>().add(
                                  StoreFullNameEvent(
                                    fullName: controller.text.trim(),
                                  ),
                                );
                                //context.navigateTo(Routes.want);
                              }
                            : null,
                        child: Text(
                          "Save",
                          style: TextStyle(
                            fontSize: 16.sp,
                            color: Colors.white,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                      SizedBox(height: 10.h),
                    ],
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
