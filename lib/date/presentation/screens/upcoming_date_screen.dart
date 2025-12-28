// lib/features/dates/presentation/screens/upcoming_date_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:notjustdating/auth/presentation/widgets/app_appbar.dart';
import '../../../auth/presentation/widgets/custom_btn.dart';
import '../../data/models/date_models.dart';
import 'date_progress_screen.dart';

class UpcomingDateScreen extends StatelessWidget {
  final DateRequest dateRequest;

  const UpcomingDateScreen({super.key, required this.dateRequest});

  @override
  Widget build(BuildContext context) {
    final partnerName = dateRequest.partner.fullName ?? 'Partner';
    final userName = dateRequest.user.fullName ?? 'You';
    final displayDate = dateRequest.date ?? 'TBD';
    final displayTime = dateRequest.time ?? 'TBD';
    final displayLocation = dateRequest.location ?? 'Location TBD';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: OfWhichAppBar(titleText: 'Upcoming date'),
      body: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF8B4B7C), Color(0xFF4B5ED8)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                padding: EdgeInsets.all(24.w),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Cheers icon
                    Container(
                      width: 80.w,
                      height: 80.h,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        image: DecorationImage(
                          image: AssetImage('assets/png/drinks.png'),
                        ),
                      ),
                    ),

                    // Main content
                    Column(
                      children: [
                        Text(
                          'Your date has been set',
                          style: TextStyle(
                            fontSize: 20.sp,
                            fontFamily: 'Inter',
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          'If it helps you feel safe, you can share your\ndate details with a friend.',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontFamily: 'Inter',
                            color: Colors.white,
                            fontWeight: FontWeight.w400,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 24.h),
                        Text(
                          'Here on dating safety',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontFamily: 'Inter',
                            color: Colors.white,
                            fontWeight: FontWeight.w500,
                            decoration: TextDecoration.underline,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),

                    // Date details card
                    Container(
                      //height: 290.h,
                      decoration: BoxDecoration(
                        //color: Colors.white,
                        image: DecorationImage(
                          image: AssetImage('assets/png/shape.png'),
                        ),
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      padding: EdgeInsets.all(20.w),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$userName & $partnerName\nare going on a date',
                            style: TextStyle(
                              fontSize: 30.sp,
                              fontFamily: 'Inter',
                              color: Colors.black,
                              letterSpacing: .00000005,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: 16.h),
                          Align(
                            alignment: Alignment.center,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20.0,
                              ),
                              child: _buildDetailRow(
                                'clock',
                                '${dateRequest.date ?? dateRequest.requesterAvailabilityOptions?.first.date ?? 'TBD'} - ${dateRequest.time ?? dateRequest.requesterAvailabilityOptions?.first.time ?? 'TBD'}',
                              ),
                            ),
                          ),
                          SizedBox(height: 12.h),
                          // _buildDetailRow(
                          //   'pin',
                          //   '${dateRequest.requestedLocations!.first ?? 'TBD'}',
                          // ),
                          SizedBox(height: 20.h),
                          // Row(
                          //   children: [
                          //     Expanded(
                          //       child: OutlinedButton(
                          //         onPressed: () {},
                          //         style: OutlinedButton.styleFrom(
                          //           side: const BorderSide(
                          //             color: Color(0xFFbdbdbd),
                          //           ),
                          //           shape: RoundedRectangleBorder(
                          //             borderRadius: BorderRadius.circular(12.r),
                          //           ),
                          //           padding: EdgeInsets.symmetric(
                          //             vertical: 12.h,
                          //           ),
                          //         ),
                          //         child: Text(
                          //           'Saved',
                          //           style: TextStyle(
                          //             fontSize: 14.sp,
                          //             fontFamily: 'Inter',
                          //             color: Colors.black,
                          //             fontWeight: FontWeight.w500,
                          //           ),
                          //         ),
                          //       ),
                          //     ),
                          //     SizedBox(width: 12.w),
                          //     Expanded(
                          //       child: OutlinedButton(
                          //         onPressed: () {},
                          //         style: OutlinedButton.styleFrom(
                          //           side: const BorderSide(
                          //             color: Color(0xFF),
                          //           ),
                          //           shape: RoundedRectangleBorder(
                          //             borderRadius: BorderRadius.circular(12.r),
                          //           ),
                          //           padding: EdgeInsets.symmetric(
                          //             vertical: 12.h,
                          //           ),
                          //         ),
                          //         child: Text(
                          //           'Shared',
                          //           style: TextStyle(
                          //             fontSize: 14.sp,
                          //             fontFamily: 'Inter',
                          //             color: const Color(0xFFEC5873),
                          //             fontWeight: FontWeight.w500,
                          //           ),
                          //         ),
                          //       ),
                          //     ),
                          //   ],
                          // ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 16.h),

            // CustomButton(
            //   bgColor: const Color(0xFFEC5873),
            //   height: 56.h,
            //   borderRadius: BorderRadius.circular(15.r),
            //   width: double.infinity,
            //   onPressed: () {},
            //   child: Text(
            //     'Get Direction on Map',
            //     style: TextStyle(
            //       fontSize: 16.sp,
            //       fontFamily: 'Inter',
            //       color: Colors.white,
            //       fontWeight: FontWeight.w500,
            //     ),
            //   ),
            // ),
            CustomButton(
              bgColor: Colors.white,
              borderColor: Color(0xffb9b9b9),
              height: 56.h,
              borderRadius: BorderRadius.circular(15.r),
              width: double.infinity,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        DateProgressScreen(dateRequest: dateRequest),
                  ),
                );
              },
              child: Text(
                'Check date progress',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontFamily: 'Inter',
                  color: Colors.black,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            SizedBox(height: 40.h),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String img, String text) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset('assets/png/$img.png', width: 20, height: 20),
        SizedBox(width: 8.w),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14.sp,
              fontFamily: 'Inter',
              color: Colors.black87,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }
}
