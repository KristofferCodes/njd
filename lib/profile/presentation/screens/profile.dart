import 'package:flutter/material.dart';

// lib/features/profile/presentation/screens/profile_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:notjustdating/navigator/navigator_helper.dart';
import 'package:notjustdating/utils/color.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../navigator/routes.dart';
import '../bloc/profile_bloc.dart';

class Profile extends HookWidget {
  const Profile({super.key});

  @override
  Widget build(BuildContext context) {
    useEffect(() {
      // Fetch profile on screen load
      context.read<ProfileBloc>().add(FetchProfileEvent());
      return null;
    }, []);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'My Profile',
          style: TextStyle(
            fontSize: 18.sp,
            fontFamily: 'Inter',
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: false,
        automaticallyImplyLeading: false,
      ),
      body: BlocBuilder<ProfileBloc, ProfileState>(
        builder: (context, state) {
          if (state is ProfileLoadingState) {
            return const Center(
              child: CircularProgressIndicator(color: kSecondaryColor),
            );
          }

          if (state is ProfileErrorState) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Error loading profile',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontFamily: 'Inter',
                      color: Colors.black,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 10.h),
                  Text(
                    state.error,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontFamily: 'Inter',
                      color: Colors.grey,
                      fontWeight: FontWeight.w400,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 20.h),
                  ElevatedButton(
                    onPressed: () {
                      context.read<ProfileBloc>().add(FetchProfileEvent());
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is ProfileLoadedState) {
            final profile = state.profileData;

            return RefreshIndicator(
              onRefresh: () async {
                context.read<ProfileBloc>().add(RefreshProfileEvent());
                // Wait for the state to update
                await Future.delayed(const Duration(seconds: 1));
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    // Profile Header
                    Container(
                      width: double.infinity,
                      color: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 30.h),
                      child: Column(
                        children: [
                          // Profile Image with Edit Icon
                          Stack(
                            children: [
                              Container(
                                width: 120.w,
                                height: 120.w,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFF7C5CCC),
                                  image: profile.photo != null
                                      ? DecorationImage(
                                          image: NetworkImage(profile.photo!),
                                          fit: BoxFit.cover,
                                        )
                                      : const DecorationImage(
                                          image: AssetImage(
                                            'assets/png/user_image.png',
                                          ),
                                          fit: BoxFit.cover,
                                        ),
                                ),
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: GestureDetector(
                                  onTap: () {
                                    // Navigate to edit profile
                                    debugPrint("Edit profile tapped");
                                  },
                                  child: Container(
                                    width: 36.w,
                                    height: 36.w,
                                    // decoration: BoxDecoration(
                                    //   color: const Color(0xFFFF6B9D),
                                    //   shape: BoxShape.circle,
                                    //   border: Border.all(
                                    //     color: Colors.white,
                                    //     width: 2,
                                    //   ),
                                    // ),
                                    child: Image.asset(
                                      'assets/png/edit.png',
                                      //color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: 16.h),

                          // Name
                          Text(
                            profile.fullName,
                            style: TextStyle(
                              fontSize: 24.sp,
                              fontFamily: 'Inter',
                              color: Colors.black,
                              fontWeight: FontWeight.w700,
                            ),
                          ),

                          SizedBox(height: 8.h),

                          // Profile Completeness
                          Container(
                            margin: EdgeInsets.symmetric(horizontal: 90.w),
                            child: Column(
                              children: [
                                // Progress Bar
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: LinearProgressIndicator(
                                    value:
                                        profile.profileCompleteness.percentage /
                                        100,
                                    backgroundColor: const Color(0xFFE0E0E0),
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                          Color(0xFFFF6B9D),
                                        ),
                                    minHeight: 6.h,
                                  ),
                                ),
                                SizedBox(height: 6.h),
                                // Percentage Text
                                Text(
                                  '${profile.profileCompleteness.percentage}% complete your profile',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontFamily: 'Inter',
                                    color: const Color(0xFFFF6B9D),
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 16.h),

                    // Menu Items
                    Container(
                      color: Colors.white,
                      child: Column(
                        children: [
                          _buildMenuItem(
                            context: context,
                            icon: 'assets/png/your_profile.png',
                            title: 'Your Profile',
                            onTap: () {
                              context.navigateTo(Routes.personalInfo);
                              // Navigate to detailed profile
                            },
                          ),
                          // _buildDivider(),
                          // _buildMenuItem(
                          //   context: context,
                          //   icon: 'assets/png/payment_methods.png',
                          //   title: 'Payment Methods',
                          //   onTap: () {
                          //     debugPrint("Payment Methods tapped");
                          //     // Navigate to payment methods
                          //   },
                          // ),
                          _buildDivider(),
                          _buildMenuItem(
                            context: context,
                            icon: 'assets/png/invite_friends.png',
                            title: 'Invite Friends',
                            onTap: () {
                              context.navigateTo(Routes.inviteFriends);
                            },
                          ),
                          _buildDivider(),
                          _buildMenuItem(
                            context: context,
                            icon: 'assets/png/privacy_policy.png',
                            title: 'Privacy Policy',
                            onTap: () async {
                              final Uri url = Uri.parse(
                                'https://notjustdating.com/privacypolicy',
                              );
                              if (await canLaunchUrl(url)) {
                                await launchUrl(
                                  url,
                                  mode: LaunchMode.externalApplication,
                                );
                              } else {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Could not open privacy policy',
                                      ),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                }
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildMenuItem({
    required BuildContext context,
    required String icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
        child: Row(
          children: [
            Image.asset(icon, width: 20.w, height: 20.w),
            SizedBox(width: 16.w),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontFamily: 'Inter',
                  color: Colors.black,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            //Icon(Icons.chevron_right, color: Colors.grey, size: 24.w),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: EdgeInsets.only(left: 60.w),
      child: const Divider(
        height: 1,
        thickness: 1,
        color: Color.fromARGB(83, 224, 224, 224),
      ),
    );
  }
}
