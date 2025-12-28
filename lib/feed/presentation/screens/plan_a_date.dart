import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:notjustdating/auth/presentation/widgets/app_appbar.dart';
import 'package:notjustdating/utils/color.dart';

import '../../../auth/presentation/widgets/custom_btn.dart';

class PlanADate extends StatelessWidget {
  const PlanADate({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: OfWhichAppBar(titleText: 'Plan a Date'),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 12),
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: Color(0xffEC5873),
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  colors: [Color(0xffEC5873), Color(0xff475BD8)],
                  begin: Alignment.center,
                  end: Alignment.bottomCenter,
                ),
                image: DecorationImage(
                  image: AssetImage('assets/png/pattern.png'),
                  fit: BoxFit.cover,
                ),
              ),
              height: 350.h,
              width: 400.w,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Ready to go on a Date\nwith Rosie?',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26.sp,
                      fontFamily: "Inter",
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 30.h),

                  // Overlapping images
                  SizedBox(
                    height: 112.h,
                    width: 800,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        // Left image (Main user)
                        Positioned(
                          left: 50.w,
                          child: Image.asset(
                            'assets/png/main_user.png',
                            fit: BoxFit.cover,
                            width: 112.w,
                            height: 112.h,
                          ),
                        ),

                        // Center icon (Cheers/Heart)
                        Container(
                          width: 79.w,
                          height: 79.h,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Image.asset(
                              'assets/png/cheers.png',
                              // width: 40.w,
                              // height: 40.h,
                            ),
                          ),
                        ),

                        // Right image (Rosie)
                        Positioned(
                          right: 50.w,
                          child: Container(
                            width: 112.w,
                            height: 112.h,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 3),
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                'assets/png/rosie_image.png',
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 30.h),

                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 40.w),
                    child: CustomButton(
                      bgColor: Colors.white,
                      height: 59.h,
                      borderRadius: BorderRadius.circular(15.r),
                      width: MediaQuery.of(context).size.width,
                      onPressed: () {},
                      child: Text(
                        "Plan a Date",
                        style: TextStyle(
                          fontSize: 16.sp,
                          color: kSecondaryColor,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
