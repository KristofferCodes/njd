import 'package:flutter/material.dart';

// lib/features/settings/presentation/screens/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:notjustdating/navigator/navigator_helper.dart';

import '../../../navigator/navigator_service.dart';
import '../../../navigator/routes.dart';
import '../../../services/session_manager.dart';

class Settings extends HookWidget {
  const Settings({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        // leading: IconButton(
        //   icon: const Icon(Icons.arrow_back, color: Colors.black),
        //   onPressed: () => Navigator.of(context).pop(),
        // ),
        title: Text(
          'Settings',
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
      body: Container(
        color: Colors.white,
        child: Column(
          children: [
            SizedBox(height: 16.h),
            _buildMenuItem(
              context: context,
              icon: 'assets/png/your_profile.png',
              title: 'Personal Information',
              onTap: () {
                context.navigateTo(Routes.personalInfo);
              },
            ),
            _buildDivider(),
            _buildMenuItem(
              context: context,
              icon: 'assets/png/notification_settings.png',
              title: 'Notification settings',
              onTap: () {
                context.navigateTo(Routes.notificationSettings);
              },
            ),
            _buildDivider(),
            _buildMenuItem(
              context: context,
              icon: 'assets/png/security_settings.png',
              title: 'Security settings',
              onTap: () {
                context.navigateTo(Routes.securitySettings);
              },
            ),
            _buildDivider(),
            _buildMenuItem(
              context: context,
              icon: 'assets/png/support.png',
              title: 'Support',
              onTap: () {
                context.navigateTo(Routes.support);
              },
            ),
            _buildDivider(),
            _buildMenuItem(
              context: context,
              icon: 'assets/png/invite_friend.png',
              title: 'Invite Friends',
              onTap: () {
                context.navigateTo(Routes.inviteFriends);
              },
            ),
            _buildDivider(),
            _buildMenuItem(
              context: context,
              icon: 'assets/png/log_out.png',
              title: 'Log Out',
              onTap: () {
                debugPrint("Log Out tapped");
                // TODO: Implement logout functionality
                _showLogoutDialog(context);
              },
            ),
            _buildDivider(),
            _buildMenuItem(
              context: context,
              icon: 'assets/png/delete_account.png',
              title: 'Delete Account',
              onTap: () {
                context.navigateTo(Routes.deleteAccount);
              },
            ),
          ],
        ),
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
        color: Color.fromARGB(107, 224, 224, 224),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              NavigationService.navigateAndClearAll(Routes.login);
              await SessionManager.instance.logout();
            },
            child: const Text('Log Out'),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Text(
          'Are you sure you want to delete your account? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              // TODO: Implement delete account logic
              Navigator.of(context).pop();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
