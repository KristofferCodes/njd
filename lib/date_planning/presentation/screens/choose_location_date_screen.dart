// lib/features/date/presentation/screens/choose_location_datetime_screen_final.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:notjustdating/auth/presentation/widgets/app_appbar.dart';
import 'package:notjustdating/utils/color.dart';

import '../../../feed/data/models/feed_models.dart';
import '../../data/models/date_planning_models.dart';
import '../bloc/date_planning_bloc.dart';
import '../bloc/date_planning_event.dart';
import '../bloc/date_planning_state.dart';
import '../widgets/location_date_time_selector.dart';
import 'choose_budget_screen.dart';

class ChooseLocationDateTimeScreen extends StatelessWidget {
  final FeedUser matchedUser;

  const ChooseLocationDateTimeScreen({super.key, required this.matchedUser});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: OfWhichAppBar(titleText: 'Plan a Date'),
      body: BlocConsumer<DatePlanningBloc, DatePlanningState>(
        listener: (context, state) {
          if (state is DatePlanningError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is DatePlanningLoading) {
            return const Center(
              child: CircularProgressIndicator(color: kSecondaryColor),
            );
          }

          if (state is! DatePlanningDataLoaded) {
            return const Center(child: Text('Loading...'));
          }

          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Choose your location &\navailable date and time',
                  style: TextStyle(
                    fontSize: 24.sp,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                    height: 1.2,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  "Let's find your unforgettable date, choose three(3) location, date and time you'll love the date to hold.",
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w400,
                    color: Colors.black.withOpacity(0.7),
                    height: 1.4,
                  ),
                ),
                SizedBox(height: 24.h),

                // Set a date Button
                GestureDetector(
                  onTap: state.selectedLocationDateTimes.length < 3
                      ? () {
                          _showLocationDateTimeSelector(context, state);
                        }
                      : null,
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 16.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F8F8),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Set a date',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w400,
                                color: Colors.black87,
                              ),
                            ),
                            if (state.selectedLocationDateTimes.length >= 3)
                              Text(
                                'Maximum 3 selections reached',
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  fontFamily: 'Inter',
                                  fontWeight: FontWeight.w400,
                                  color: Colors.grey[600],
                                ),
                              ),
                          ],
                        ),
                        Container(
                          width: 28.w,
                          height: 28.h,
                          decoration: BoxDecoration(
                            color: state.selectedLocationDateTimes.length < 3
                                ? Colors.white
                                : Colors.grey[300],
                            shape: BoxShape.circle,
                            boxShadow:
                                state.selectedLocationDateTimes.length < 3
                                ? [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.05),
                                      blurRadius: 2,
                                      offset: const Offset(0, 1),
                                    ),
                                  ]
                                : null,
                          ),
                          child: Icon(
                            Icons.add,
                            size: 18.sp,
                            color: state.selectedLocationDateTimes.length < 3
                                ? Colors.black87
                                : Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 24.h),

                // Progress indicator
                Row(
                  children: [
                    Text(
                      'Selected locations',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 2.h,
                      ),
                      decoration: BoxDecoration(
                        color: state.selectedLocationDateTimes.length == 3
                            ? Colors.green[50]
                            : Colors.orange[50],
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Text(
                        '${state.selectedLocationDateTimes.length}/3',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w600,
                          color: state.selectedLocationDateTimes.length == 3
                              ? Colors.green[700]
                              : Colors.orange[700],
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16.h),

                Expanded(
                  child: state.selectedLocationDateTimes.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.event_available,
                                size: 64.sp,
                                color: Colors.grey[300],
                              ),
                              SizedBox(height: 16.h),
                              Text(
                                'No locations selected yet',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontFamily: 'Inter',
                                  color: Colors.grey[600],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                'Please select 3 location date & time options',
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontFamily: 'Inter',
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.separated(
                          itemCount: state.selectedLocationDateTimes.length,
                          separatorBuilder: (context, index) =>
                              SizedBox(height: 12.h),
                          itemBuilder: (context, index) {
                            final selection =
                                state.selectedLocationDateTimes[index];
                            return _buildLocationDateTimeCard(
                              context,
                              selection,
                              index + 1,
                            );
                          },
                        ),
                ),

                // Info message
                if (state.selectedLocationDateTimes.isNotEmpty &&
                    state.selectedLocationDateTimes.length < 3)
                  Container(
                    padding: EdgeInsets.all(12.w),
                    margin: EdgeInsets.only(bottom: 16.h),
                    decoration: BoxDecoration(
                      color: Colors.amber[50],
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(color: Colors.amber[200]!, width: 1.w),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          size: 16.sp,
                          color: Colors.amber[800],
                        ),
                        SizedBox(width: 8.w),
                        Expanded(
                          child: Text(
                            'Please select ${3 - state.selectedLocationDateTimes.length} more option${3 - state.selectedLocationDateTimes.length > 1 ? 's' : ''} to continue',
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontFamily: 'Inter',
                              color: Colors.amber[800],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Next Button - only enabled when exactly 3 selections
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 46.h),
                  child: GestureDetector(
                    onTap: state.selectedLocationDateTimes.length == 3
                        ? () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BlocProvider.value(
                                  value: context.read<DatePlanningBloc>(),
                                  child: ChooseBudgetScreen(
                                    matchedUser: matchedUser,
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
                        color: state.selectedLocationDateTimes.length == 3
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
                            color: state.selectedLocationDateTimes.length == 3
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

  Widget _buildLocationDateTimeCard(
    BuildContext context,
    LocationDateTimeSelection selection,
    int index,
  ) {
    // Parse and format the date
    final date = DateFormat('yyyy-MM-dd').parse(selection.date);
    final dayOfMonth = DateFormat('d').format(date);
    final monthYear = DateFormat('MMMM, yyyy').format(date);
    final dayOfWeek = DateFormat('EEEE').format(date);

    // Format time
    final timeParts = selection.time.split(':');
    final hour = int.parse(timeParts[0]);
    final minute = timeParts[1];
    final period = hour >= 12 ? 'PM' : 'AM';
    final hour12 = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    final formattedTime = '$hour12:$minute $period (GMT+1)';

    // Get ordinal suffix for day
    String getOrdinalSuffix(int day) {
      if (day >= 11 && day <= 13) {
        return 'th';
      }
      switch (day % 10) {
        case 1:
          return 'st';
        case 2:
          return 'nd';
        case 3:
          return 'rd';
        default:
          return 'th';
      }
    }

    final ordinalDay = '$dayOfMonth${getOrdinalSuffix(int.parse(dayOfMonth))}';

    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFE8E8E8), width: 1.w),
      ),
      child: Row(
        children: [
          // Option number badge
          Container(
            width: 24.w,
            height: 24.h,
            margin: EdgeInsets.only(right: 8.w),
            decoration: BoxDecoration(
              color: kPinkyColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$index',
                style: TextStyle(
                  fontSize: 12.sp,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w600,
                  color: kPinkyColor,
                ),
              ),
            ),
          ),

          // Map thumbnail
          Container(
            width: 54.w,
            height: 54.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8.r),
              color: Colors.grey[200],
            ),
            child: Center(
              child: Icon(
                Icons.location_on,
                color: kSecondaryColor,
                size: 24.sp,
              ),
            ),
          ),
          SizedBox(width: 12.w),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Location name
                Text(
                  selection.location.name,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                Text(
                  '${selection.location.city ?? selection.location.name} ${selection.location.country ?? ''}',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w400,
                    color: Colors.grey[600],
                  ),
                ),
                SizedBox(height: 8.h),

                // Date/Time with calendar icon
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(4.w),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF0F3),
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                      child: Icon(
                        Icons.calendar_today_outlined,
                        size: 14.sp,
                        color: kPinkyColor,
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            formattedTime,
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                          ),
                          Text(
                            '$ordinalDay $monthYear, $dayOfWeek',
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w400,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Delete button
          GestureDetector(
            onTap: () {
              context.read<DatePlanningBloc>().add(
                RemoveLocationDateTimeEvent(locationId: selection.location.id),
              );
            },
            child: Container(
              padding: EdgeInsets.all(8.w),
              child: Icon(
                Icons.delete_outline,
                color: kSecondaryColor,
                size: 22.sp,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showLocationDateTimeSelector(
    BuildContext context,
    DatePlanningDataLoaded state,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalContext) => BlocProvider.value(
        value: context.read<DatePlanningBloc>(),
        child: LocationDateTimeSelectorModal(
          availableLocations: state.availableLocations,
          selectedLocationDateTimes: state.selectedLocationDateTimes,
        ),
      ),
    );
  }
}
