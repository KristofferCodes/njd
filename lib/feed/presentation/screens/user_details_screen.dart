// lib/features/feed/presentation/screens/user_details_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:notjustdating/navigator/navigator_helper.dart';
import 'package:notjustdating/utils/theme.dart';

import '../../../auth/presentation/widgets/custom_btn.dart';
import '../../../date_planning/presentation/screens/plan_a_date_screen.dart';
import '../../data/models/feed_models.dart';

class UserDetailsScreen extends HookWidget {
  final FeedUser user;

  const UserDetailsScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final pageController = usePageController();
    final currentImageIndex = useState(0);

    // Create a list of images - use photo if available, otherwise show placeholder
    final images = <String>[];
    if (user.photo != null && user.photo!.isNotEmpty) {
      images.add(user.photo!);
    }

    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: _buildActionButtons(context),
      body: CustomScrollView(
        slivers: [
          // Sliver App Bar with stretching image
          SliverAppBar(
            expandedHeight: 400.h,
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
                images,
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 20.h),

                  // Name and Age
                  _buildNameAndAge(),

                  SizedBox(height: 8.h),

                  _buildLastSeen(),

                  SizedBox(height: 8.h),

                  Divider(color: Colors.grey.withOpacity(.3)),

                  SizedBox(height: 8.h),

                  // Bio
                  if (user.bio != null && user.bio!.isNotEmpty) _buildBio(),

                  SizedBox(height: 16.h),

                  // Location
                  //_buildLocation(),

                  //SizedBox(height: 16.h),

                  // Basic Information
                  Divider(color: Colors.grey.withOpacity(.3)),
                  SizedBox(height: 16.h),

                  // Interests Section
                  if (user.interests != null && user.interests!.isNotEmpty)
                    _buildInterestsSection(),

                  SizedBox(height: 16.h),
                  Divider(color: Colors.grey.withOpacity(.3)),
                  SizedBox(height: 8.h),
                  Column(
                    children: [
                      Row(
                        // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Image.asset(
                                'assets/png/job.png',
                                height: 20,
                                width: 20,
                              ),
                              SizedBox(width: 7),
                              Text(
                                'Job',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontFamily: 'Inter',
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(width: 30),
                          Text(
                            user.jobTitle ?? '',
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 20),
                      Row(
                        // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Image.asset(
                                'assets/png/location.png',
                                height: 20,
                                width: 20,
                              ),
                              SizedBox(width: 7),
                              Text(
                                'Living',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontFamily: 'Inter',
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(width: 30),
                          Text(
                            user.address.address ?? '',
                            style: TextStyle(
                              fontSize: 16,
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  Divider(color: Colors.grey.withOpacity(.3)),
                  SizedBox(height: 16.h),
                  _buildBasicInformation(),

                  SizedBox(height: 20.h),

                  // About Section
                  _buildAboutSection(),

                  // Action Buttons
                  SizedBox(height: 30.h),

                  _buildReportButtons(context),

                  SizedBox(height: 30.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageGallerys(
    List<String> images,
    PageController pageController,
    ValueNotifier<int> currentImageIndex,
  ) {
    if (images.isEmpty) {
      // Show placeholder if no images
      return Container(
        color: Colors.grey[200],
        child: Center(
          child: Icon(Icons.person, size: 100.sp, color: Colors.grey[400]),
        ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: pageController,
          onPageChanged: (index) {
            currentImageIndex.value = index;
          },
          itemCount: images.length,
          itemBuilder: (context, index) {
            return Hero(
              tag: 'user_photo_${user.id}',
              child: Image.network(
                images[index],
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.grey[200],
                    child: Icon(
                      Icons.person,
                      size: 100.sp,
                      color: Colors.grey[400],
                    ),
                  );
                },
              ),
            );
          },
        ),

        // Image indicators
        if (images.length > 1)
          Positioned(
            top: 20.h,
            left: 20.w,
            right: 20.w,
            child: Row(
              children: List.generate(images.length, (index) {
                return Expanded(
                  child: Container(
                    height: 4.h,
                    margin: EdgeInsets.symmetric(horizontal: 2.w),
                    decoration: BoxDecoration(
                      color: currentImageIndex.value == index
                          ? Colors.white
                          : Colors.white.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                );
              }),
            ),
          ),
      ],
    );
  }

  Widget _buildNameAndAge() {
    return Row(
      children: [
        Text(
          user.fullName ?? 'Unknown',
          style: TextStyle(
            fontSize: 28.sp,
            fontFamily: 'Inter',
            color: Colors.black,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          ' • ',
          style: TextStyle(
            color: Color(0xff7d7d7d),
            fontSize: 28.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          '${user.age}',
          style: TextStyle(
            color: Colors.black,
            fontSize: 28.sp,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          '/yrs',
          style: TextStyle(
            color: Color(0xff7d7d7d),
            fontSize: 24.sp,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildLastSeen() {
    return Row(
      children: [
        Text(
          'From ',
          style: TextStyle(
            color: Color(0xff7d7d7d),
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          '${user.address.address}',
          style: TextStyle(
            fontSize: 16.sp,
            fontFamily: 'Inter',
            color: Colors.black,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          ' • ',
          style: TextStyle(
            color: Color(0xff7d7d7d),
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          'Last seen recently',
          style: TextStyle(
            color: Color(0xff7d7d7d),
            fontSize: 13.sp,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w500,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildBio() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'About Me',
          style: TextStyle(
            fontSize: 18.sp,
            fontFamily: 'Inter',
            color: Colors.black,
            fontWeight: FontWeight.w600,
            height: 1.4,
          ),
        ),
        SizedBox(height: 10),
        Text(
          user.bio!,
          style: TextStyle(
            fontSize: 16.sp,
            fontFamily: 'Inter',
            color: Colors.black,
            fontWeight: FontWeight.w500,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _buildLocation() {
    return Row(
      children: [
        Icon(Icons.location_on_outlined, size: 18.sp, color: Colors.grey[600]),
        SizedBox(width: 4.w),
        Text(
          user.address.address ?? 'Location not specified',
          style: TextStyle(
            fontSize: 14.sp,
            fontFamily: 'Inter',
            color: Colors.grey[600],
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget _buildBasicInformation() {
    // Prepare list of information items
    final List<Map<String, String>> infoItems = [];

    if (user.height > 0) {
      infoItems.add({'label': 'Height', 'value': '${user.height} cm'});
    }

    if (user.weight != null && user.weight! > 0) {
      infoItems.add({'label': 'Weight', 'value': '${user.weight}kg'});
    }

    // if (user.bodyType != null) {
    //   infoItems.add({
    //     'label': 'Body Type',
    //     'value': _capitalizeFirst(user.bodyType!),
    //   });
    // }

    // if (user.zodiacSign != null) {
    //   infoItems.add({
    //     'label': 'Sign',
    //     'value': _capitalizeFirst(user.zodiacSign!),
    //   });
    // }

    if (user.smokes != null) {
      infoItems.add({
        'label': 'Smoke',
        'value': _capitalizeFirst(user.smokes!),
      });
    }

    if (user.drinks != null) {
      infoItems.add({
        'label': 'Alcohol',
        'value': _capitalizeFirst(user.drinks!),
      });
    }

    infoItems.add({
      'label': 'Education',
      'value': _getEducationDisplay(user.educationLevel),
    });

    if (user.interests != null && user.interests!.isNotEmpty) {
      infoItems.add({'label': 'Hobbies', 'value': user.interests!.first});
    }

    if (user.sexualOrientation != null) {
      infoItems.add({
        'label': 'Sexual Orientation',
        'value': _capitalizeFirst(user.sexualOrientation!),
      });
    }

    if (user.religion != null) {
      infoItems.add({
        'label': 'Religion',
        'value': _capitalizeFirst(user.religion!),
      });
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Basic Informations',
          style: TextStyle(
            fontSize: 20.sp,
            fontFamily: 'Inter',
            color: Colors.black,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 16.h),

        // Grid layout with 2 columns
        Wrap(
          spacing: 12.w,
          runSpacing: 12.h,
          children: infoItems.map((item) {
            return _buildInfoCard(item['label']!, item['value']!);
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildInfoCard(String label, String value) {
    return Container(
      width:
          (1.sw - 40.w - 12.w) /
          2, // Half screen width minus padding and spacing
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14.sp,
              fontFamily: 'Inter',
              color: Colors.grey[600],
              fontWeight: FontWeight.w400,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            value,
            style: TextStyle(
              fontSize: 16.sp,
              fontFamily: 'Inter',
              color: Colors.black,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100.w,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14.sp,
                fontFamily: 'Inter',
                color: Colors.grey[600],
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          SizedBox(width: 20.w),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14.sp,
                fontFamily: 'Inter',
                color: Colors.black,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInterestsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'My hobbies & interests',
          style: TextStyle(
            fontSize: 18.sp,
            fontFamily: 'Inter',
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 12.h),
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: user.interests!.map((interest) {
            return _buildInterestChip(interest);
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildInterestChip(String interest) {
    final Map<String, String> interestImages = {
      'cars': 'cars.png',
      'car': 'cars.png',
      'swimming': 'swimming.png',
      'swim': 'swimming.png',
      'books': 'books.png',
      'book': 'books.png',
      'reading': 'books.png',
      'food': 'food_and_drinks.png',
      'drinks': 'food_and_drinks.png',
      'food and drinks': 'food_and_drinks.png',
      'health': 'health.png',
      'healthy': 'health.png',
      'travel': 'travel.png',
      'traveling': 'travel.png',
      'road trip': 'road_trip.png',
      'roadtrip': 'road_trip.png',
      'sport': 'sport.png',
      'sports': 'sport.png',
      'gym': 'gym.png',
      'fitness': 'gym.png',
      'healthy eating': 'healthy_eating.png',
      'vacation': 'vacation.png',
      'holiday': 'vacation.png',
      'games': 'games.png',
      'gaming': 'games.png',
      'video games': 'games.png',
    };

    final imageName = interestImages[interest.toLowerCase()] ?? 'games.png';

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(48.r),
        //border: Border.all(color: AppTheme.primaryColor.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            'assets/png/$imageName',
            width: 28.w,
            height: 28.h,
            errorBuilder: (context, error, stackTrace) {
              return Icon(
                Icons.interests,
                size: 28.sp,
                color: AppTheme.primaryColor,
              );
            },
          ),
          SizedBox(width: 8.w),
          Text(
            interest,
            style: TextStyle(
              fontSize: 14.sp,
              fontFamily: 'Inter',
              color: AppTheme.primaryColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutSection() {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(15.r),
      ),
      child: Column(
        children: [
          Text(
            '"Some people look for a beautiful place. Others make a place beautiful."',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16.sp,
              fontFamily: 'Inter',
              color: Colors.black,
              fontWeight: FontWeight.w400,
              fontStyle: FontStyle.italic,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 12.0, right: 12.0, bottom: 60),
      child: Row(
        children: [
          Expanded(
            child: CustomButton(
              bgColor: Colors.grey[100]!,
              height: 59.h,
              borderRadius: BorderRadius.circular(15.r),
              onPressed: () {
                // Just pop back - not interested
                Navigator.of(context).pop();
              },
              child: Text(
                "Not interested",
                style: TextStyle(
                  fontSize: 16.sp,
                  color: Colors.black,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ),
          SizedBox(width: 16.w),
          Expanded(
            child: CustomButton(
              bgColor: AppTheme.primaryColor,
              height: 59.h,
              borderRadius: BorderRadius.circular(15.r),
              onPressed: () {
                // Pop this screen first
                Navigator.of(context).pop();

                // Then navigate to plan a date
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        PlanADateIntroScreen(matchedUser: user),
                  ),
                );
              },
              child: Text(
                "I'll go for a drink",
                style: TextStyle(
                  fontSize: 16.sp,
                  color: Colors.white,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageGallery(
    List<String> images,
    PageController pageController,
    ValueNotifier<int> currentImageIndex,
  ) {
    if (images.isEmpty) {
      // Show placeholder if no images
      return Container(
        color: Colors.grey[200],
        child: Center(
          child: Icon(Icons.person, size: 100.sp, color: Colors.grey[400]),
        ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: pageController,
          onPageChanged: (index) {
            currentImageIndex.value = index;
          },
          itemCount: images.length,
          itemBuilder: (context, index) {
            return Hero(
              tag: 'user_photo_${user.id}_$index', // Make tag unique per image
              child: Image.network(
                images[index],
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: Colors.grey[200],
                    child: Icon(
                      Icons.person,
                      size: 100.sp,
                      color: Colors.grey[400],
                    ),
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
                        color: const Color(0xFFEC5873),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),

        // Image indicators
        if (images.length > 1)
          Positioned(
            top: 20.h,
            left: 20.w,
            right: 20.w,
            child: Row(
              children: List.generate(images.length, (index) {
                return Expanded(
                  child: Container(
                    height: 4.h,
                    margin: EdgeInsets.symmetric(horizontal: 2.w),
                    decoration: BoxDecoration(
                      color: currentImageIndex.value == index
                          ? Colors.white
                          : Colors.white.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(2.r),
                    ),
                  ),
                );
              }),
            ),
          ),
      ],
    );
  }

  // Add this new section to display gallery grid after the bio section
  Widget _buildGallerySection() {
    if (user.allImages.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'My Gallery',
          style: TextStyle(
            fontSize: 20.sp,
            fontFamily: 'Inter',
            color: Colors.black,
            fontWeight: FontWeight.w700,
          ),
        ),
        SizedBox(height: 16.h),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 8.w,
            mainAxisSpacing: 8.h,
            childAspectRatio: 1,
          ),
          itemCount: user.allImages.length,
          itemBuilder: (context, index) {
            return GestureDetector(
              onTap: () {
                // Optional: Show full image viewer
                showDialog(
                  context: context,
                  builder: (context) => Dialog(
                    backgroundColor: Colors.transparent,
                    child: Stack(
                      children: [
                        Center(
                          child: InteractiveViewer(
                            child: Image.network(
                              user.allImages[index],
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                        Positioned(
                          top: 40.h,
                          right: 20.w,
                          child: IconButton(
                            icon: const Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 30,
                            ),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: Image.network(
                  user.allImages[index],
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: Colors.grey[300],
                      child: Icon(
                        Icons.image_not_supported,
                        color: Colors.grey[600],
                      ),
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
                          strokeWidth: 2,
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildReportButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: CustomButton(
            bgColor: Colors.grey[100]!,
            height: 59.h,
            borderRadius: BorderRadius.circular(15.r),
            onPressed: () {
              context.goBack();
            },
            child: Text(
              "Report this profile",
              style: TextStyle(
                fontSize: 16.sp,
                color: Colors.black,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showMatchDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.favorite, color: AppTheme.primaryColor, size: 60.sp),
              SizedBox(height: 16.h),
              Text(
                'It\'s a Match!',
                style: TextStyle(
                  fontSize: 24.sp,
                  fontFamily: 'Inter',
                  color: Colors.black,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'You and ${user.fullName ?? 'this person'} liked each other',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontFamily: 'Inter',
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w400,
                ),
              ),
              SizedBox(height: 20.h),
              CustomButton(
                bgColor: AppTheme.primaryColor,
                height: 50.h,
                borderRadius: BorderRadius.circular(15.r),
                width: double.infinity,
                onPressed: () {
                  Navigator.of(context).pop();
                  context.goBack();
                },
                child: Text(
                  "Continue",
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: Colors.white,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _getEducationDisplay(String education) {
    switch (education.toLowerCase()) {
      case 'high school':
        return 'High School';
      case 'undergraduate':
        return 'Undergraduate';
      case 'graduate school':
        return 'Graduate School';
      case 'phd':
        return 'PhD';
      default:
        return _capitalizeFirst(education);
    }
  }

  String _capitalizeFirst(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }
}
