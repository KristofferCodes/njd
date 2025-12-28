// lib/features/feed/presentation/screens/user_details_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:notjustdating/navigator/navigator_helper.dart';
import 'package:notjustdating/utils/color.dart';
import 'package:notjustdating/utils/theme.dart';

import '../../../auth/presentation/widgets/custom_btn.dart';
import '../../../date_planning/presentation/screens/plan_a_date_screen.dart';

class InviteFriends extends HookWidget {
  const InviteFriends({super.key});

  @override
  Widget build(BuildContext context) {
    final pageController = usePageController();
    final currentImageIndex = useState(0);

    return Scaffold(
      backgroundColor: Colors.white,
      //bottomNavigationBar: _buildActionButtons(context),
      body: CustomScrollView(
        slivers: [
          // Sliver App Bar with stretching image
          SliverAppBar(
            expandedHeight: 500.h,
            pinned: false,
            stretch: true,
            backgroundColor: Colors.white,
            leading: Padding(
              padding: EdgeInsets.all(8.w),
              child: CircleAvatar(
                backgroundColor: Colors.black.withOpacity(0.15),
                child: IconButton(
                  icon: Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: 20.sp,
                  ),
                  onPressed: () => context.goBack(),
                  padding: EdgeInsets.zero,
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [
                StretchMode.zoomBackground,
                StretchMode.blurBackground,
              ],
              background: _buildImageGallery(
                'assets/png/invite_friends_bg.png',
                pageController,
                currentImageIndex,
              ),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(height: 10),
                  Text(
                    'Refer a friend and earn credit',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    'Earn credits when you refer a friend to join and start using Not just dating mobile application.',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 20),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      color: Color.fromARGB(166, 231, 231, 231),
                      border: BoxBorder.all(
                        color: Color.fromARGB(255, 230, 230, 230),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        children: [
                          Image.asset(
                            'assets/png/copy.png',
                            width: 20,
                            height: 20,
                          ),
                          SizedBox(width: 10),
                          Text(
                            'notjustdating.com/xyzznweheh',
                            style: TextStyle(fontSize: 16),
                          ),
                        ],
                      ),
                    ),
                  ),
                  CustomButton(
                    bgColor: AppTheme.primaryColor,
                    height: 59.h,
                    borderRadius: BorderRadius.circular(15.r),
                    onPressed: () {},
                    child: Text(
                      "Share your link",
                      style: TextStyle(
                        fontSize: 16.sp,
                        color: Colors.white,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Terms and conditions',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageGallery(
    String images,
    PageController pageController,
    ValueNotifier<int> currentImageIndex,
  ) {
    return Container(
      height: 550.h,
      decoration: BoxDecoration(
        image: DecorationImage(image: AssetImage(images), fit: BoxFit.cover),
      ),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          decoration: BoxDecoration(
            //color: kPinkyColor,
            gradient: const LinearGradient(
              colors: [Color(0xFFEC5873), Color(0xff475BD8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(25),
              topRight: Radius.circular(25),
            ),
          ),
          height: 61,
          width: double.infinity,
          child: Center(
            child: Text(
              'Refer a friend and earn credit',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w400,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
