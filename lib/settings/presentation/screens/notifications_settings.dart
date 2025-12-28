// lib/features/settings/presentation/screens/notification_settings_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../auth/presentation/widgets/app_appbar.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  bool likes = true;
  bool profileViews = true;
  bool reports = true;
  bool directMessages = true;
  bool directMessagePreviews = true;
  bool peopleYouMayKnow = true;
  bool customizedUpdates = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: OfWhichAppBar(titleText: 'Notification settings'),
      body: ListView(
        children: [
          SizedBox(height: 16.h),

          // In-app notification
          _buildSectionHeader('In-app notification'),
          _buildTextItem(
            'Push notification schedule',
            'Set a schedule to turn off push notification',
          ),

          SizedBox(height: 16.h),

          // Interaction
          _buildSectionHeader('Interaction'),
          Container(
            color: Colors.white,
            child: Column(
              children: [
                _buildToggleItem('Likes', likes, (value) {
                  setState(() => likes = value);
                }),
                _buildDivider(),
                _buildToggleItem('Profile views', profileViews, (value) {
                  setState(() => profileViews = value);
                }),
                _buildDivider(),
                _buildToggleItem('Reports', reports, (value) {
                  setState(() => reports = value);
                }),
              ],
            ),
          ),

          SizedBox(height: 16.h),

          // Messages
          _buildSectionHeader('Messages'),
          Container(
            color: Colors.white,
            child: Column(
              children: [
                _buildToggleItem('Direct messages', directMessages, (value) {
                  setState(() => directMessages = value);
                }),
                _buildDivider(),
                _buildToggleItem(
                  'Direct manages previews',
                  directMessagePreviews,
                  (value) {
                    setState(() => directMessagePreviews = value);
                  },
                ),
              ],
            ),
          ),

          SizedBox(height: 16.h),

          // Others
          _buildSectionHeader('Others'),
          Container(
            color: Colors.white,
            child: Column(
              children: [
                _buildToggleItem(
                  'People you may know',
                  peopleYouMayKnow,
                  (value) {
                    setState(() => peopleYouMayKnow = value);
                  },
                  subtitle:
                      'There are personalized notifications shaped by your engagement on this App and mostly',
                ),
                _buildDivider(),
                _buildToggleItem(
                  'Customized update and more',
                  customizedUpdates,
                  (value) {
                    setState(() => customizedUpdates = value);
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

  Widget _buildTextItem(String title, String subtitle) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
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
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildToggleItem(
    String title,
    bool value,
    ValueChanged<bool> onChanged, {
    String? subtitle,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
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
                if (subtitle != null) ...[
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
              ],
            ),
          ),
          SizedBox(width: 12.w),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFFFF6B9D),
            activeTrackColor: const Color(0xFFFF6B9D).withOpacity(0.5),
          ),
        ],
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
