import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:notjustdating/navigator/navigator_helper.dart';

import '../../../navigator/routes.dart';
import '../../../utils/theme.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/custom_btn.dart';

class DateOfBirthScreen extends HookWidget {
  const DateOfBirthScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dob = useState("");

    return Scaffold(
      appBar: AppBar(
        title: const Text("Personal Information"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is DataStoredState) {
            // Data stored locally, navigate to gender screen
            context.navigateTo(Routes.genderScreen);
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
                  const SizedBox(height: 25),
                  const Text(
                    "Enter your date of Birth",
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Inter',
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    "User will see only your age.",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.black54,
                      fontFamily: 'Inter',
                    ),
                  ),
                  const SizedBox(height: 35),
                  const Text(
                    "Date of birth",
                    style: TextStyle(fontSize: 16, fontFamily: 'Inter'),
                  ),
                  const SizedBox(height: 10),
                  DateOfBirthForm(onChanged: (val) => dob.value = val),
                  const SizedBox(height: 40),
                  Column(
                    children: [
                      CustomButton(
                        bgColor: dob.value.isEmpty
                            ? Colors.grey
                            : AppTheme.primaryColor,
                        height: 59.h,
                        borderRadius: BorderRadius.circular(15.r),
                        width: MediaQuery.of(context).size.width,
                        onPressed: dob.value.isEmpty
                            ? null
                            : () {
                                final age = calculateUserAge(dob.value);
                                if (age < 18) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'You must be at least 18 years old',
                                      ),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                  return;
                                }

                                // Store date of birth in BLoC using context.read
                                context.read<AuthBloc>().add(
                                  StoreDateOfBirthEvent(dob: dob.value),
                                );
                              },
                        child: Text(
                          "Next",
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
                  const SizedBox(height: 20),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  int calculateUserAge(String date) {
    if (date.isEmpty) return 0;

    try {
      final parts = date.split('-');
      if (parts.length != 3) return 0;

      final birthDay = int.parse(parts[2]);
      final birthMonth = int.parse(parts[1]);
      final birthYear = int.parse(parts[0]);

      final birthDate = DateTime(birthYear, birthMonth, birthDay);
      final currentDate = DateTime.now();
      var age = currentDate.year - birthDate.year;

      if (currentDate.month < birthDate.month ||
          (currentDate.month == birthDate.month &&
              currentDate.day < birthDate.day)) {
        age--;
      }
      return age;
    } catch (e) {
      return 0;
    }
  }
}

class DateOfBirthForm extends HookWidget {
  const DateOfBirthForm({super.key, this.onChanged});
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final dayController = useTextEditingController();
    final monthController = useTextEditingController();
    final yearController = useTextEditingController();

    void updateDob() {
      if (dayController.text.length == 2 &&
          monthController.text.length == 2 &&
          yearController.text.length == 4) {
        final dob =
            "${yearController.text}-${monthController.text}-${dayController.text}";
        onChanged?.call(dob);
      } else {
        onChanged?.call("");
      }
    }

    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: dayController,
            decoration: InputDecoration(
              hintText: "DD",
              hintStyle: TextStyle(fontFamily: 'Inter', color: Colors.grey),
              focusColor: AppTheme.primaryColor,
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: AppTheme.primaryColor),
                borderRadius: BorderRadius.circular(8),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 16,
              ),
            ),
            keyboardType: TextInputType.number,
            maxLength: 2,
            buildCounter:
                (
                  context, {
                  required currentLength,
                  required isFocused,
                  maxLength,
                }) => null,
            onChanged: (value) {
              if (value.length == 2) {
                FocusScope.of(context).nextFocus();
              }
              updateDob();
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            controller: monthController,
            decoration: InputDecoration(
              hintText: "MM",
              hintStyle: TextStyle(fontFamily: 'Inter', color: Colors.grey),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: AppTheme.primaryColor),
                borderRadius: BorderRadius.circular(8),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 16,
              ),
            ),
            keyboardType: TextInputType.number,
            maxLength: 2,
            buildCounter:
                (
                  context, {
                  required currentLength,
                  required isFocused,
                  maxLength,
                }) => null,
            onChanged: (value) {
              if (value.length == 2) {
                FocusScope.of(context).nextFocus();
              }
              updateDob();
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            controller: yearController,
            decoration: InputDecoration(
              hintText: "YYYY",
              hintStyle: TextStyle(fontFamily: 'Inter', color: Colors.grey),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: AppTheme.primaryColor),
                borderRadius: BorderRadius.circular(8),
              ),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(8),
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 16,
              ),
            ),
            keyboardType: TextInputType.number,
            maxLength: 4,
            buildCounter:
                (
                  context, {
                  required currentLength,
                  required isFocused,
                  maxLength,
                }) => null,
            onChanged: (value) {
              updateDob();
            },
          ),
        ),
      ],
    );
  }
}
