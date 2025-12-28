import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:notjustdating/navigator/navigator_helper.dart';

import '../../../navigator/routes.dart';
import '../../../services/session_manager.dart';
import '../../../utils/theme.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/app_appbar.dart';
import '../widgets/custom_btn.dart';
import 'reusable_success_page.dart';

Future<void> _completeProfile(BuildContext context) async {
  await SessionManager.instance.completeProfile();
}

class GenderScreen extends HookWidget {
  const GenderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentIndex = useState(-1);

    final genders = ["Male", "Female", "Other"];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const OfWhichAppBar(
        leadingIcon: true,
        titleText: "Personal Information",
        backgroundColor: Colors.white,
      ),
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is UpdatePersonalInfoSuccessState) {
            // Navigate to final success screen
            _completeProfile(context);
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => SuccessPage(
                  title: "Profile Created Successfully!",
                  description:
                      "Welcome to Not Just Dating! Your profile has been created and you can now start connecting with people.",
                  onPressed: () {
                    // Navigate to main app or login
                    context.navigateTo(Routes.server);
                  },
                ),
              ),
            );
          } else if (state is UpdatePersonalInfoFailureState) {
            // Show error message
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Failed to update profile: ${state.error}'),
                backgroundColor: Colors.red,
                duration: const Duration(seconds: 5),
              ),
            );
          }
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "What is your gender?",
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
                      text: "It'll help to find people for you",
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 16.sp,
                        fontFamily: "Inter",
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                  SizedBox(height: 35.h),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: genders.length,
                    itemBuilder: (context, index) {
                      final gender = genders[index];
                      return GestureDetector(
                        onTap: () => currentIndex.value = index,
                        child: GenderWidget(
                          label: gender,
                          isSelected: currentIndex.value == index,
                          showDivider: index != genders.length - 1,
                        ),
                      );
                    },
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 50.0),
                child: Column(
                  children: [
                    BlocBuilder<AuthBloc, AuthState>(
                      builder: (context, state) {
                        final isLoading = state is UpdatingPersonalInfoState;

                        return CustomButton(
                          bgColor: currentIndex.value == -1
                              ? Colors.grey
                              : AppTheme.primaryColor,
                          height: 59.h,
                          borderRadius: BorderRadius.circular(15.r),
                          width: MediaQuery.of(context).size.width,
                          onPressed: currentIndex.value == -1 || isLoading
                              ? null
                              : () {
                                  final selectedGender =
                                      genders[currentIndex.value];
                                  debugPrint(
                                    "Selected gender: $selectedGender",
                                  );

                                  // Get stored data from BLoC and submit everything
                                  final currentState = context
                                      .read<AuthBloc>()
                                      .state;

                                  if (currentState is DataStoredState) {
                                    final userData = currentState.userData;

                                    // Validate that we have all required data
                                    if (userData.relationshipStatus == null ||
                                        userData.relationshipStatus!.isEmpty ||
                                        userData.fullName == null ||
                                        userData.fullName!.isEmpty ||
                                        userData.preference == null ||
                                        userData.preference!.isEmpty ||
                                        userData.dob == null ||
                                        userData.dob!.isEmpty) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Some information is missing. Please go back and complete all fields.',
                                          ),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                      return;
                                    }

                                    // Submit all personal information to API
                                    context.read<AuthBloc>().add(
                                      UpdatePersonalInfoEvent(
                                        relationshipStatus:
                                            userData.relationshipStatus!,
                                        fullName: userData.fullName!,
                                        preference: userData.preference!,
                                        gender: selectedGender,
                                        dob: userData.dob!,
                                        selectedImages:
                                            userData.selectedImages ?? [],
                                      ),
                                    );
                                    print({currentState.userData});
                                  } else {
                                    print({currentState});
                                    //  print({
                                    //   "relationshipStatus":
                                    //       userData.relationshipStatus!,
                                    //   "fullName": userData.fullName!,
                                    //   "preference": userData.preference!,
                                    //   "gender": selectedGender,
                                    //   "dob": userData.dob!,
                                    //   "selectedImages":
                                    //       userData.selectedImages ?? [],
                                    // });
                                    // Fallback: show error if state is not DataStoredState
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Unable to retrieve user data. Please restart the process.',
                                        ),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                },
                          child: isLoading
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                )
                              : Text(
                                  "Complete Registration",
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
                    SizedBox(height: 10.h),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class GenderWidget extends StatelessWidget {
  const GenderWidget({
    super.key,
    required this.label,
    this.isSelected = false,
    this.showDivider = true,
  });

  final String label;
  final bool isSelected;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Container(
        height: 60,
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? AppTheme.primaryColor : Colors.grey,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
          color: isSelected ? AppTheme.primaryColor.withOpacity(0.1) : null,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'Inter',
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
            isSelected
                ? Image.asset('assets/png/selection_circle.png')
                : const Icon(Icons.circle_outlined, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
