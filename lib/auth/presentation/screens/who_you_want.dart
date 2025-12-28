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

class Want extends HookWidget {
  const Want({super.key});

  @override
  Widget build(BuildContext context) {
    final currentIndex = useState(-1);

    final genders = ["Male", "Female", "Both"];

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
            // Data stored locally, navigate to add photo screen
            context.navigateTo(Routes.addPhoto);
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
                    "Who are you looking for?",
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
                      text: "You'll only see ones that you choose",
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
                    CustomButton(
                      bgColor: currentIndex.value == -1
                          ? Colors.grey
                          : AppTheme.primaryColor,
                      height: 59.h,
                      borderRadius: BorderRadius.circular(15.r),
                      width: MediaQuery.of(context).size.width,
                      onPressed: currentIndex.value == -1
                          ? null
                          : () {
                              final selected = genders[currentIndex.value];
                              debugPrint("Selected preference: $selected");

                              // Store preference in BLoC using context.read
                              context.read<AuthBloc>().add(
                                StorePreferenceEvent(preference: selected),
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
