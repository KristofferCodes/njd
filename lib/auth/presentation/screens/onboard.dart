import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../services/session_manager.dart';
import '../../../utils/navigation_utils.dart';
import '../../../utils/theme.dart';
import 'get_started.dart';

class OnboardingScreen extends HookWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pageController = usePageController();
    final currentPage = useState(0);

    final onboardingData = [
      OnboardingData(
        image: 'assets/png/onboarding_1.png',
        title: 'Swipe to connect with anybody\nall around the world',
        subtitle:
            'Utilize a sophisticated algorithm that learns from user behavior and preferences to suggest more compatible matches.',
        backgroundColor: Colors.white,
        textColor: AppTheme.textDark,
        subtitleColor: AppTheme.textGrey,
      ),
      OnboardingData(
        image: 'assets/png/onboarding_2.png',
        title: 'Join any room to meet people with same interests as you',
        subtitle:
            'Rooms & forums within the app dedicated to specific relationship topics such as communication, trust-building and more.',
        backgroundColor: Colors.white,
        textColor: AppTheme.textDark,
        subtitleColor: AppTheme.textGrey,
      ),
      OnboardingData(
        image: 'assets/png/onboarding_3.png',
        title: 'Enjoy romantic and love podcast from love experts',
        subtitle:
            'Relationship experts, therapists, and influencers to produce high-quality video content addressing various aspects of dating',
        backgroundColor: Colors.white,
        textColor: AppTheme.textDark,
        subtitleColor: AppTheme.textGrey,
      ),
    ];

    return Scaffold(
      backgroundColor: onboardingData[currentPage.value].backgroundColor,
      body: PageView.builder(
        controller: pageController,
        onPageChanged: (index) => currentPage.value = index,
        itemCount: onboardingData.length,
        itemBuilder: (context, index) {
          return OnboardingPage(
            data: onboardingData[index],
            currentIndex: index,
            totalPages: onboardingData.length,
            onNext: () {
              if (index < onboardingData.length - 1) {
                pageController.nextPage(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );
              } else {
                _completeOnboarding(context);
                NavigationUtils.replaceWithSlide(
                  context,
                  const GetStartedScreen(),
                );
              }
            },
          );
        },
      ),
    );
  }
}

Future<void> _completeOnboarding(BuildContext context) async {
  await SessionManager.instance.completeOnboarding();
}

class OnboardingPage extends StatelessWidget {
  final OnboardingData data;
  final int currentIndex;
  final int totalPages;
  final VoidCallback onNext;

  const OnboardingPage({
    super.key,
    required this.data,
    required this.currentIndex,
    required this.totalPages,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          // Image section
          Container(
            height: 500.h,
            width: double.infinity,
            child: Stack(
              children: [
                Image.asset(
                  data.image,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey[200],
                      child: Center(
                        child: Icon(
                          Icons.image,
                          size: 80.sp,
                          color: Colors.grey,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          // Content section
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 40.h),

                  // Title
                  Text(
                    data.title,
                    textAlign: TextAlign.left,
                    style: TextStyle(
                      fontSize: 24.sp,
                      fontWeight: FontWeight.w700,
                      color: data.textColor,
                      height: 1.3,
                      letterSpacing: -0.5,
                    ),
                  ),

                  SizedBox(height: 16.h),

                  // Subtitle
                  Text(
                    data.subtitle,
                    textAlign: TextAlign.left,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w400,
                      color: data.subtitleColor,
                      height: 1.5,
                    ),
                  ),

                  const Spacer(),

                  // Bottom navigation
                  Container(
                    padding: EdgeInsets.only(bottom: 30.h),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Page indicators
                        Row(
                          children: List.generate(
                            totalPages,
                            (index) => Container(
                              width: currentIndex == index ? 40.w : 8.w,
                              height: 4.h,
                              margin: EdgeInsets.only(right: 8.w),
                              decoration: BoxDecoration(
                                color: currentIndex == index
                                    ? AppTheme.primaryColor
                                    : (data.backgroundColor == Colors.white
                                          ? Colors.grey[300]
                                          : Colors.white30),
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),

                        // Next button
                        GestureDetector(
                          onTap: onNext,
                          child: Container(
                            width: 50.w,
                            height: 50.h,
                            decoration: BoxDecoration(
                              color: AppTheme.primaryColor,
                              shape: BoxShape.rectangle,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Image.asset(
                                'assets/png/next_icon.png',
                                scale: 3,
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
        ],
      ),
    );
  }
}

// Custom clipper for curved bottom edge
class CurvedBottomClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.lineTo(0, size.height - 30);

    var controlPoint = Offset(size.width / 2, size.height);
    var endPoint = Offset(size.width, size.height - 30);

    path.quadraticBezierTo(
      controlPoint.dx,
      controlPoint.dy,
      endPoint.dx,
      endPoint.dy,
    );

    path.lineTo(size.width, 0);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}

class OnboardingData {
  final String image;
  final String title;
  final String subtitle;
  final Color backgroundColor;
  final Color textColor;
  final Color subtitleColor;

  OnboardingData({
    required this.image,
    required this.title,
    required this.subtitle,
    required this.backgroundColor,
    required this.textColor,
    required this.subtitleColor,
  });
}
