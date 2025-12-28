// // lib/features/date/presentation/screens/choose_datetime_screen.dart

// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:intl/intl.dart';
// import 'package:notjustdating/auth/presentation/widgets/app_appbar.dart';
// import 'package:notjustdating/utils/color.dart';

// import '../../../feed/data/models/feed_models.dart';
// import '../../data/models/date_planning_models.dart';
// import '../bloc/date_planning_bloc.dart';
// import '../widgets/date_time_picker.dart';
// import '../widgets/make_payment_screen.dart';

// class ChooseDateTimeScreen extends StatelessWidget {
//   final FeedUser matchedUser;

//   const ChooseDateTimeScreen({super.key, required this.matchedUser});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: OfWhichAppBar(titleText: 'Plan a Date'),
//       body: BlocBuilder<DatePlanningBloc, DatePlanningState>(
//         builder: (context, state) {
//           if (state is! DatePlanningDataLoaded) {
//             return const Center(
//               child: CircularProgressIndicator(color: kPinkyColor),
//             );
//           }

//           return Padding(
//             padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   'Choose date and time',
//                   style: TextStyle(
//                     fontSize: 24.sp,
//                     fontFamily: 'Inter',
//                     fontWeight: FontWeight.w700,
//                     color: Colors.black,
//                   ),
//                 ),
//                 SizedBox(height: 8.h),
//                 Text(
//                   'Set your availability for your date',
//                   style: TextStyle(
//                     fontSize: 14.sp,
//                     fontFamily: 'Inter',
//                     fontWeight: FontWeight.w400,
//                     color: Colors.black87,
//                   ),
//                 ),
//                 SizedBox(height: 24.h),

//                 // Add Date & Time Button
//                 GestureDetector(
//                   onTap: state.selectedDateTimes.length < 3
//                       ? () {
//                           _showDateTimePicker(context, state);
//                         }
//                       : null,
//                   child: Container(
//                     width: double.infinity,
//                     padding: EdgeInsets.symmetric(
//                       horizontal: 20.w,
//                       vertical: 16.h,
//                     ),
//                     decoration: BoxDecoration(
//                       color: const Color(0xFFF5F5F5),
//                       borderRadius: BorderRadius.circular(12.r),
//                     ),
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Text(
//                           '-select date & time',
//                           style: TextStyle(
//                             fontSize: 16.sp,
//                             fontFamily: 'Inter',
//                             fontWeight: FontWeight.w400,
//                             color: Colors.black54,
//                           ),
//                         ),
//                         Icon(Icons.add, size: 24.sp, color: kPinkyColor),
//                       ],
//                     ),
//                   ),
//                 ),
//                 SizedBox(height: 24.h),

//                 // Selected Date & Time
//                 Text(
//                   'Selected date & time',
//                   style: TextStyle(
//                     fontSize: 18.sp,
//                     fontFamily: 'Inter',
//                     fontWeight: FontWeight.w600,
//                     color: Colors.black,
//                   ),
//                 ),
//                 SizedBox(height: 16.h),

//                 Expanded(
//                   child: state.selectedDateTimes.isEmpty
//                       ? Center(
//                           child: Text(
//                             'No date & time selected yet',
//                             style: TextStyle(
//                               fontSize: 14.sp,
//                               fontFamily: 'Inter',
//                               color: Colors.grey,
//                             ),
//                           ),
//                         )
//                       : ListView.separated(
//                           itemCount: state.selectedDateTimes.length,
//                           separatorBuilder: (context, index) =>
//                               SizedBox(height: 12.h),
//                           itemBuilder: (context, index) {
//                             final dateTime = state.selectedDateTimes[index];
//                             return _buildDateTimeCard(context, dateTime);
//                           },
//                         ),
//                 ),

//                 // Next Button
//                 Padding(
//                   padding: EdgeInsets.symmetric(vertical: 16.h),
//                   child: GestureDetector(
//                     onTap: state.canProceedFromDateTime
//                         ? () {
//                             Navigator.push(
//                               context,
//                               MaterialPageRoute(
//                                 builder: (context) => BlocProvider.value(
//                                   value: context.read<DatePlanningBloc>(),
//                                   child: MakePaymentScreen(
//                                     matchedUser: matchedUser,
//                                   ),
//                                 ),
//                               ),
//                             );
//                           }
//                         : null,
//                     child: Container(
//                       width: double.infinity,
//                       height: 56.h,
//                       decoration: BoxDecoration(
//                         color: state.canProceedFromDateTime
//                             ? kPinkyColor
//                             : Colors.grey[300],
//                         borderRadius: BorderRadius.circular(12.r),
//                       ),
//                       child: Center(
//                         child: Text(
//                           'Next',
//                           style: TextStyle(
//                             fontSize: 16.sp,
//                             fontFamily: 'Inter',
//                             fontWeight: FontWeight.w600,
//                             color: state.canProceedFromDateTime
//                                 ? Colors.white
//                                 : Colors.grey[600],
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           );
//         },
//       ),
//     );
//   }

//   Widget _buildDateTimeCard(BuildContext context, DateTimeOption dateTime) {
//     // Parse the date and time
//     final date = DateFormat('yyyy-MM-dd').parse(dateTime.date);
//     final formattedDate = DateFormat('do MMMM, yyyy, EEEE').format(date);

//     // Format time (assuming it's in HH:mm format)
//     final timeParts = dateTime.time.split(':');
//     final hour = int.parse(timeParts[0]);
//     final minute = timeParts[1];
//     final period = hour >= 12 ? 'PM' : 'AM';
//     final hour12 = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
//     final formattedTime = '$hour12:$minute $period (GMT+1)';

//     return Container(
//       padding: EdgeInsets.all(16.w),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12.r),
//         border: Border.all(color: const Color(0xFFE0E0E0), width: 1.w),
//       ),
//       child: Row(
//         children: [
//           // Calendar icon
//           Container(
//             width: 60.w,
//             height: 60.h,
//             decoration: BoxDecoration(
//               color: const Color(0xFFFFF0F3),
//               borderRadius: BorderRadius.circular(8.r),
//             ),
//             child: Center(
//               child: Image.asset(
//                 'assets/png/date_and_time.png',
//                 width: 30.w,
//                 height: 30.h,
//                 errorBuilder: (context, error, stack) {
//                   return Icon(
//                     Icons.calendar_today,
//                     color: kPinkyColor,
//                     size: 30.sp,
//                   );
//                 },
//               ),
//             ),
//           ),
//           SizedBox(width: 12.w),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   formattedTime,
//                   style: TextStyle(
//                     fontSize: 16.sp,
//                     fontFamily: 'Inter',
//                     fontWeight: FontWeight.w600,
//                     color: Colors.black,
//                   ),
//                 ),
//                 SizedBox(height: 4.h),
//                 Text(
//                   formattedDate,
//                   style: TextStyle(
//                     fontSize: 12.sp,
//                     fontFamily: 'Inter',
//                     fontWeight: FontWeight.w400,
//                     color: Colors.grey,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           GestureDetector(
//             onTap: () {
//               context.read<DatePlanningBloc>().add(
//                 RemoveDateTimeEvent(date: dateTime.date, time: dateTime.time),
//               );
//             },
//             child: Container(
//               width: 36.w,
//               height: 36.h,
//               decoration: BoxDecoration(
//                 color: const Color(0xFFFFF0F3),
//                 shape: BoxShape.circle,
//               ),
//               child: Icon(
//                 Icons.delete_outline,
//                 color: kPinkyColor,
//                 size: 20.sp,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showDateTimePicker(BuildContext context, DatePlanningDataLoaded state) {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (modalContext) => BlocProvider.value(
//         value: context.read<DatePlanningBloc>(),
//         child: const DateTimePickerModal(),
//       ),
//     );
//   }
// }
