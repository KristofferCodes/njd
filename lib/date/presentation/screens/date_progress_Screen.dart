// lib/features/dates/presentation/screens/date_progress_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:notjustdating/auth/presentation/widgets/app_appbar.dart';
import '../../../auth/presentation/widgets/custom_btn.dart';
import '../../data/models/date_models.dart';
import '../bloc/date_bloc.dart';

class DateProgressScreen extends StatefulWidget {
  final DateRequest dateRequest;

  const DateProgressScreen({super.key, required this.dateRequest});

  @override
  State<DateProgressScreen> createState() => _DateProgressScreenState();
}

class _DateProgressScreenState extends State<DateProgressScreen> {
  bool arrivedChecked = false;
  bool leavingChecked = false;
  String? arrivalTime;
  String? departureTime;
  int selectedRating = 0;
  final TextEditingController commentController = TextEditingController();

  String getCurrentTime() {
    return DateFormat('hh:mm a').format(DateTime.now());
  }

  @override
  Widget build(BuildContext context) {
    final partnerName =
        widget.dateRequest.partner.fullName?.split(' ').first ?? 'them';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: OfWhichAppBar(titleText: 'Date Progress'),
      body: BlocListener<DateRequestBloc, DateRequestState>(
        listener: (context, state) {
          if (state is DateMetadataSubmittedState) {
            // Navigate to home
            Navigator.of(context).popUntil((route) => route.isFirst);
          } else if (state is DateRequestErrorState) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.error)));
          }
        },
        child: SingleChildScrollView(
          padding: EdgeInsets.all(20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Let\'s know your date progress and timing, kindly note that the time ticked will be recorded and cant be revrsed',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontFamily: 'Inter',
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w400,
                ),
              ),
              SizedBox(height: 24.h),

              // Arrived at venue
              Container(
                decoration: BoxDecoration(
                  color: arrivedChecked
                      ? const Color(0xFFFFF0F3)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: arrivedChecked
                        ? const Color(0xFFEC5873)
                        : Colors.grey[300]!,
                  ),
                ),
                padding: EdgeInsets.all(16.w),
                child: Row(
                  children: [
                    Container(
                      width: 40.w,
                      height: 40.w,
                      decoration: BoxDecoration(
                        color: arrivedChecked
                            ? const Color(0xFFEC5873)
                            : Colors.grey[200],
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.location_on,
                        color: arrivedChecked ? Colors.white : Colors.grey,
                        size: 20.w,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Arrived at the venue',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontFamily: 'Inter',
                              color: Colors.black,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (arrivedChecked && arrivalTime != null)
                            Text(
                              'Arrival status recorded at $arrivalTime',
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontFamily: 'Inter',
                                color: Colors.grey,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Checkbox(
                      value: arrivedChecked,
                      onChanged: (value) {
                        if (value == true && !arrivedChecked) {
                          setState(() {
                            arrivedChecked = true;
                            arrivalTime = getCurrentTime();
                          });
                        }
                      },
                      activeColor: const Color(0xFFEC5873),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 16.h),

              // Leaving the venue
              Container(
                decoration: BoxDecoration(
                  color: leavingChecked
                      ? const Color(0xFFFFF0F3)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(
                    color: leavingChecked
                        ? const Color(0xFFEC5873)
                        : Colors.grey[300]!,
                  ),
                ),
                padding: EdgeInsets.all(16.w),
                child: Row(
                  children: [
                    Container(
                      width: 40.w,
                      height: 40.w,
                      decoration: BoxDecoration(
                        color: leavingChecked
                            ? const Color(0xFFEC5873)
                            : Colors.grey[200],
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.exit_to_app,
                        color: leavingChecked ? Colors.white : Colors.grey,
                        size: 20.w,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Leaving the venue',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontFamily: 'Inter',
                              color: Colors.black,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (leavingChecked && departureTime != null)
                            Text(
                              'Leaving status recorded at $departureTime',
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontFamily: 'Inter',
                                color: Colors.grey,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                        ],
                      ),
                    ),
                    Checkbox(
                      value: leavingChecked,
                      onChanged: (value) {
                        if (value == true && !leavingChecked) {
                          setState(() {
                            leavingChecked = true;
                            departureTime = getCurrentTime();
                          });
                        }
                      },
                      activeColor: const Color(0xFFEC5873),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 32.h),

              // Rate your date
              Text(
                'Rate your date',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontFamily: 'Inter',
                  color: Colors.black,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'How much do you enjoy your date with $partnerName?',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontFamily: 'Inter',
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w400,
                ),
              ),
              SizedBox(height: 16.h),

              // Star rating
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedRating = index + 1;
                      });
                    },
                    child: Icon(
                      Icons.star,
                      size: 48.w,
                      color: index < selectedRating
                          ? const Color(0xFFFFC107)
                          : Colors.grey[300],
                    ),
                  );
                }),
              ),

              SizedBox(height: 24.h),

              // Add a note
              Text(
                'Add a note',
                style: TextStyle(
                  fontSize: 16.sp,
                  fontFamily: 'Inter',
                  color: Colors.black,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 12.h),
              TextField(
                controller: commentController,
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: 'Write here',
                  hintStyle: TextStyle(
                    fontSize: 14.sp,
                    fontFamily: 'Inter',
                    color: Colors.grey,
                  ),
                  filled: true,
                  fillColor: Colors.grey[100],
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12.r),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              SizedBox(height: 32.h),

              // Submit button
              BlocBuilder<DateRequestBloc, DateRequestState>(
                builder: (context, state) {
                  final isLoading = state is DateRequestLoadingState;

                  return CustomButton(
                    bgColor: const Color(0xFFEC5873),
                    height: 56.h,
                    borderRadius: BorderRadius.circular(15.r),
                    width: double.infinity,
                    onPressed: isLoading
                        ? null
                        : () {
                            if (selectedRating == 0) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Please select a rating'),
                                ),
                              );
                              return;
                            }

                            context.read<DateRequestBloc>().add(
                              SubmitDateMetadataEvent(
                                dateRequestId: widget.dateRequest.id,
                                arrivalTime: arrivalTime,
                                departureTime: departureTime,
                                rating: selectedRating,
                                comment: commentController.text.trim(),
                              ),
                            );
                          },
                    child: isLoading
                        ? SizedBox(
                            height: 20.h,
                            width: 20.w,
                            child: const CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            'Submit',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontFamily: 'Inter',
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }
}
