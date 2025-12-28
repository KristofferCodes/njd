// // lib/features/date/presentation/widgets/location_selector_modal.dart

// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:notjustdating/utils/color.dart';

// import '../../data/models/date_planning_models.dart';
// import '../bloc/date_planning_bloc.dart';

// class LocationSelectorModal extends StatefulWidget {
//   final List<DateLocation> availableLocations;
//   final List<DateLocation> selectedLocations;

//   const LocationSelectorModal({
//     super.key,
//     required this.availableLocations,
//     required this.selectedLocations,
//   });

//   @override
//   State<LocationSelectorModal> createState() => _LocationSelectorModalState();
// }

// class _LocationSelectorModalState extends State<LocationSelectorModal> {
//   DateLocation? _selectedLocation;

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.only(
//           topLeft: Radius.circular(20.r),
//           topRight: Radius.circular(20.r),
//         ),
//       ),
//       padding: EdgeInsets.all(24.w),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Select a location',
//             style: TextStyle(
//               fontSize: 20.sp,
//               fontFamily: 'Inter',
//               fontWeight: FontWeight.w700,
//               color: Colors.black,
//             ),
//           ),
//           SizedBox(height: 8.h),
//           Text(
//             "Select countries and state you'll like for your date",
//             style: TextStyle(
//               fontSize: 14.sp,
//               fontFamily: 'Inter',
//               fontWeight: FontWeight.w400,
//               color: Colors.black87,
//             ),
//           ),
//           SizedBox(height: 24.h),

//           // Country dropdown (Fixed to show current locations)
//           Text(
//             'Country*',
//             style: TextStyle(
//               fontSize: 14.sp,
//               fontFamily: 'Inter',
//               fontWeight: FontWeight.w500,
//               color: Colors.black,
//             ),
//           ),
//           SizedBox(height: 8.h),
//           Container(
//             width: double.infinity,
//             padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
//             decoration: BoxDecoration(
//               color: const Color(0xFFF5F5F5),
//               borderRadius: BorderRadius.circular(12.r),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text(
//                   'Nigeria', // Based on your locations data
//                   style: TextStyle(
//                     fontSize: 16.sp,
//                     fontFamily: 'Inter',
//                     fontWeight: FontWeight.w400,
//                     color: Colors.black87,
//                   ),
//                 ),
//                 Icon(
//                   Icons.keyboard_arrow_down,
//                   size: 24.sp,
//                   color: Colors.black54,
//                 ),
//               ],
//             ),
//           ),
//           SizedBox(height: 16.h),

//           // City dropdown
//           Text(
//             'City*',
//             style: TextStyle(
//               fontSize: 14.sp,
//               fontFamily: 'Inter',
//               fontWeight: FontWeight.w500,
//               color: Colors.black,
//             ),
//           ),
//           SizedBox(height: 8.h),
//           Container(
//             width: double.infinity,
//             padding: EdgeInsets.symmetric(horizontal: 16.w),
//             decoration: BoxDecoration(
//               color: const Color(0xFFF5F5F5),
//               borderRadius: BorderRadius.circular(12.r),
//             ),
//             child: DropdownButtonHideUnderline(
//               child: DropdownButton<DateLocation>(
//                 value: _selectedLocation,
//                 hint: Text(
//                   'Select city',
//                   style: TextStyle(
//                     fontSize: 16.sp,
//                     fontFamily: 'Inter',
//                     fontWeight: FontWeight.w400,
//                     color: Colors.black54,
//                   ),
//                 ),
//                 isExpanded: true,
//                 icon: Icon(
//                   Icons.keyboard_arrow_down,
//                   size: 24.sp,
//                   color: Colors.black54,
//                 ),
//                 items: widget.availableLocations
//                     .map((location) {
//                       // Don't show already selected locations
//                       final isAlreadySelected = widget.selectedLocations.any(
//                         (loc) => loc.id == location.id,
//                       );

//                       if (isAlreadySelected) return null;

//                       return DropdownMenuItem<DateLocation>(
//                         value: location,
//                         child: Text(
//                           location.name,
//                           style: TextStyle(
//                             fontSize: 16.sp,
//                             fontFamily: 'Inter',
//                             fontWeight: FontWeight.w400,
//                             color: Colors.black87,
//                           ),
//                         ),
//                       );
//                     })
//                     .whereType<DropdownMenuItem<DateLocation>>()
//                     .toList(),
//                 onChanged: (location) {
//                   setState(() {
//                     _selectedLocation = location;
//                   });
//                 },
//               ),
//             ),
//           ),
//           SizedBox(height: 32.h),

//           // Set Location Button
//           GestureDetector(
//             onTap: _selectedLocation != null
//                 ? () {
//                     context.read<DatePlanningBloc>().add(
//                       AddLocationEvent(location: _selectedLocation!),
//                     );
//                     Navigator.pop(context);
//                   }
//                 : null,
//             child: Container(
//               width: double.infinity,
//               height: 56.h,
//               decoration: BoxDecoration(
//                 color: _selectedLocation != null
//                     ? kPinkyColor
//                     : Colors.grey[300],
//                 borderRadius: BorderRadius.circular(12.r),
//               ),
//               child: Center(
//                 child: Text(
//                   'Set Location',
//                   style: TextStyle(
//                     fontSize: 16.sp,
//                     fontFamily: 'Inter',
//                     fontWeight: FontWeight.w600,
//                     color: _selectedLocation != null
//                         ? Colors.white
//                         : Colors.grey[600],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
