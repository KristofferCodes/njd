// lib/server.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:notjustdating/utils/color.dart';

import 'date_planning/domain/repository/abstract_repo.dart';
import 'date_planning/presentation/widgets/draft_date_request_checker.dart';
import 'ui_const.dart';

/// Static flag to track if drafts have been checked in this app session
/// This ensures we only check once per app launch, not on every navigation
bool _hasCheckedDraftsThisSession = false;

class UiServer extends HookWidget {
  final int? initialIndex;
  final bool checkForDrafts;

  const UiServer({super.key, this.initialIndex, this.checkForDrafts = false});

  @override
  Widget build(BuildContext context) {
    // Use hooks for state management
    final currentPageIndex = useState(0);
    final pageController = usePageController();

    // Initialize the page index
    useEffect(() {
      // Set initial page based on provided index or default to 0
      final initialPage = initialIndex ?? 0;
      currentPageIndex.value = initialPage;

      // Animate to initial page if not default
      if (initialPage != 0) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          pageController.animateToPage(
            initialPage,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
          );
        });
      }

      return null; // No cleanup needed
    }, [initialIndex]);

    // Check for draft date requests ONCE per app session
    useEffect(() {
      // Only check if:
      // 1. checkForDrafts flag is true (passed from login)
      // 2. Haven't checked yet in this app session
      if (checkForDrafts && !_hasCheckedDraftsThisSession) {
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          try {
            // Mark as checked for this app session
            _hasCheckedDraftsThisSession = true;

            debugPrint(
              '🔍 Checking for draft date requests (once per app session)...',
            );

            // Get DateRepository from context
            final dateRepository = context.read<DateRepository>();

            // Create draft checker
            final draftChecker = DraftDateRequestChecker(dateRepository);

            // Small delay to ensure UI is settled
            await Future.delayed(const Duration(milliseconds: 500));

            // Check and show drafts popup (if any exist)
            if (context.mounted) {
              await draftChecker.checkAndShowDrafts(context);
            }
          } catch (e) {
            // Silently fail - draft check is not critical
            debugPrint('⚠️ Draft check error (non-critical): $e');
          }
        });
      }

      return null;
    }, [checkForDrafts]);

    // Handle page changes
    void onPageChange(int index) {
      currentPageIndex.value = index;

      // Animate to the selected page
      pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }

    // Get pages from UI constants
    final bottomTabBarPages = useMemoized(
      () => UIConstants.getBottomTabBarPages(),
      [],
    );

    return Scaffold(
      body: PageView(
        controller: pageController,
        physics: const NeverScrollableScrollPhysics(),
        onPageChanged: (index) {
          currentPageIndex.value = index;
        },
        children: bottomTabBarPages,
      ),
      bottomNavigationBar: Container(
        color: Colors.white,
        child: BottomNavigationBar(
          currentIndex: currentPageIndex.value,
          selectedLabelStyle: const TextStyle(
            color: Colors.transparent,
            fontFamily: 'Inter',
          ),
          unselectedLabelStyle: const TextStyle(
            color: Colors.transparent,
            fontFamily: 'Inter',
          ),
          type: BottomNavigationBarType.fixed,
          //backgroundColor: Colors.transparent,
          items: [
            BottomNavigationBarItem(
              icon: _buildNavIcon(
                activeIcon: 'assets/png/feed_highlight.png',
                inactiveIcon: 'assets/png/feed.png',
                isActive: currentPageIndex.value == 0,
              ),
              label: 'Feed',
            ),
            BottomNavigationBarItem(
              icon: _buildNavIcon(
                activeIcon: 'assets/png/date_highlight.png',
                inactiveIcon: 'assets/png/date.png',
                isActive: currentPageIndex.value == 1,
              ),
              label: 'Date',
            ),
            BottomNavigationBarItem(
              icon: _buildNavIcon(
                activeIcon: 'assets/png/article_highlight.png',
                inactiveIcon: 'assets/png/article.png',
                isActive: currentPageIndex.value == 2,
              ),
              label: 'Article',
            ),
            BottomNavigationBarItem(
              icon: _buildNavIcon(
                activeIcon: 'assets/png/profile_highlight.png',
                inactiveIcon: 'assets/png/profile_normal.png',
                isActive: currentPageIndex.value == 3,
              ),
              label: 'Profile',
            ),
            BottomNavigationBarItem(
              icon: _buildNavIcon(
                activeIcon: 'assets/png/settings_highlight.png',
                inactiveIcon: 'assets/png/settings.png',
                isActive: currentPageIndex.value == 4,
              ),
              label: 'Settings',
            ),
          ],
          showSelectedLabels: false,
          showUnselectedLabels: false,
          onTap: onPageChange,
        ),
      ),
    );
  }

  /// Helper method to build navigation icons
  Widget _buildNavIcon({
    required String activeIcon,
    required String inactiveIcon,
    required bool isActive,
  }) {
    return SizedBox(
      width: 48,
      height: 48,
      child: Image.asset(
        isActive ? activeIcon : inactiveIcon,
        width: 32,
        height: 32,
        errorBuilder: (context, error, stackTrace) {
          // Fallback icon if image fails to load
          return Icon(
            Icons.error_outline,
            size: 32,
            color: isActive ? kSecondaryColor : Colors.grey,
          );
        },
      ),
    );
  }
}

/// Call this function when the app is completely closed/terminated
/// to reset the draft check flag for the next app session
void resetDraftCheckFlag() {
  _hasCheckedDraftsThisSession = false;
  debugPrint('🔄 Draft check flag reset for next app session');
}
