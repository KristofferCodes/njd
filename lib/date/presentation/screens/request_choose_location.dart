// lib/features/date/presentation/screens/request_choose_location_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:notjustdating/auth/presentation/widgets/app_appbar.dart';
import 'package:notjustdating/utils/color.dart';

import '../../data/models/date_models.dart';
import '../../data/models/date_response_model.dart';
import '../bloc/date_bloc.dart';
import 'request_choose_budget.dart';

class RequestChooseLocationScreen extends StatelessWidget {
  final DateRequest dateRequest;

  const RequestChooseLocationScreen({super.key, required this.dateRequest});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: OfWhichAppBar(titleText: 'Choose Location'),
      body: BlocBuilder<DateRequestBloc, DateRequestState>(
        builder: (context, state) {
          if (state is DateRequestLoadingState) {
            return const Center(
              child: CircularProgressIndicator(color: kPinkyColor),
            );
          }

          if (state is! DateResponsePlanningState) {
            return const Center(child: Text('Loading...'));
          }

          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Info banner
                Container(
                  padding: EdgeInsets.all(16.w),
                  decoration: BoxDecoration(
                    color: kPinkyColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: kPinkyColor, size: 20.sp),
                      SizedBox(width: 12.w),
                      Expanded(
                        child: Text(
                          'Responding to ${dateRequest.requester.fullName?.split(' ').first ?? 'their'} date request',
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w500,
                            color: kPinkyColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 24.h),

                // Title
                Text(
                  'Choose your preferred option',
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
                  "Select one location, date and time from ${dateRequest.requester.fullName?.split(' ').first ?? 'their'} options.",
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w400,
                    color: Colors.black.withOpacity(0.7),
                    height: 1.4,
                  ),
                ),
                SizedBox(height: 24.h),

                // Available options list - USE requesterOptions
                Expanded(
                  child:
                      dateRequest.requesterOptions == null ||
                          dateRequest.requesterOptions!.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.event_busy,
                                size: 64.sp,
                                color: Colors.grey[300],
                              ),
                              SizedBox(height: 16.h),
                              Text(
                                'No options available',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontFamily: 'Inter',
                                  color: Colors.grey[600],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(height: 8.h),
                              Text(
                                'Please contact the requester',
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
                          itemCount: dateRequest.requesterOptions!.length,
                          separatorBuilder: (context, index) =>
                              SizedBox(height: 12.h),
                          itemBuilder: (context, index) {
                            final option = dateRequest.requesterOptions![index];
                            return _buildLocationOptionCard(
                              context,
                              state,
                              option,
                              index + 1,
                            );
                          },
                        ),
                ),

                // Info message
                if (state.selectedOption == null)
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
                            'Please select one option to continue',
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

                // Next Button
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  child: GestureDetector(
                    onTap: state.selectedOption != null
                        ? () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BlocProvider.value(
                                  value: context.read<DateRequestBloc>(),
                                  child: RequestChooseBudgetScreen(
                                    dateRequest: dateRequest,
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
                        color: state.selectedOption != null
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
                            color: state.selectedOption != null
                                ? Colors.white
                                : Colors.grey[600],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 30),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildLocationOptionCard(
    BuildContext context,
    DateResponsePlanningState state,
    DateResponseOption option, // Use DateResponseOption
    int index,
  ) {
    // Check selection using DateResponseOption properties
    final isSelected =
        state.selectedOption != null &&
        state.selectedOption!.locationId == option.locationId &&
        state.selectedOption!.date == option.date &&
        state.selectedOption!.time == option.time;

    // Parse and format the date
    final date = DateFormat('yyyy-MM-dd').parse(option.date);
    final dayOfMonth = DateFormat('d').format(date);
    final monthYear = DateFormat('MMMM, yyyy').format(date);
    final dayOfWeek = DateFormat('EEEE').format(date);

    // Format time
    final timeParts = option.time.split(':');
    final hour = int.parse(timeParts[0]);
    final minute = timeParts[1];
    final period = hour >= 12 ? 'PM' : 'AM';
    final hour12 = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    final formattedTime = '$hour12:$minute $period (GMT+1)';

    // Get ordinal suffix for day
    String getOrdinalSuffix(int day) {
      if (day >= 11 && day <= 13) return 'th';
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

    return GestureDetector(
      onTap: () {
        context.read<DateRequestBloc>().add(
          SelectLocationOptionEvent(option: option),
        );
      },
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected ? kPinkyColor : const Color(0xFFE8E8E8),
            width: isSelected ? 2.w : 1.w,
          ),
        ),
        child: Row(
          children: [
            // Option number badge
            Container(
              width: 32.w,
              height: 32.h,
              margin: EdgeInsets.only(right: 12.w),
              decoration: BoxDecoration(
                color: isSelected ? kPinkyColor : kPinkyColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '$index',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : kPinkyColor,
                  ),
                ),
              ),
            ),

            // Map thumbnail
            Container(
              width: 60.w,
              height: 60.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8.r),
                color: Colors.grey[200],
              ),
              child: Center(
                child: Icon(
                  Icons.location_on,
                  color: kSecondaryColor,
                  size: 28.sp,
                ),
              ),
            ),
            SizedBox(width: 12.w),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Location name - directly from option.locationName
                  Text(
                    option.locationName,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  Text(
                    option.locationName,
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

            // Selection indicator
            Container(
              width: 24.w,
              height: 24.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? kPinkyColor : Colors.grey,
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
  }
}
