// lib/features/feed/presentation/screens/onboarding_popup.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../services/session_manager.dart';
import '../../../auth/presentation/widgets/custom_btn.dart';

class OnboardingPopup extends StatefulWidget {
  const OnboardingPopup({super.key});

  @override
  State<OnboardingPopup> createState() => _OnboardingPopupState();
}

class _OnboardingPopupState extends State<OnboardingPopup> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<OnboardingPageContent> _pages = [
    OnboardingPageContent(
      bulletPoints: [
        'Everyday we specially pick and send you to profiles that best suit your criteria',
        'You pick anyone to request a date',
        'You choose a location, date and day that best suits you',
        'You pay and wait for a response',
        'It\'s that simple',
      ],
    ),
    OnboardingPageContent(
      bulletPoints: [
        'We would then schedule a date and location for both of you',
        'And you go for your date... Simple',
        'Note that you must be in your best behaviour cos your experience will be rated',
        'Low rating means lower date responses',
        'So get ready to have fun - No long and unnecessary task. Real dates with real people',
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.75,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Close button
            Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: EdgeInsets.all(12.w),
                child: GestureDetector(
                  onTap: () async {
                    await SessionManager.instance.markOnboardingPopupSeen();
                    if (context.mounted) {
                      Navigator.of(context).pop();
                    }
                  },
                  child: Container(
                    width: 32.w,
                    height: 32.h,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.close, size: 14.w, color: Colors.black87),
                  ),
                ),
              ),
            ),

            // Image
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Image.asset(
                'assets/png/lovers.png',
                height: 180.h,
                fit: BoxFit.contain,
              ),
            ),

            SizedBox(height: 20.h),

            // Page content
            Flexible(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  return _buildPageContent(_pages[index]);
                },
              ),
            ),

            SizedBox(height: 16.h),

            // Page indicator
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pages.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: EdgeInsets.symmetric(horizontal: 4.w),
                  width: _currentPage == index ? 24.w : 8.w,
                  height: 8.h,
                  decoration: BoxDecoration(
                    color: _currentPage == index
                        ? const Color(0xFFEC5873)
                        : Colors.grey[300],
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ),
            ),

            SizedBox(height: 20.h),

            // Get Started button
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: CustomButton(
                bgColor: const Color(0xFFEC5873),
                height: 56.h,
                borderRadius: BorderRadius.circular(15.r),
                width: double.infinity,
                onPressed: () async {
                  await SessionManager.instance.markOnboardingPopupSeen();
                  if (context.mounted) {
                    Navigator.of(context).pop();
                  }
                },
                child: Text(
                  'Get Started',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontFamily: 'Inter',
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),

            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }

  Widget _buildPageContent(OnboardingPageContent page) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 24.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: page.bulletPoints.map((point) {
          return Padding(
            padding: EdgeInsets.only(bottom: 16.h),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: EdgeInsets.only(top: 6.h, right: 12.w),
                  width: 8.w,
                  height: 8.h,
                  decoration: const BoxDecoration(
                    color: Color(0xFFEC5873),
                    shape: BoxShape.circle,
                  ),
                ),
                Expanded(
                  child: Text(
                    point,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontFamily: 'Inter',
                      color: Colors.black87,
                      height: 1.5,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}

class OnboardingPageContent {
  final List<String> bulletPoints;

  OnboardingPageContent({required this.bulletPoints});
}
