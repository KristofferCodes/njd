// // lib/features/date/presentation/screens/choose_location_screen.dart

// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:notjustdating/auth/presentation/widgets/app_appbar.dart';
// import 'package:notjustdating/utils/color.dart';

// import '../../../feed/data/models/feed_models.dart';
// import '../../data/models/date_planning_models.dart';
// import '../bloc/date_planning_bloc.dart';
// import '../widgets/locator_modal.dart';
// import 'choose_budget_screen.dart';

// class ChooseLocationScreen extends StatelessWidget {
//   final FeedUser matchedUser;

//   const ChooseLocationScreen({super.key, required this.matchedUser});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       appBar: OfWhichAppBar(titleText: 'Plan a Date'),
//       body: BlocConsumer<DatePlanningBloc, DatePlanningState>(
//         listener: (context, state) {
//           if (state is DatePlanningError) {
//             ScaffoldMessenger.of(context).showSnackBar(
//               SnackBar(
//                 content: Text(state.message),
//                 backgroundColor: Colors.red,
//               ),
//             );
//           }
//         },
//         builder: (context, state) {
//           if (state is DatePlanningLoading) {
//             return const Center(
//               child: CircularProgressIndicator(color: kSecondaryColor),
//             );
//           }

//           if (state is! DatePlanningDataLoaded) {
//             return const Center(child: Text('Loading...'));
//           }

//           return Padding(
//             padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   'Choose your location',
//                   style: TextStyle(
//                     fontSize: 24.sp,
//                     fontFamily: 'Inter',
//                     fontWeight: FontWeight.w700,
//                     color: Colors.black,
//                   ),
//                 ),
//                 SizedBox(height: 8.h),
//                 Text(
//                   "Let's find your unforgettable date, choose three(3) location you'll love the date to hold.",
//                   style: TextStyle(
//                     fontSize: 14.sp,
//                     fontFamily: 'Inter',
//                     fontWeight: FontWeight.w400,
//                     color: Colors.black87,
//                   ),
//                 ),
//                 SizedBox(height: 24.h),

//                 // Add Location Button
//                 GestureDetector(
//                   onTap: state.selectedLocations.length < 3
//                       ? () {
//                           _showLocationSelector(context, state);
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
//                           'Add a Location',
//                           style: TextStyle(
//                             fontSize: 16.sp,
//                             fontFamily: 'Inter',
//                             fontWeight: FontWeight.w400,
//                             color: Colors.black87,
//                           ),
//                         ),
//                         Icon(Icons.add, size: 24.sp, color: kSecondaryColor),
//                       ],
//                     ),
//                   ),
//                 ),
//                 SizedBox(height: 24.h),

//                 // Selected Locations
//                 Text(
//                   'Selected locations',
//                   style: TextStyle(
//                     fontSize: 18.sp,
//                     fontFamily: 'Inter',
//                     fontWeight: FontWeight.w600,
//                     color: Colors.black,
//                   ),
//                 ),
//                 SizedBox(height: 16.h),

//                 Expanded(
//                   child: state.selectedLocations.isEmpty
//                       ? Center(
//                           child: Text(
//                             'No locations selected yet',
//                             style: TextStyle(
//                               fontSize: 14.sp,
//                               fontFamily: 'Inter',
//                               color: Colors.grey,
//                             ),
//                           ),
//                         )
//                       : ListView.separated(
//                           itemCount: state.selectedLocations.length,
//                           separatorBuilder: (context, index) =>
//                               SizedBox(height: 12.h),
//                           itemBuilder: (context, index) {
//                             final location = state.selectedLocations[index];
//                             return _buildLocationCard(context, location);
//                           },
//                         ),
//                 ),

//                 // Next Button
//                 Padding(
//                   padding: EdgeInsets.symmetric(vertical: 16.h),
//                   child: GestureDetector(
//                     onTap: state.canProceedFromLocations
//                         ? () {
//                             Navigator.push(
//                               context,
//                               MaterialPageRoute(
//                                 builder: (context) => BlocProvider.value(
//                                   value: context.read<DatePlanningBloc>(),
//                                   child: ChooseBudgetScreen(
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
//                         color: state.canProceedFromLocations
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
//                             color: state.canProceedFromLocations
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

//   Widget _buildLocationCard(BuildContext context, DateLocation location) {
//     return Container(
//       padding: EdgeInsets.all(12.w),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(12.r),
//         border: Border.all(color: const Color(0xFFE0E0E0), width: 1.w),
//       ),
//       child: Row(
//         children: [
//           // Map thumbnail placeholder
//           Container(
//             width: 60.w,
//             height: 60.h,
//             decoration: BoxDecoration(
//               color: Colors.grey[200],
//               borderRadius: BorderRadius.circular(8.r),
//             ),
//             child: Icon(Icons.location_on, color: kSecondaryColor, size: 30.sp),
//           ),
//           SizedBox(width: 12.w),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   location.name,
//                   style: TextStyle(
//                     fontSize: 16.sp,
//                     fontFamily: 'Inter',
//                     fontWeight: FontWeight.w600,
//                     color: Colors.black,
//                   ),
//                 ),
//                 SizedBox(height: 4.h),
//                 Text(
//                   location.name,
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
//                 RemoveLocationEvent(locationId: location.id),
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
//                 color: kSecondaryColor,
//                 size: 20.sp,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showLocationSelector(
//     BuildContext context,
//     DatePlanningDataLoaded state,
//   ) {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (modalContext) => BlocProvider.value(
//         value: context.read<DatePlanningBloc>(),
//         child: LocationSelectorModal(
//           availableLocations: state.availableLocations,
//           selectedLocations: state.selectedLocations,
//         ),
//       ),
//     );
//   }
// }
