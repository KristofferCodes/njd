// In ChooseBudgetScreen - Update the onTap handler

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:notjustdating/auth/presentation/widgets/app_appbar.dart';
import 'package:notjustdating/utils/color.dart';

import '../../../feed/data/models/feed_models.dart';
import '../../data/models/date_planning_models.dart';
import '../bloc/date_planning_bloc.dart';
import '../bloc/date_planning_event.dart';
import '../bloc/date_planning_state.dart';
import '../widgets/make_payment_screen.dart';

class ChooseBudgetScreen extends StatelessWidget {
  final FeedUser matchedUser;

  const ChooseBudgetScreen({super.key, required this.matchedUser});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: OfWhichAppBar(titleText: 'Choose Budget'),
      body: BlocBuilder<DatePlanningBloc, DatePlanningState>(
        builder: (context, state) {
          if (state is! DatePlanningDataLoaded) {
            return const Center(
              child: CircularProgressIndicator(color: kPinkyColor),
            );
          }

          // Handle location checking state
          if (state.isCheckingLocation) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(color: kPinkyColor),
                  SizedBox(height: 24.h),
                  Text(
                    state.locationCheckAttempts > 0
                        ? 'Please wait, detecting your location...\nAttempt ${state.locationCheckAttempts + 1}'
                        : 'Detecting your location...',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    'This helps us show you the right budget options',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontFamily: 'Inter',
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            );
          }

          // Handle location error
          if (state.locationError != null) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(24.w),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.location_off, size: 64.sp, color: Colors.orange),
                    SizedBox(height: 24.h),
                    Text(
                      'Location Detection Issue',
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w700,
                        color: Colors.black,
                      ),
                    ),
                    SizedBox(height: 12.h),
                    Text(
                      state.locationError!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontFamily: 'Inter',
                        color: Colors.grey[700],
                      ),
                    ),
                    SizedBox(height: 32.h),
                    ElevatedButton.icon(
                      onPressed: () {
                        context.read<DatePlanningBloc>().add(
                          const CheckUserLocationEvent(),
                        );
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try Again'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kPinkyColor,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                          horizontal: 32.w,
                          vertical: 16.h,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final currencySymbol = state.isInNigeria ? '₦' : '€';

          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Location indicator
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 8.h,
                  ),
                  decoration: BoxDecoration(
                    color: state.isInNigeria
                        ? Colors.green.withOpacity(0.1)
                        : Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(
                      color: state.isInNigeria
                          ? Colors.green.withOpacity(0.3)
                          : Colors.blue.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        state.isInNigeria ? '🇳🇬' : '🌍',
                        style: TextStyle(fontSize: 14.sp),
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        state.isInNigeria
                            ? 'Nigeria (NGN)'
                            : 'International (EUR)',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w600,
                          color: state.isInNigeria
                              ? Colors.green[700]
                              : Colors.blue[700],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 24.h),

                // Title
                Text(
                  'Choose your budget',
                  style: TextStyle(
                    fontSize: 24.sp,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'How much will you like to spend on your date?',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w400,
                    color: Colors.black87,
                  ),
                ),
                SizedBox(height: 32.h),

                // Budget options
                Expanded(
                  child: state.isLoadingBudgets
                      ? const Center(
                          child: CircularProgressIndicator(color: kPinkyColor),
                        )
                      : state.budgetRanges.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.error_outline,
                                size: 48.sp,
                                color: Colors.grey,
                              ),
                              SizedBox(height: 16.h),
                              Text(
                                'No budget ranges available',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontFamily: 'Inter',
                                  color: Colors.grey,
                                ),
                              ),
                              SizedBox(height: 16.h),
                              TextButton.icon(
                                onPressed: () {
                                  context.read<DatePlanningBloc>().add(
                                    const FetchBudgetRangesEvent(),
                                  );
                                },
                                icon: const Icon(Icons.refresh),
                                label: const Text('Retry'),
                              ),
                            ],
                          ),
                        )
                      : ListView.separated(
                          itemCount: state.budgetRanges.length,
                          separatorBuilder: (context, index) =>
                              SizedBox(height: 16.h),
                          itemBuilder: (context, index) {
                            final budgetRange = state.budgetRanges[index];

                            // Check if selected - need to check if current selectedBudget matches this range
                            final isSelected =
                                state.selectedBudget != null &&
                                _isBudgetRangeSelected(
                                  state.selectedBudget!,
                                  budgetRange,
                                );

                            return GestureDetector(
                              onTap: () {
                                // Create a BudgetRange from the existing enum-based system
                                // Use the formatted range as both rangeText and displayValue
                                final selectedBudget =
                                    _createBudgetRangeFromApi(
                                      budgetRange,
                                      state.isInNigeria,
                                    );

                                context.read<DatePlanningBloc>().add(
                                  SelectBudgetEvent(budget: selectedBudget),
                                );
                              },
                              child: Container(
                                padding: EdgeInsets.all(20.w),
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xffe7e7e7,
                                  ).withOpacity(.5),
                                  borderRadius: BorderRadius.circular(12.r),
                                  border: Border.all(
                                    color: isSelected
                                        ? kPinkyColor
                                        : const Color(0xFFE0E0E0),
                                    width: isSelected ? 2.w : 1.w,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            budgetRange.name,
                                            style: TextStyle(
                                              fontSize: 16.sp,
                                              fontFamily: 'Inter',
                                              fontWeight: FontWeight.w700,
                                              color: Colors.black,
                                            ),
                                          ),
                                          SizedBox(height: 4.h),
                                          Text(
                                            budgetRange.formattedRange,
                                            style: TextStyle(
                                              fontSize: 15.sp,
                                              fontFamily: 'Inter',
                                              fontWeight: FontWeight.w600,
                                              color: kPinkyColor,
                                            ),
                                          ),
                                          if (budgetRange
                                              .description
                                              .isNotEmpty) ...[
                                            SizedBox(height: 4.h),
                                            Text(
                                              budgetRange.description,
                                              style: TextStyle(
                                                fontSize: 13.sp,
                                                fontFamily: 'Inter',
                                                color: Colors.black54,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    SizedBox(width: 12.w),
                                    Container(
                                      width: 24.w,
                                      height: 24.h,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: isSelected
                                              ? kPinkyColor
                                              : Colors.grey,
                                          width: 2.w,
                                        ),
                                      ),
                                      child: isSelected
                                          ? Center(
                                              child: Container(
                                                width: 12.w,
                                                height: 12.h,
                                                decoration: const BoxDecoration(
                                                  color: kPinkyColor,
                                                  shape: BoxShape.circle,
                                                ),
                                              ),
                                            )
                                          : null,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),

                // Next Button
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 46.h),
                  child: GestureDetector(
                    onTap: state.canProceedFromBudget
                        ? () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BlocProvider.value(
                                  value: context.read<DatePlanningBloc>(),
                                  child: MakePaymentScreen(
                                    matchedUser: matchedUser,
                                    amount: state.selectedBudget!.displayValue,
                                  ),
                                ),
                              ),
                            );
                          }
                        : null,
                    child: Container(
                      width: double.infinity,
                      height: 56.h,
                      decoration: BoxDecoration(
                        color: state.canProceedFromBudget
                            ? kPinkyColor
                            : Colors.grey[300],
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Center(
                        child: Text(
                          'Next',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w600,
                            color: state.canProceedFromBudget
                                ? Colors.white
                                : Colors.grey[600],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Helper method to create BudgetRange from API budget range
  BudgetRange _createBudgetRangeFromApi(
    BudgetRangeFromApi apiRange,
    bool isInNigeria,
  ) {
    // Map the API range to the existing BudgetRange enum system
    // We'll use the formatted range as the key identifier

    if (isInNigeria) {
      // Map to Nigerian ranges based on min/max values
      if (apiRange.maxSpend <= 50000) {
        return BudgetRange.budget0k;
      } else if (apiRange.maxSpend <= 200000) {
        return BudgetRange.budget50k;
      } else if (apiRange.maxSpend <= 500000) {
        return BudgetRange.budget200k;
      } else if (apiRange.maxSpend <= 1000000) {
        return BudgetRange.budget500k;
      } else {
        return BudgetRange.budget1m;
      }
    } else {
      // Map to international ranges based on min/max values
      if (apiRange.maxSpend <= 50) {
        return BudgetRange.budget0euro;
      } else if (apiRange.maxSpend <= 200) {
        return BudgetRange.budget50euro;
      } else if (apiRange.maxSpend <= 500) {
        return BudgetRange.budget200euro;
      } else if (apiRange.maxSpend <= 1000) {
        return BudgetRange.budget500euro;
      } else {
        return BudgetRange.budget1000euro;
      }
    }
  }

  // Helper method to check if a budget range is selected
  bool _isBudgetRangeSelected(
    BudgetRange selected,
    BudgetRangeFromApi apiRange,
  ) {
    // Compare by checking if the selected budget's range text matches
    // the formatted range from API
    return selected.rangeText == apiRange.formattedRange ||
        selected.displayValue == apiRange.formattedRange;
  }
}
