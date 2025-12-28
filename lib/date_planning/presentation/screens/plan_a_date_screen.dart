// lib/features/date/presentation/screens/plan_a_date_intro_screen_fixed.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:notjustdating/auth/presentation/widgets/app_appbar.dart';
import 'package:notjustdating/auth/presentation/widgets/custom_btn.dart';
import 'package:notjustdating/utils/color.dart';

import '../../../feed/data/models/feed_models.dart';
import '../bloc/date_planning_bloc.dart';
import '../bloc/date_planning_event.dart';
import '../bloc/date_planning_state.dart';
import 'choose_location_date_screen.dart';

class PlanADateIntroScreen extends StatelessWidget {
  final FeedUser matchedUser;
  final String? currentUserPhoto;

  const PlanADateIntroScreen({
    super.key,
    required this.matchedUser,
    this.currentUserPhoto,
  });

  @override
  Widget build(BuildContext context) {
    return BlocListener<DatePlanningBloc, DatePlanningState>(
      listener: (context, state) {
        if (state is DatePlanningError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: OfWhichAppBar(titleText: 'Plan a Date'),
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 12.h),
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xffEC5873),
                  borderRadius: BorderRadius.circular(20.r),
                  gradient: const LinearGradient(
                    colors: [kPinkyColor, Color(0xff475BD8)],
                    begin: Alignment.center,
                    end: Alignment.bottomCenter,
                  ),
                  image: const DecorationImage(
                    image: AssetImage('assets/png/pattern.png'),
                    fit: BoxFit.cover,
                  ),
                ),
                height: 350.h,
                width: double.infinity,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Ready to go on a Date\nwith ${matchedUser.fullName?.split(' ').first ?? 'them'}?',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26.sp,
                        fontFamily: "Inter",
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 30.h),

                    // Overlapping images with cheers icon
                    SizedBox(
                      height: 112.h,
                      child: Stack(
                        alignment: Alignment.center,
                        clipBehavior: Clip.none,
                        children: [
                          // Left image (Current user)
                          Positioned(
                            left: 30.w,
                            child: CircleAvatar(
                              backgroundImage: AssetImage(
                                'assets/png/main_user.png',
                              ),
                              radius: 50,
                            ),
                          ),

                          // Right image (Matched user)
                          Positioned(
                            right: 30.w,
                            child: CircleAvatar(
                              backgroundImage: AssetImage(
                                'assets/png/rosie_image.png',
                              ),
                              radius: 50,
                            ),
                          ),

                          // Center icon (Cheers) - overlapping both images
                          Positioned(
                            child: Container(
                              width: 79.w,
                              height: 79.h,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                image: DecorationImage(
                                  image: AssetImage('assets/png/cheers.png'),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 10.h),

                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 40.w),
                      child: CustomButton(
                        bgColor: Colors.white,
                        height: 59.h,
                        borderRadius: BorderRadius.circular(15.r),
                        width: MediaQuery.of(context).size.width,
                        onPressed: () {
                          // Load planning data and navigate to location selection
                          context.read<DatePlanningBloc>().add(
                            LoadDatePlanningDataEvent(
                              requestedUserId: matchedUser.id.toInt(),
                            ),
                          );

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => BlocProvider.value(
                                value: context.read<DatePlanningBloc>(),
                                child: ChooseLocationDateTimeScreen(
                                  matchedUser: matchedUser,
                                ),
                              ),
                            ),
                          );
                        },
                        child: Text(
                          "Plan a Date",
                          style: TextStyle(
                            fontSize: 16.sp,
                            color: kPinkyColor,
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
      ),
    );
  }

  Widget _buildUserImage({String? imageUrl, required String fallbackAsset}) {
    // If no image URL or empty, show empty icon
    if (imageUrl == null || imageUrl.isEmpty) {
      return Container(
        color: Colors.grey[200],
        child: Icon(Icons.person, size: 60.sp, color: Colors.grey[400]),
      );
    }

    // Try to show network image with fallback
    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        // On network error, show empty icon as well
        return Container(
          color: Colors.grey[200],
          child: Icon(Icons.person, size: 60.sp, color: Colors.grey[400]),
        );
      },
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          color: Colors.grey[200],
          child: Center(
            child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                        loadingProgress.expectedTotalBytes!
                  : null,
              color: kPinkyColor,
              strokeWidth: 2.w,
            ),
          ),
        );
      },
    );
  }
}
