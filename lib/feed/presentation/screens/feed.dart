// lib/features/feed/presentation/screens/feed_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:notjustdating/feed/presentation/screens/plan_a_date.dart';
import 'package:notjustdating/navigator/navigator_helper.dart';

import '../../../date_planning/presentation/screens/plan_a_date_screen.dart';
import '../../../navigator/routes.dart';
import '../../../services/session_manager.dart';
import '../../data/models/feed_models.dart';
import '../bloc/feed_bloc.dart';
import 'filter_screen.dart';
import 'user_details_screen.dart';
import 'onboarding_popup.dart';

class Feed extends HookWidget {
  const Feed({super.key});

  @override
  Widget build(BuildContext context) {
    final cardSwiperController = useMemoized(() => CardSwiperController());

    useEffect(() {
      // Check if we should show onboarding popup
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final shouldShow = await SessionManager.instance
            .shouldShowOnboardingPopup();
        if (shouldShow && context.mounted) {
          showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => const OnboardingPopup(),
          );
        }
      });

      // Load cached filter and feed data
      context.read<FeedBloc>().add(const LoadCachedFilterEvent());
      Future.delayed(const Duration(milliseconds: 300), () {
        if (context.mounted) {
          context.read<FeedBloc>().add(const LoadFeedEvent());
        }
      });
      return null;
    }, []);

    return Scaffold(
      body: SafeArea(
        child: BlocConsumer<FeedBloc, FeedState>(
          listener: (context, state) {
            if (state is FeedError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          builder: (context, state) {
            return Stack(
              children: [
                Container(
                  height: MediaQuery.sizeOf(context).height * .6,
                  decoration: const BoxDecoration(
                    color: Color(0xffEC5873),
                    image: DecorationImage(
                      image: AssetImage('assets/png/pattern.png'),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Column(
                  children: [
                    _buildTopHeader(context),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: _buildMainContent(
                          state,
                          context,
                          cardSwiperController,
                        ),
                      ),
                    ),
                    SizedBox(height: 10.h),
                    if (state is FeedLoaded)
                      _buildPageIndicator(
                        state.currentIndex,
                        state.users.length,
                      ),
                    SizedBox(height: 10.h),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildTopHeader(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          InkWell(
            onTap: () {
              context.navigateTo(Routes.wallet);
            },
            child: Container(
              width: 56.w,
              height: 56.h,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Image.asset(
                  'assets/png/wallet.png',
                  width: 24.w,
                  height: 24.h,
                ),
              ),
            ),
          ),
          Row(
            children: [
              _buildTopIcon(
                'assets/png/settings_feed.png',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BlocProvider.value(
                        value: context.read<FeedBloc>(),
                        child: const FilterScreen(),
                      ),
                    ),
                  );
                },
              ),
              SizedBox(width: 16.w),
              _buildTopIcon(
                'assets/png/refresh.png',
                onTap: () {
                  context.read<FeedBloc>().add(const LoadFeedEvent());
                },
              ),
              SizedBox(width: 16.w),
              _buildTopIcon(
                'assets/png/help.png',
                onTap: () {
                  debugPrint("Help tapped");
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTopIcon(String iconPath, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56.w,
        height: 56.h,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Image.asset(
            iconPath,
            width: 24.w,
            height: 24.h,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  // REPLACE _buildMainContent method in feed_screen.dart
  Widget _buildMainContent(
    FeedState state,
    BuildContext context,
    CardSwiperController controller,
  ) {
    if (state is FeedLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }

    if (state is FeedError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.white.withOpacity(0.7),
            ),
            SizedBox(height: 16.h),
            Text(
              'Something went wrong',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18.sp,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              state.message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 14.sp,
                fontFamily: 'Inter',
              ),
            ),
            SizedBox(height: 24.h),
            ElevatedButton(
              onPressed: () {
                context.read<FeedBloc>().add(const LoadFeedEvent());
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xffEC5873),
              ),
              child: const Text('Try Again'),
            ),
          ],
        ),
      );
    }

    if (state is FeedLoaded) {
      // FIXED: Handle empty users list properly
      if (state.users.isEmpty || state.currentUser == null) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.people_outline,
                size: 64,
                color: Colors.white.withOpacity(0.7),
              ),
              SizedBox(height: 16.h),
              Text(
                'No profiles to show',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18.sp,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 8.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 40.w),
                child: Text(
                  'Try adjusting your filters or check back later',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 14.sp,
                    fontFamily: 'Inter',
                  ),
                ),
              ),
              SizedBox(height: 24.h),
              // Add button to adjust filters
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BlocProvider.value(
                        value: context.read<FeedBloc>(),
                        child: const FilterScreen(),
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.tune),
                label: const Text('Adjust Filters'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xffEC5873),
                  padding: EdgeInsets.symmetric(
                    horizontal: 24.w,
                    vertical: 12.h,
                  ),
                ),
              ),
            ],
          ),
        );
      }

      // Normal card swiper when users exist
      return CardSwiper(
        controller: controller,
        cardsCount: state.users.length,
        numberOfCardsDisplayed: state.users.length >= 3
            ? 3
            : state
                  .users
                  .length, // FIXED: Dynamic number based on available cards
        backCardOffset: const Offset(8, 8),
        padding: EdgeInsets.zero,
        cardBuilder: (context, index, horizontalThreshold, verticalThreshold) {
          return _buildUserCard(
            state.users[index],
            isActive: true,
            controller: controller,
            context: context,
          );
        },
        onSwipe: (previousIndex, currentIndex, direction) {
          final user = state.users[previousIndex];

          if (direction == CardSwiperDirection.left) {
            context.read<FeedBloc>().add(
              UserNotInterestedEvent(userId: user.id.toInt()),
            );
          } else if (direction == CardSwiperDirection.right) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => PlanADateIntroScreen(matchedUser: user),
              ),
            );
          }

          context.read<FeedBloc>().add(const NextUserEvent());
          return true;
        },
        onEnd: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'That\'s all for now! Check back later for more profiles.',
              ),
            ),
          );
        },
        isLoop: false,
        allowedSwipeDirection: const AllowedSwipeDirection.symmetric(
          horizontal: true,
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildUserCard(
    FeedUser user, {
    bool isActive = true,
    CardSwiperController? controller,
    required BuildContext context,
  }) {
    return Builder(
      builder: (context) {
        return GestureDetector(
          onTap: isActive
              ? () {
                  Navigator.of(context).push(
                    PageRouteBuilder(
                      pageBuilder: (context, animation, secondaryAnimation) =>
                          UserDetailsScreen(user: user),
                      transitionDuration: const Duration(milliseconds: 400),
                      reverseTransitionDuration: const Duration(
                        milliseconds: 400,
                      ),
                      transitionsBuilder:
                          (context, animation, secondaryAnimation, child) {
                            return FadeTransition(
                              opacity: animation,
                              child: child,
                            );
                          },
                    ),
                  );
                }
              : null,
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey,
              borderRadius: BorderRadius.circular(20.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20.r),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: user.photo != null && user.photo!.isNotEmpty
                        ? Hero(
                            tag: 'user_photo_${user.id}_0',
                            child: Image.network(
                              user.photo!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return Container(
                                  color: Colors.grey[300],
                                  child: Icon(
                                    Icons.person,
                                    size: 100.sp,
                                    color: Colors.grey[600],
                                  ),
                                );
                              },
                              loadingBuilder:
                                  (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;
                                    return Center(
                                      child: CircularProgressIndicator(
                                        value:
                                            loadingProgress
                                                    .expectedTotalBytes !=
                                                null
                                            ? loadingProgress
                                                      .cumulativeBytesLoaded /
                                                  loadingProgress
                                                      .expectedTotalBytes!
                                            : null,
                                        color: Colors.white,
                                      ),
                                    );
                                  },
                            ),
                          )
                        : Container(
                            color: Colors.grey[300],
                            child: Icon(
                              Icons.person,
                              size: 100.sp,
                              color: Colors.grey[600],
                            ),
                          ),
                  ),
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.transparent,
                            Colors.black.withOpacity(0.7),
                          ],
                          stops: const [0.0, 0.5, 1.0],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 20.h,
                    right: 20.w,
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12.w,
                        vertical: 6.h,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 16.w,
                            height: 16.h,
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.white, width: 2),
                              shape: BoxShape.circle,
                            ),
                            child: Container(
                              margin: EdgeInsets.all(2.w),
                              decoration: BoxDecoration(
                                color: user.isActive
                                    ? const Color(0xFF4ADA64)
                                    : Colors.grey,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            user.address.address ?? 'Unknown Location',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12.sp,
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Padding(
                      padding: EdgeInsets.all(24.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${user.fullName ?? 'Unknown'}, ${user.age}',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 28.sp,
                                    fontFamily: 'Inter',
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              if (user.isActive) ...[
                                SizedBox(width: 8.w),
                                Container(
                                  width: 12.w,
                                  height: 12.h,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF4ADA64),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ],
                            ],
                          ),
                          SizedBox(height: 16.h),
                          if (user.interests != null &&
                              user.interests!.isNotEmpty)
                            Wrap(
                              spacing: 8.w,
                              runSpacing: 8.h,
                              children: user.interests!.map<Widget>((interest) {
                                return Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 16.w,
                                    vertical: 8.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(20.r),
                                    border: Border.all(
                                      color: Colors.white.withOpacity(0.3),
                                      width: 1,
                                    ),
                                  ),
                                  child: Text(
                                    interest,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14.sp,
                                      fontFamily: 'Inter',
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          SizedBox(height: 24.h),
                          if (isActive)
                            Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      controller?.swipe(
                                        CardSwiperDirection.left,
                                      );
                                    },
                                    child: Container(
                                      height: 56.h,
                                      decoration: BoxDecoration(
                                        color: Colors.black.withOpacity(0.5),
                                        borderRadius: BorderRadius.circular(
                                          16.r,
                                        ),
                                        border: Border.all(
                                          color: Colors.white.withOpacity(0.2),
                                          width: 1,
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          'Not Interested',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 16.sp,
                                            fontFamily: 'Inter',
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 12.w),
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      controller?.swipe(
                                        CardSwiperDirection.right,
                                      );
                                    },
                                    child: Container(
                                      height: 56.h,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEC5873),
                                        borderRadius: BorderRadius.circular(
                                          16.r,
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          "I'll go for a drink",
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 16.sp,
                                            fontFamily: 'Inter',
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPageIndicator(int currentIndex, int totalUsers) {
    int maxDots = 5;
    int totalDots = totalUsers > maxDots ? maxDots : totalUsers;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(totalDots, (index) {
        bool isActive = index == (currentIndex % totalDots);
        return Container(
          margin: EdgeInsets.symmetric(horizontal: 4.w),
          width: isActive ? 12.w : 8.w,
          height: isActive ? 12.h : 8.h,
          decoration: BoxDecoration(
            color: isActive ? const Color(0xFFEC5873) : const Color(0xffd9d9d9),
            shape: BoxShape.circle,
          ),
        );
      }),
    );
  }
}
