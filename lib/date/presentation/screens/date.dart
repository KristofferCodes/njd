import 'package:flutter/material.dart';

// lib/features/dates/presentation/screens/my_dates_screen.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../auth/presentation/widgets/custom_btn.dart';
import '../../data/models/date_models.dart';
import '../bloc/date_bloc.dart';
import 'request_date_screen.dart';
import 'upcoming_date_screen.dart';

class Date extends HookWidget {
  const Date({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedTab = useState<String>('upcoming');

    useEffect(() {
      // Fetch date requests on screen load
      context.read<DateRequestBloc>().add(
        FetchDateRequestsEvent(filter: selectedTab.value),
      );
      return null;
    }, []);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        // leading: IconButton(
        //   icon: const Icon(Icons.arrow_back, color: Colors.black),
        //   onPressed: () => Navigator.of(context).pop(),
        // ),
        title: Text(
          'My Dates',
          style: TextStyle(
            fontSize: 18.sp,
            fontFamily: 'Inter',
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: false,
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          // Tab Bar
          Container(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
            child: Row(
              children: [
                // Upcoming Tab
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      if (selectedTab.value != 'upcoming') {
                        selectedTab.value = 'upcoming';
                        context.read<DateRequestBloc>().add(
                          SwitchDateTabEvent(status: 'approved'),
                        );
                      }
                    },
                    child: Column(
                      children: [
                        Text(
                          'Upcoming',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontFamily: 'Inter',
                            color: selectedTab.value == 'upcoming'
                                ? const Color(0xFFEC5873)
                                : Colors.grey,
                            fontWeight: selectedTab.value == 'upcoming'
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Container(
                          height: 3.h,
                          decoration: BoxDecoration(
                            color: selectedTab.value == 'upcoming'
                                ? const Color(0xFFEC5873)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(2.r),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(width: 20.w),

                // Request Tab
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      if (selectedTab.value != 'request') {
                        selectedTab.value = 'request';
                        context.read<DateRequestBloc>().add(
                          SwitchDateTabEvent(status: 'pending'),
                        );
                      }
                    },
                    child: Column(
                      children: [
                        Text(
                          'Request',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontFamily: 'Inter',
                            color: selectedTab.value == 'request'
                                ? const Color(0xFFEC5873)
                                : Colors.grey,
                            fontWeight: selectedTab.value == 'request'
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Container(
                          height: 3.h,
                          decoration: BoxDecoration(
                            color: selectedTab.value == 'request'
                                ? const Color(0xFFEC5873)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(2.r),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Divider
          //const Divider(height: 1, thickness: 1, color: Color(0xFFE0E0E0)),

          // Content
          Expanded(
            child: BlocBuilder<DateRequestBloc, DateRequestState>(
              builder: (context, state) {
                if (state is DateRequestLoadingState) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFFEC5873)),
                  );
                }

                if (state is DateRequestErrorState) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Error loading dates',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontFamily: 'Inter',
                            color: Colors.black,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 10.h),
                        Text(
                          state.error,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontFamily: 'Inter',
                            color: Colors.grey,
                            fontWeight: FontWeight.w400,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 20.h),
                        ElevatedButton(
                          onPressed: () {
                            context.read<DateRequestBloc>().add(
                              FetchDateRequestsEvent(filter: selectedTab.value),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFEC5873),
                          ),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                if (state is DateRequestLoadedState) {
                  if (state.dateRequests.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 60.w,
                            color: Colors.grey,
                          ),
                          SizedBox(height: 16.h),
                          Text(
                            state.currentFilter == 'upcoming'
                                ? 'No upcoming dates'
                                : 'No date requests',
                            style: TextStyle(
                              fontSize: 18.sp,
                              fontFamily: 'Inter',
                              color: Colors.black,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: 8.h),
                          Text(
                            state.currentFilter == 'upcoming'
                                ? 'Your upcoming dates will appear here'
                                : 'Date requests will appear here',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontFamily: 'Inter',
                              color: Colors.grey,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () async {
                      context.read<DateRequestBloc>().add(
                        RefreshDateRequestsEvent(filter: selectedTab.value),
                      );
                      await Future.delayed(const Duration(seconds: 1));
                    },
                    child: ListView.builder(
                      padding: EdgeInsets.all(16.w),
                      itemCount: state.dateRequests.length,
                      itemBuilder: (context, index) {
                        final dateRequest = state.dateRequests[index];
                        return _buildDateCard(
                          context,
                          dateRequest,
                          selectedTab.value,
                        );
                      },
                    ),
                  );
                }

                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateCard(
    BuildContext context,
    DateRequest dateRequest,
    String currentTab,
  ) {
    // Determine if this is in the request tab
    final isRequestTab = currentTab == 'request';

    // Use approval details if available, otherwise use first availability option
    final displayDate =
        dateRequest.date ??
        (dateRequest.requesterAvailabilityOptions?.isNotEmpty == true
            ? dateRequest.requesterAvailabilityOptions!.first.date
            : null) ??
        'TBD';
    final displayTime =
        dateRequest.time ??
        dateRequest.requesterAvailabilityOptions?.firstOrNull?.time ??
        'TBD';

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: const Color(0xffEC5873),
        borderRadius: BorderRadius.circular(20.r),
        gradient: const LinearGradient(
          colors: [Color(0xFFEC5873), Color(0xff475BD8)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        image: const DecorationImage(
          image: AssetImage('assets/png/pattern.png'),
          fit: BoxFit.cover,
        ),
      ),
      padding: EdgeInsets.all(20.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            decoration: BoxDecoration(
              color:
                  dateRequest.status == 'pending' ||
                      dateRequest.status == 'Pending'
                  ? Colors.yellowAccent.withOpacity(0.2)
                  : dateRequest.status == 'declined' ||
                        dateRequest.status == 'Declined'
                  ? Colors.redAccent.withOpacity(0.2)
                  : Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(
              'status: ${dateRequest.status}',
              style: TextStyle(
                color:
                    dateRequest.status == 'pending' ||
                        dateRequest.status == 'Pending'
                    ? Colors.yellowAccent
                    : dateRequest.status == 'declined' ||
                          dateRequest.status == 'Declined'
                    ? Colors.redAccent
                    : Colors.white,
                fontSize: 13.sp,
                fontFamily: "Inter",
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(height: 16.h),
          // Status message for request tab
          if (isRequestTab && dateRequest.statusActionMessage != null) ...[
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                dateRequest.statusActionMessage!,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13.sp,
                  fontFamily: "Inter",
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 16.h),
          ],

          // Date and Time Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Date',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.sp,
                      fontFamily: "Inter",
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    displayDate,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.sp,
                      fontFamily: "Inter",
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Column(
                children: [
                  Text(
                    'Time',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.sp,
                      fontFamily: "Inter",
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    displayTime,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14.sp,
                      fontFamily: "Inter",
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          Divider(color: Colors.white.withOpacity(0.3)),

          SizedBox(height: 12.h),

          Text(
            isRequestTab
                ? 'Date Request from\n${dateRequest.requester.fullName?.split(' ').first ?? 'them'}?'
                : 'Ready to go on a Date\nwith ${dateRequest.partner.fullName?.split(' ').first ?? 'them'}?',
            style: TextStyle(
              color: Colors.white,
              fontSize: 26.sp,
              fontFamily: "Inter",
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),

          SizedBox(height: 30.h),

          // Overlapping images with cheers icon
          SizedBox(
            height: 112.h,
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 30.w,
                  child: Container(
                    width: 112.w,
                    height: 112.h,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      image: DecorationImage(
                        image:
                            dateRequest.requester.photo != null &&
                                dateRequest.requester.photo!.isNotEmpty
                            ? NetworkImage(dateRequest.requester.photo!)
                            : const AssetImage('assets/png/main_user.png')
                                  as ImageProvider,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  right: 30.w,
                  child: Container(
                    width: 112.w,
                    height: 112.h,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                      image: DecorationImage(
                        image:
                            dateRequest.requested.photo != null &&
                                dateRequest.requested.photo!.isNotEmpty
                            ? NetworkImage(dateRequest.requested.photo!)
                            : const AssetImage('assets/png/rosie_image.png')
                                  as ImageProvider,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  child: Container(
                    width: 79.w,
                    height: 79.h,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      image: DecorationImage(
                        image: AssetImage('assets/png/cheers.png'),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 30.h),

          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: CustomButton(
              bgColor: Colors.white,
              height: 59.h,
              borderRadius: BorderRadius.circular(15.r),
              width: MediaQuery.of(context).size.width,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => isRequestTab
                        ? RequestDateScreen(dateRequest: dateRequest)
                        : UpcomingDateScreen(dateRequest: dateRequest),
                  ),
                );
              },
              child: Text(
                isRequestTab ? "View Request Details" : "View your Date",
                style: TextStyle(
                  fontSize: 16.sp,
                  color: const Color(0xFFEC5873),
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserAvatar({required String name, String? photo}) {
    return Column(
      children: [
        Container(
          width: 60.w,
          height: 60.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFF7C5CCC),
            border: Border.all(color: Colors.white, width: 3),
            image: photo != null
                ? DecorationImage(image: NetworkImage(photo), fit: BoxFit.cover)
                : null,
          ),
          child: photo == null
              ? Center(
                  child: Text(
                    name.isNotEmpty ? name[0].toUpperCase() : 'U',
                    style: TextStyle(
                      fontSize: 24.sp,
                      fontFamily: 'Inter',
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
              : null,
        ),
        SizedBox(height: 8.h),
        Text(
          name,
          style: TextStyle(
            fontSize: 14.sp,
            fontFamily: 'Inter',
            color: Colors.white,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
