import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:notjustdating/auth/presentation/widgets/app_appbar.dart';
import 'package:notjustdating/utils/color.dart';

import '../../data/models/date_models.dart';
import '../bloc/date_bloc.dart';
import 'request_make_payment.dart';

class RequestChooseBudgetScreen extends StatefulWidget {
  final DateRequest dateRequest;

  const RequestChooseBudgetScreen({super.key, required this.dateRequest});

  @override
  State<RequestChooseBudgetScreen> createState() =>
      _RequestChooseBudgetScreenState();
}

class _RequestChooseBudgetScreenState extends State<RequestChooseBudgetScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: OfWhichAppBar(titleText: 'Choose Budget'),
      body: BlocBuilder<DateRequestBloc, DateRequestState>(
        builder: (context, state) {
          if (state is! DateResponsePlanningState) {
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
                        context.read<DateRequestBloc>().add(
                          CheckUserLocationEvent(),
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

                // Info banner showing requester's budget
                if (widget.dateRequest.requesterBudget != null)
                  Container(
                    padding: EdgeInsets.all(16.w),
                    decoration: BoxDecoration(
                      color: kPinkyColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline,
                          color: kPinkyColor,
                          size: 20.sp,
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Their budget: $currencySymbol${widget.dateRequest.requesterBudget}',
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontFamily: 'Inter',
                                  fontWeight: FontWeight.w600,
                                  color: kPinkyColor,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              Text(
                                'Choose a budget you\'re comfortable with',
                                style: TextStyle(
                                  fontSize: 12.sp,
                                  fontFamily: 'Inter',
                                  color: kPinkyColor.withOpacity(0.8),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                if (widget.dateRequest.requesterBudget != null)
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
                                  context.read<DateRequestBloc>().add(
                                    FetchBudgetRangesEvent(),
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
                            final isSelected =
                                state.selectedBudget ==
                                budgetRange.id.toString();

                            return GestureDetector(
                              onTap: () {
                                context.read<DateRequestBloc>().add(
                                  SelectBudgetEvent(
                                    budget: budgetRange.id.toString(),
                                  ),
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
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  child: GestureDetector(
                    onTap: state.selectedBudget != null
                        ? () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => BlocProvider.value(
                                  value: context.read<DateRequestBloc>(),
                                  child: RequestMakePaymentScreen(
                                    dateRequest: widget.dateRequest,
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
                        color: state.selectedBudget != null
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
                            color: state.selectedBudget != null
                                ? Colors.white
                                : Colors.grey[600],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 30.h),
              ],
            ),
          );
        },
      ),
    );
  }
}
