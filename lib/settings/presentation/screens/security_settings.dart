// lib/features/settings/presentation/screens/security_settings_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../auth/presentation/widgets/app_appbar.dart';

class SecuritySettingsScreen extends StatelessWidget {
  const SecuritySettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: OfWhichAppBar(titleText: 'Security settings'),
      body: ListView(
        children: [
          SizedBox(height: 16.h),

          // In-app notification
          _buildSectionHeader('In-app notification'),
          _buildDescriptionItem(
            'Manage your account\'s security and keep track of your personal information, including app that you have connected to your account.',
          ),

          SizedBox(height: 16.h),

          // Security
          _buildSectionHeader('Security'),
          Container(
            color: Colors.white,
            child: Column(
              children: [
                _buildMenuItem(
                  context,
                  'Security',
                  'Manage your account\'s security.',
                  () {
                    // Navigate to security details
                  },
                ),
                _buildDivider(),
                _buildMenuItem(
                  context,
                  'App and sessions',
                  'See information about connected apps and sessions for your account.',
                  () {
                    // Navigate to apps and sessions
                  },
                ),
                _buildDivider(),
                _buildMenuItem(
                  context,
                  'Connected accounts',
                  'Manage Google or Apple accounts connected to tinder to log in.',
                  () {
                    // Navigate to connected accounts
                  },
                ),
                _buildDivider(),
                _buildMenuItem(
                  context,
                  'Delegate',
                  'Manage shared accounts.',
                  () {
                    // Navigate to delegate
                  },
                ),
              ],
            ),
          ),

          SizedBox(height: 16.h),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Container(
      color: const Color(0xFFF5F5F5),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14.sp,
          fontFamily: 'Inter',
          color: Colors.black,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildDescriptionItem(String description) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: Text(
        description,
        style: TextStyle(
          fontSize: 12.sp,
          fontFamily: 'Inter',
          color: const Color(0xFF666666),
          fontWeight: FontWeight.w400,
          height: 1.4,
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontFamily: 'Inter',
                      color: Colors.black,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontFamily: 'Inter',
                      color: const Color(0xFF666666),
                      fontWeight: FontWeight.w400,
                      height: 1.3,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(width: 12.w),
            Icon(
              Icons.chevron_right,
              color: const Color(0xFF999999),
              size: 24.w,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: EdgeInsets.only(left: 16.w),
      child: const Divider(height: 1, thickness: 1, color: Color(0xFFE0E0E0)),
    );
  }
}
