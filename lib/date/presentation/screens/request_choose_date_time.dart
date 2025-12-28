// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:intl/intl.dart';
// import 'package:notjustdating/auth/presentation/widgets/app_appbar.dart';
// import 'package:notjustdating/utils/color.dart';

// import '../../data/models/date_models.dart';
// import '../bloc/date_bloc.dart';
// import 'request_make_payment.dart';

// class RequestChooseDateTimeScreen extends StatelessWidget {
//   final DateRequest dateRequest;

//   const RequestChooseDateTimeScreen({super.key, required this.dateRequest});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: OfWhichAppBar(titleText: 'Choose Date & Time'),
//       body: BlocBuilder<DateRequestBloc, DateRequestState>(
//         builder: (context, state) {
//           if (state is! DateResponsePlanningState) {
//             return const Center(
//               child: CircularProgressIndicator(color: kPinkyColor),
//             );
//           }

//           return Padding(
//             padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 if (dateRequest.requesterAvailabilityOptions != null &&
//                     dateRequest.requesterAvailabilityOptions!.isNotEmpty) ...[
//                   Container(
//                     padding: EdgeInsets.all(16.w),
//                     decoration: BoxDecoration(
//                       color: kPinkyColor.withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(12.r),
//                     ),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Row(
//                           children: [
//                             Icon(
//                               Icons.info_outline,
//                               color: kPinkyColor,
//                               size: 20.sp,
//                             ),
//                             SizedBox(width: 8.w),
//                             Text(
//                               'Their availability options:',
//                               style: TextStyle(
//                                 fontSize: 13.sp,
//                                 fontFamily: 'Inter',
//                                 fontWeight: FontWeight.w600,
//                                 color: kPinkyColor,
//                               ),
//                             ),
//                           ],
//                         ),
//                         SizedBox(height: 12.h),
//                         ...dateRequest.requesterAvailabilityOptions!.map((
//                           option,
//                         ) {
//                           final date = DateFormat(
//                             'yyyy-MM-dd',
//                           ).parse(option.date);
//                           final formattedDate = DateFormat(
//                             'EEE, MMM d, yyyy',
//                           ).format(date);
//                           return Padding(
//                             padding: EdgeInsets.only(bottom: 6.h),
//                             child: Text(
//                               '• $formattedDate at ${option.time}',
//                               style: TextStyle(
//                                 fontSize: 12.sp,
//                                 fontFamily: 'Inter',
//                                 color: kPinkyColor.withOpacity(0.9),
//                               ),
//                             ),
//                           );
//                         }).toList(),
//                       ],
//                     ),
//                   ),
//                   SizedBox(height: 24.h),
//                 ],

//                 Text(
//                   'Your date & time options',
//                   style: TextStyle(
//                     fontSize: 24.sp,
//                     fontFamily: 'Inter',
//                     fontWeight: FontWeight.w700,
//                   ),
//                 ),
//                 SizedBox(height: 8.h),
//                 Text(
//                   'Set your availability for this date',
//                   style: TextStyle(
//                     fontSize: 14.sp,
//                     fontFamily: 'Inter',
//                     color: Colors.black87,
//                   ),
//                 ),
//                 SizedBox(height: 24.h),

//                 GestureDetector(
//                   onTap: state.selectedDateTimes.length < 3
//                       ? () => _showDateTimePicker(context)
//                       : null,
//                   child: Container(
//                     padding: EdgeInsets.symmetric(
//                       horizontal: 20.w,
//                       vertical: 16.h,
//                     ),
//                     decoration: BoxDecoration(
//                       color: Color(0xFFF5F5F5),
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
//                             color: Colors.black54,
//                           ),
//                         ),
//                         Icon(Icons.add, size: 24.sp, color: kPinkyColor),
//                       ],
//                     ),
//                   ),
//                 ),
//                 SizedBox(height: 24.h),

//                 Text(
//                   'Selected date & time',
//                   style: TextStyle(
//                     fontSize: 18.sp,
//                     fontFamily: 'Inter',
//                     fontWeight: FontWeight.w600,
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
//                               color: Colors.grey,
//                             ),
//                           ),
//                         )
//                       : ListView.separated(
//                           itemCount: state.selectedDateTimes.length,
//                           separatorBuilder: (_, __) => SizedBox(height: 12.h),
//                           itemBuilder: (context, index) {
//                             final dateTime = state.selectedDateTimes[index];
//                             final date = DateFormat(
//                               'yyyy-MM-dd',
//                             ).parse(dateTime['date']!);
//                             final formattedDate = DateFormat(
//                               'do MMMM, yyyy, EEEE',
//                             ).format(date);

//                             final timeParts = dateTime['time']!.split(':');
//                             final hour = int.parse(timeParts[0]);
//                             final minute = timeParts[1];
//                             final period = hour >= 12 ? 'PM' : 'AM';
//                             final hour12 = hour > 12
//                                 ? hour - 12
//                                 : (hour == 0 ? 12 : hour);
//                             final formattedTime = '$hour12:$minute $period';

//                             return Container(
//                               padding: EdgeInsets.all(16.w),
//                               decoration: BoxDecoration(
//                                 color: Colors.white,
//                                 borderRadius: BorderRadius.circular(12.r),
//                                 border: Border.all(color: Color(0xFFE0E0E0)),
//                               ),
//                               child: Row(
//                                 children: [
//                                   Container(
//                                     width: 60.w,
//                                     height: 60.h,
//                                     decoration: BoxDecoration(
//                                       color: Color(0xFFFFF0F3),
//                                       borderRadius: BorderRadius.circular(8.r),
//                                     ),
//                                     child: Icon(
//                                       Icons.calendar_today,
//                                       color: kPinkyColor,
//                                       size: 30.sp,
//                                     ),
//                                   ),
//                                   SizedBox(width: 12.w),
//                                   Expanded(
//                                     child: Column(
//                                       crossAxisAlignment:
//                                           CrossAxisAlignment.start,
//                                       children: [
//                                         Text(
//                                           formattedTime,
//                                           style: TextStyle(
//                                             fontSize: 16.sp,
//                                             fontFamily: 'Inter',
//                                             fontWeight: FontWeight.w600,
//                                           ),
//                                         ),
//                                         SizedBox(height: 4.h),
//                                         Text(
//                                           formattedDate,
//                                           style: TextStyle(
//                                             fontSize: 12.sp,
//                                             fontFamily: 'Inter',
//                                             color: Colors.grey,
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                   GestureDetector(
//                                     onTap: () =>
//                                         context.read<DateRequestBloc>().add(
//                                           RemoveDateTimeOptionEvent(
//                                             date: dateTime['date']!,
//                                             time: dateTime['time']!,
//                                           ),
//                                         ),
//                                     child: Icon(
//                                       Icons.delete_outline,
//                                       color: kPinkyColor,
//                                       size: 20.sp,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             );
//                           },
//                         ),
//                 ),

//                 GestureDetector(
//                   onTap: state.canProceedFromDateTime
//                       ? () => Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder: (_) => RequestMakePaymentScreen(
//                               dateRequest: dateRequest,
//                             ),
//                           ),
//                         )
//                       : null,
//                   child: Container(
//                     width: double.infinity,
//                     height: 56.h,
//                     margin: EdgeInsets.symmetric(vertical: 16.h),
//                     decoration: BoxDecoration(
//                       color: state.canProceedFromDateTime
//                           ? kPinkyColor
//                           : Colors.grey[300],
//                       borderRadius: BorderRadius.circular(12.r),
//                     ),
//                     child: Center(
//                       child: Text(
//                         'Next',
//                         style: TextStyle(
//                           fontSize: 16.sp,
//                           fontWeight: FontWeight.w600,
//                           color: state.canProceedFromDateTime
//                               ? Colors.white
//                               : Colors.grey[600],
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

//   void _showDateTimePicker(BuildContext context) async {
//     final date = await showDatePicker(
//       context: context,
//       initialDate: DateTime.now().add(Duration(days: 1)),
//       firstDate: DateTime.now(),
//       lastDate: DateTime.now().add(Duration(days: 365)),
//     );

//     if (date != null && context.mounted) {
//       final time = await showTimePicker(
//         context: context,
//         initialTime: TimeOfDay.now(),
//       );

//       if (time != null && context.mounted) {
//         final formattedDate = DateFormat('yyyy-MM-dd').format(date);
//         final formattedTime =
//             '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

//         context.read<DateRequestBloc>().add(
//           AddDateTimeOptionEvent(date: formattedDate, time: formattedTime),
//         );
//       }
//     }
//   }
// }
