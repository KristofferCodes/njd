// lib/features/dates/presentation/screens/request_date_screen.dart
// At the top of request_date_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:notjustdating/auth/presentation/widgets/app_appbar.dart';
import 'package:notjustdating/navigator/navigator_helper.dart';
import 'package:notjustdating/navigator/navigator_service.dart';
import 'package:notjustdating/navigator/routes.dart';
import 'package:notjustdating/utils/color.dart';

import '../../../auth/presentation/widgets/custom_btn.dart';
import '../../../date_planning/data/models/date_planning_models.dart'
    as planning; // Keep only this one
import '../../../date_planning/domain/repository/abstract_repo.dart';
import '../../../date_planning/presentation/bloc/date_planning_bloc.dart';
import '../../data/models/date_models.dart';
import '../bloc/date_bloc.dart';
import 'request_choose_location.dart';

class RequestDateScreen extends StatelessWidget {
  final DateRequest dateRequest;

  const RequestDateScreen({super.key, required this.dateRequest});

  @override
  Widget build(BuildContext context) {
    final requesterName = dateRequest.requester.fullName ?? 'Someone';
    final isAwaitingMyResponse =
        dateRequest.statusActionMessage?.toLowerCase().contains(
          'awaiting your',
        ) ??
        false;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: OfWhichAppBar(titleText: 'Date Request'),
      body: BlocListener<DateRequestBloc, DateRequestState>(
        listener: (context, state) {
          if (state is DateRequestRejectedState) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Date request rejected'),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.pop(context);
          } else if (state is DateRequestErrorState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.error), backgroundColor: Colors.red),
            );
          }
        },
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              children: [
                // Main gradient container
                Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFEC5873), Color(0xff475BD8)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  padding: EdgeInsets.all(24.w),
                  child: Column(
                    children: [
                      // Heart icon
                      Container(
                        width: 80.w,
                        height: 80.h,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.favorite,
                          color: kPinkyColor,
                          size: 40.sp,
                        ),
                      ),
                      SizedBox(height: 20.h),

                      // Title
                      Text(
                        'Date Request from',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontFamily: 'Inter',
                          color: Colors.white,
                          fontWeight: FontWeight.w400,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 8.h),
                      Text(
                        requesterName,
                        style: TextStyle(
                          fontSize: 28.sp,
                          fontFamily: 'Inter',
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 24.h),

                      // Profile images
                      SizedBox(
                        height: 100.h,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Positioned(
                              left: 40.w,
                              child: Container(
                                width: 100.w,
                                height: 100.h,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 3,
                                  ),
                                  image: DecorationImage(
                                    image:
                                        dateRequest.requester.photo != null &&
                                            dateRequest
                                                .requester
                                                .photo!
                                                .isNotEmpty
                                        ? NetworkImage(
                                            dateRequest.requester.photo!,
                                          )
                                        : const AssetImage(
                                                'assets/png/main_user.png',
                                              )
                                              as ImageProvider,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                            Positioned(
                              right: 40.w,
                              child: Container(
                                width: 100.w,
                                height: 100.h,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 3,
                                  ),
                                  image: DecorationImage(
                                    image:
                                        dateRequest.requested.photo != null &&
                                            dateRequest
                                                .requested
                                                .photo!
                                                .isNotEmpty
                                        ? NetworkImage(
                                            dateRequest.requested.photo!,
                                          )
                                        : const AssetImage(
                                                'assets/png/rosie_image.png',
                                              )
                                              as ImageProvider,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 24.h),

                // Request Details Card
                // Container(
                //   decoration: BoxDecoration(
                //     color: const Color(0xFFF5F5F5),
                //     borderRadius: BorderRadius.circular(16.r),
                //   ),
                //   padding: EdgeInsets.all(20.w),
                //   child: Column(
                //     crossAxisAlignment: CrossAxisAlignment.start,
                //     children: [
                //       Text(
                //         'Request Details',
                //         style: TextStyle(
                //           fontSize: 18.sp,
                //           fontFamily: 'Inter',
                //           color: Colors.black,
                //           fontWeight: FontWeight.w700,
                //         ),
                //       ),
                //       SizedBox(height: 20.h),

                //       // Budget
                //       _buildDetailItem(
                //         icon: Icons.attach_money,
                //         title: 'Budget',
                //         value: dateRequest.requesterBudget ?? 'Not specified',
                //       ),
                //       SizedBox(height: 16.h),

                //       // Date & Time Options
                //       _buildSectionTitle('Available Date & Time Options'),
                //       SizedBox(height: 12.h),
                //       if (dateRequest.requesterAvailabilityOptions != null &&
                //           dateRequest.requesterAvailabilityOptions!.isNotEmpty)
                //         ...dateRequest.requesterAvailabilityOptions!.map(
                //           (option) => _buildDateTimeOption(option),
                //         )
                //       else
                //         Text(
                //           'No date/time options provided',
                //           style: TextStyle(
                //             fontSize: 14.sp,
                //             fontFamily: 'Inter',
                //             color: Colors.grey,
                //           ),
                //         ),
                //       SizedBox(height: 16.h),

                //       // Location Options
                //       _buildSectionTitle('Preferred Locations'),
                //       SizedBox(height: 12.h),
                //       if (dateRequest.requesterLocations != null &&
                //           dateRequest.requesterLocations!.isNotEmpty)
                //         ...dateRequest.requesterLocations!.map(
                //           (location) => _buildLocationOption(location),
                //         )
                //       else
                //         Text(
                //           'No location preferences provided',
                //           style: TextStyle(
                //             fontSize: 14.sp,
                //             fontFamily: 'Inter',
                //             color: Colors.grey,
                //           ),
                //         ),
                //     ],
                //   ),
                // ),
                SizedBox(height: 24.h),

                // Accept/Reject buttons (only if awaiting user's response)
                if (isAwaitingMyResponse) ...[
                  CustomButton(
                    bgColor: kPinkyColor,
                    height: 56.h,
                    borderRadius: BorderRadius.circular(15.r),
                    width: double.infinity,
                    onPressed: () {
                      // Navigate to request response flow
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) {
                            context.read<DateRequestBloc>().add(
                              LoadRequestResponseDataEvent(
                                requestId: dateRequest.id,
                                requestedUserId: dateRequest.requester.id,
                              ),
                            );
                            return RequestChooseLocationScreen(
                              dateRequest: dateRequest,
                            );
                          },
                        ),
                      );
                    },
                    child: Text(
                      'Accept & Plan Date',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontFamily: 'Inter',
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  SizedBox(height: 12.h),
                  CustomButton(
                    bgColor: Colors.white,
                    borderColor: const Color(0xFFE0E0E0),
                    height: 56.h,
                    borderRadius: BorderRadius.circular(15.r),
                    width: double.infinity,
                    onPressed: () {
                      _showRejectConfirmation(context);
                    },
                    child: Text(
                      'Reject Request',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontFamily: 'Inter',
                        color: Colors.black,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ] else ...[
                  // Just a close button if not awaiting response
                  CustomButton(
                    bgColor: Colors.white,
                    borderColor: const Color(0xFFE0E0E0),
                    height: 56.h,
                    borderRadius: BorderRadius.circular(15.r),
                    width: double.infinity,
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: Text(
                      'Close',
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontFamily: 'Inter',
                        color: Colors.black,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],

                SizedBox(height: 16.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailItem({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          width: 40.w,
          height: 40.h,
          decoration: BoxDecoration(
            color: kPinkyColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: Icon(icon, color: kPinkyColor, size: 20.sp),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 12.sp,
                  fontFamily: 'Inter',
                  color: Colors.grey,
                  fontWeight: FontWeight.w400,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontFamily: 'Inter',
                  color: Colors.black,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 14.sp,
        fontFamily: 'Inter',
        color: Colors.black87,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildDateTimeOption(DateAvailabilityOption option) {
    final date = DateFormat('yyyy-MM-dd').parse(option.date);
    final formattedDate = DateFormat('EEEE, MMMM d, yyyy').format(date);

    // Format time
    final timeParts = option.time.split(':');
    final hour = int.parse(timeParts[0]);
    final minute = timeParts[1];
    final period = hour >= 12 ? 'PM' : 'AM';
    final hour12 = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    final formattedTime = '$hour12:$minute $period';

    return Container(
      margin: EdgeInsets.only(bottom: 8.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          Icon(Icons.access_time, color: kPinkyColor, size: 20.sp),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  formattedDate,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontFamily: 'Inter',
                    color: Colors.black,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  formattedTime,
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
        ],
      ),
    );
  }

  Widget _buildLocationOption(String location) {
    return Container(
      margin: EdgeInsets.only(bottom: 8.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          Icon(Icons.location_on, color: kPinkyColor, size: 20.sp),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              location,
              style: TextStyle(
                fontSize: 13.sp,
                fontFamily: 'Inter',
                color: Colors.black,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showRejectConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          'Reject Date Request?',
          style: TextStyle(
            fontSize: 18.sp,
            fontFamily: 'Inter',
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'Are you sure you want to reject this date request? This action cannot be undone.',
          style: TextStyle(fontSize: 14.sp, fontFamily: 'Inter'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              'Cancel',
              style: TextStyle(
                fontSize: 14.sp,
                fontFamily: 'Inter',
                color: Colors.grey,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<DateRequestBloc>().add(
                RejectDateRequestEvent(dateRequestId: dateRequest.id),
              );
            },
            child: Text(
              'Reject',
              style: TextStyle(
                fontSize: 14.sp,
                fontFamily: 'Inter',
                color: Colors.red,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
