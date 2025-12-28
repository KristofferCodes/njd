import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:notjustdating/navigator/navigator_helper.dart';
import 'package:notjustdating/navigator/routes_arguments.dart';

import '../../../navigator/routes.dart';
import '../../../utils/theme.dart';
import '../widgets/back_btn.dart';
import '../widgets/custom_btn.dart';

class UserTypeSelectionScreen extends HookWidget {
  const UserTypeSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Local state with hooks
    final currentIndex = useState<int>(-1);
    final selectedUserType = useState<String?>(null);

    return Scaffold(
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.0.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 70.h),
                Row(
                  children: [
                    const AppBackButton(),
                    SizedBox(width: 10.w),
                    Text(
                      "Select an account",
                      style: TextStyle(
                        fontSize: 18.sp,
                        color: const Color(0xFF535353),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 40.h),
                Text(
                  "Select user type",
                  style: TextStyle(
                    fontSize: 24.sp,
                    fontFamily: 'Inter',
                    color: Colors.black,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 6.h),
                Text(
                  "Tell us why you are here on Not just Dating.",
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: const Color(0xFF646464),
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w400,
                  ),
                ),
                SizedBox(height: 30.h),
                SizedBox(
                  width: MediaQuery.of(context).size.width,
                  height: MediaQuery.of(context).size.height * 0.32,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    separatorBuilder: (_, __) => SizedBox(width: 10.w),
                    itemCount: userTypes.length,
                    itemBuilder: (context, index) {
                      final userType = userTypes[index];
                      return GestureDetector(
                        onTap: () {
                          currentIndex.value = index;
                        },
                        child: SelectionWidget(
                          isSelected: currentIndex.value == index,
                          title: userType.title,
                          subTitle: userType.subTitle,
                          iconUrl: userType.iconUrl,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
            Column(
              children: [
                CustomButton(
                  bgColor: AppTheme.primaryColor,
                  onPressed: currentIndex.value == -1
                      ? null
                      : () {
                          switch (currentIndex.value) {
                            case 0:
                              selectedUserType.value = "user";
                              break;
                            case 1:
                              selectedUserType.value = "content-creator";
                              break;
                          }

                          // Replace this with your navigation
                          if (currentIndex.value == 0) {
                            context.navigateTo(
                              Routes.register,
                              arguments: RegisterArgs(
                                userType: selectedUserType.value ?? '',
                              ),
                            );
                          } else {}
                        },
                  height: 65.h,
                  borderRadius: BorderRadius.circular(10.r),
                  width: MediaQuery.of(context).size.width,
                  child: Text(
                    "Continue",
                    style: TextStyle(
                      fontWeight: FontWeight.w400,
                      fontFamily: 'Inter',
                      color: Colors.white,
                      fontSize: 16.sp,
                    ),
                  ),
                ),
                SizedBox(height: 40.h),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class SelectionWidget extends StatelessWidget {
  const SelectionWidget({
    super.key,
    required this.iconUrl,
    required this.title,
    required this.subTitle,
    required this.isSelected,
  });

  final String iconUrl;
  final String title;
  final String subTitle;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.31,
      width: MediaQuery.of(context).size.width * 0.42,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.r),
        border: Border.all(
          color: isSelected ? AppTheme.primaryColor : const Color(0xFFCACACA),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 10.0.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            //SizedBox(height: 30.h),
            Image.asset(iconUrl),
            //SizedBox(height: 10.h),
            Text(
              title,
              style: TextStyle(
                fontSize: 16.sp,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w600,
              ),
            ),
            //SizedBox(height: 10.h),
            Text(
              subTitle,
              style: TextStyle(
                color: const Color(0xFF646464),
                fontWeight: FontWeight.w400,
                fontSize: 12.sp,
                fontFamily: 'Inter',
              ),
            ),
            //const Spacer(),
            Align(
              alignment: Alignment.bottomRight,
              child: isSelected
                  ? Image.asset("assets/png/selection_circle.png")
                  : Container(
                      height: 30.h,
                      width: 30.w,
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFE3E3E3)),
                        shape: BoxShape.circle,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class UserType {
  final String iconUrl;
  final String title;
  final String subTitle;

  UserType({
    required this.iconUrl,
    required this.title,
    required this.subTitle,
  });
}

final List<UserType> userTypes = [
  UserType(
    iconUrl: "assets/png/match_icon.png",
    title: "Match Making",
    subTitle: "I am here to match \nwith singles looking for \nrelationship.",
  ),
  UserType(
    iconUrl: "assets/png/video_icon.png",
    title: "Content Creator",
    subTitle: "I am here to create \nnvideo podcast and relatable \ncontents.",
  ),
];
