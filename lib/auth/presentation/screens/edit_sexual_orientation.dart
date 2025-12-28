import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:notjustdating/navigator/navigator_helper.dart';

import '../../../navigator/routes.dart';
import '../../../services/network_service.dart';
import '../../../utils/theme.dart';
import '../../data/repository/repo_impl.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/app_appbar.dart';
import '../widgets/custom_btn.dart';

class EditSexualOrientation extends HookWidget {
  const EditSexualOrientation({super.key});

  @override
  Widget build(BuildContext context) {
    final currentIndex = useState<int>(-1);

    // Example relationship options
    final relationships = [
      "Single",
      "Divorced",
      "Single Parent",
      "Widow",
      "Open relationship",
      "Married",
      "Others",
    ];

    final descriptions = [
      "Single and not in any relationship",
      "Married before and parted ways in my marriage",
      "I am a single parent with children/child",
      "Married before but partner is dead",
      "I am in a relationship but open to another",
      "I am married and will like to meet new friends",
      "Select the category you fall under",
    ];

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
            context.navigateTo(Routes.editUsername);
          }
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Your relationship status",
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
                        text: "You can change your status at any time",
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 16.sp,
                          fontFamily: "Inter",
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    SizedBox(height: 35.h),
                    ListView.separated(
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 10),
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: relationships.length,
                      itemBuilder: (context, index) {
                        final value = relationships[index];
                        final description = descriptions[index];
                        return GestureDetector(
                          onTap: () => currentIndex.value = index,
                          child: SelectionWidget(
                            isSelected: currentIndex.value == index,
                            label: value,
                            desc: description,
                          ),
                        );
                      },
                    ),
                  ],
                ),
                //SizedBox(height: 10.h),
                Column(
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
                              final selected =
                                  relationships[currentIndex.value];
                              debugPrint(
                                "Saved relationship status: $selected",
                              );

                              // Store relationship status in BLoC
                              context.read<AuthBloc>().add(
                                StoreRelationshipStatusEvent(
                                  relationshipStatus: selected,
                                ),
                              );
                            },
                      child: Text(
                        "Continue",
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SelectionWidget extends StatelessWidget {
  const SelectionWidget({
    super.key,
    required this.label,
    required this.desc,
    this.isSelected = false,
  });

  final String label;
  final String desc;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      decoration: BoxDecoration(
        border: Border.all(
          color: isSelected ? AppTheme.primaryColor : Colors.grey,
          width: isSelected ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(10),
        color: isSelected ? AppTheme.primaryColor.withOpacity(0.1) : null,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Inter',
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
                Text(
                  desc,
                  style: const TextStyle(
                    fontSize: 11,
                    fontFamily: 'Inter',
                    color: Color(0xff646464),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          isSelected
              ? Image.asset('assets/png/selection_circle.png')
              : const Icon(Icons.circle_outlined, color: Colors.grey),
        ],
      ),
    );
  }
}
