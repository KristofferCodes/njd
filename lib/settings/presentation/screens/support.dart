// lib/features/support/presentation/screens/support_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../auth/presentation/widgets/app_appbar.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool isCustomerServiceExpanded = false;
  bool isWhatsappExpanded = false;
  bool isWebsiteExpanded = false;
  bool isFacebookExpanded = false;
  bool isXExpanded = false;
  bool isInstagramExpanded = false;

  final List<Map<String, String>> faqs = [
    {'question': 'Is the dating app safe to use?', 'category': 'General'},
    {
      'question': 'How do I create an appealing profile?',
      'category': 'General',
    },
    {'question': 'Is there a messaging feature?', 'category': 'Services'},
    {
      'question': 'How can I ensure I\'m talking to real people?',
      'category': 'General',
    },
    {
      'question': 'Are there any privacy settings available?',
      'category': 'Account',
    },
    {
      'question': 'What if I encounter inappropriate behavior or harassment?',
      'category': 'General',
    },
    {
      'question':
          'How can I ensure I\'m safety when meeting someone in person?',
      'category': 'General',
    },
    {
      'question': 'Can I delete my account if no longer wish to use the app?',
      'category': 'Account',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: OfWhichAppBar(titleText: 'Support'),
      body: Column(
        children: [
          // Search Bar
          Container(
            color: Colors.white,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF5F5F5),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'search',
                  hintStyle: TextStyle(
                    fontSize: 14.sp,
                    fontFamily: 'Inter',
                    color: const Color(0xFF999999),
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Color(0xFF999999),
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 12.h),
                ),
              ),
            ),
          ),

          // Tabs
          Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabController,
              indicatorColor: const Color(0xFFFF6B9D),
              labelColor: const Color(0xFFFF6B9D),
              unselectedLabelColor: const Color(0xFF999999),
              labelStyle: TextStyle(
                fontSize: 14.sp,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w600,
              ),
              tabs: const [
                Tab(text: 'FAQs'),
                Tab(text: 'Contact Us'),
              ],
            ),
          ),

          // Tab Views
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [_buildFAQsTab(), _buildContactUsTab()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFAQsTab() {
    // Group FAQs by first letter for easier navigation
    return ListView.builder(
      padding: EdgeInsets.symmetric(vertical: 16.h),
      itemCount: faqs.length,
      itemBuilder: (context, index) {
        return Container(
          margin: EdgeInsets.only(bottom: 1.h),
          color: Colors.white,
          child: ListTile(
            title: Text(
              faqs[index]['question']!,
              style: TextStyle(
                fontSize: 14.sp,
                fontFamily: 'Inter',
                color: Colors.black,
                fontWeight: FontWeight.w400,
              ),
            ),
            onTap: () {
              // Navigate to FAQ detail
            },
          ),
        );
      },
    );
  }

  Widget _buildContactUsTab() {
    return ListView(
      padding: EdgeInsets.symmetric(vertical: 16.h),
      children: [
        // Category Chips
        Container(
          color: Colors.white,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              _buildCategoryChip('Services', true),
              _buildCategoryChip('General', false),
              _buildCategoryChip('Account', false),
              _buildCategoryChip('Payment', false),
            ],
          ),
        ),

        SizedBox(height: 16.h),

        // Customer Services
        _buildExpandableSection(
          'Customer Services',
          isCustomerServiceExpanded,
          () {
            setState(
              () => isCustomerServiceExpanded = !isCustomerServiceExpanded,
            );
          },
          Icons.headset_mic,
        ),

        // Whatsapp
        _buildExpandableSection(
          'Whatsapp',
          isWhatsappExpanded,
          () {
            setState(() => isWhatsappExpanded = !isWhatsappExpanded);
          },
          Icons.phone,
          subtitle: '+234 (70) 6742 1332',
        ),

        // Website
        _buildExpandableSection('Website', isWebsiteExpanded, () {
          setState(() => isWebsiteExpanded = !isWebsiteExpanded);
        }, Icons.language),

        // Facebook
        _buildExpandableSection('Facebook', isFacebookExpanded, () {
          setState(() => isFacebookExpanded = !isFacebookExpanded);
        }, Icons.facebook),

        // X (Twitter)
        _buildExpandableSection('X', isXExpanded, () {
          setState(() => isXExpanded = !isXExpanded);
        }, Icons.close),

        // Instagram
        _buildExpandableSection('Instagram', isInstagramExpanded, () {
          setState(() => isInstagramExpanded = !isInstagramExpanded);
        }, Icons.camera_alt),
      ],
    );
  }

  Widget _buildCategoryChip(String label, bool isSelected) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFFFF6B9D) : Colors.transparent,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(
          color: isSelected ? const Color(0xFFFF6B9D) : const Color(0xFFE0E0E0),
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12.sp,
          fontFamily: 'Inter',
          color: isSelected ? Colors.white : const Color(0xFF666666),
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildExpandableSection(
    String title,
    bool isExpanded,
    VoidCallback onTap,
    IconData icon, {
    String? subtitle,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 1.h),
      color: Colors.white,
      child: Column(
        children: [
          InkWell(
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
              child: Row(
                children: [
                  Container(
                    width: 40.w,
                    height: 40.w,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF6B9D),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Icon(icon, color: Colors.white, size: 20.w),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontFamily: 'Inter',
                        color: Colors.black,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: const Color(0xFF999999),
                    size: 24.w,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded && subtitle != null)
            Padding(
              padding: EdgeInsets.only(left: 68.w, right: 16.w, bottom: 16.h),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontFamily: 'Inter',
                    color: const Color(0xFF666666),
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
