// lib/features/date/presentation/widgets/location_datetime_selector_modal.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:notjustdating/utils/color.dart';

import '../../data/models/date_planning_models.dart';
import '../bloc/date_planning_bloc.dart';
import '../bloc/date_planning_event.dart';
import 'date_time_picker.dart';

class LocationDateTimeSelectorModal extends StatefulWidget {
  final List<DateLocation> availableLocations;
  final List<LocationDateTimeSelection> selectedLocationDateTimes;

  const LocationDateTimeSelectorModal({
    super.key,
    required this.availableLocations,
    required this.selectedLocationDateTimes,
  });

  @override
  State<LocationDateTimeSelectorModal> createState() =>
      _LocationDateTimeSelectorModalState();
}

class _LocationDateTimeSelectorModalState
    extends State<LocationDateTimeSelectorModal> {
  DateLocation? selectedLocation;
  String? selectedDate;
  String? selectedTime;

  // Get available locations (excluding already selected ones)
  List<DateLocation> get availableLocations {
    return widget.availableLocations.where((location) {
      // Don't show already selected locations
      final isAlreadySelected = widget.selectedLocationDateTimes.any(
        (selection) => selection.location.id == location.id,
      );
      return !isAlreadySelected;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.8,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            margin: EdgeInsets.only(top: 12.h, bottom: 8.h),
            width: 40.w,
            height: 4.h,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),

          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    'Select a location',
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    "Select the location you'd like for your date",
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w400,
                      color: Colors.black.withOpacity(0.6),
                    ),
                  ),
                  SizedBox(height: 24.h),

                  // Location Dropdown
                  Text(
                    'Location*',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F8F8),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: Colors.grey[200]!, width: 1.w),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<DateLocation>(
                        value: selectedLocation,
                        hint: Text(
                          availableLocations.isEmpty
                              ? 'No more locations available'
                              : 'Select Location',
                          style: TextStyle(
                            fontSize: 14.sp,
                            color: Colors.grey[600],
                            fontFamily: 'Inter',
                          ),
                        ),
                        isExpanded: true,
                        icon: Icon(
                          Icons.keyboard_arrow_down,
                          color: Colors.black54,
                          size: 20.sp,
                        ),
                        onChanged: availableLocations.isEmpty
                            ? null
                            : (value) {
                                setState(() {
                                  selectedLocation = value;
                                });
                              },
                        items: availableLocations.map((location) {
                          return DropdownMenuItem<DateLocation>(
                            value: location,
                            child: Text(
                              location.name,
                              style: TextStyle(
                                fontSize: 14.sp,
                                color: Colors.black,
                                fontFamily: 'Inter',
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),

                  SizedBox(height: 24.h),

                  // Date/Time Notice
                  Container(
                    padding: EdgeInsets.all(12.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8F8F8),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Date/Time Notice',
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'Provide the date and time for your date.',
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w400,
                            color: Colors.black.withOpacity(0.6),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 20.h),

                  // Date and Time Row
                  Row(
                    children: [
                      // Select Date & Time Button
                      Expanded(
                        child: GestureDetector(
                          onTap: () async {
                            // Open the date time picker modal
                            final result =
                                await showModalBottomSheet<Map<String, String>>(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: Colors.transparent,
                                  builder: (context) =>
                                      const DateTimePickerModal(),
                                );

                            if (result != null) {
                              setState(() {
                                selectedDate = result['date'];
                                selectedTime = result['time'];
                              });
                            }
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16.w,
                              vertical: 14.h,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8F8F8),
                              borderRadius: BorderRadius.circular(12.r),
                              border: Border.all(
                                color: Colors.grey[200]!,
                                width: 1.w,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.calendar_today_outlined,
                                  size: 18.sp,
                                  color: Colors.grey[600],
                                ),
                                SizedBox(width: 10.w),
                                Expanded(
                                  child: Text(
                                    _getDateTimeText(),
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      color: selectedDate != null
                                          ? Colors.black
                                          : Colors.grey[600],
                                      fontFamily: 'Inter',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 32.h),

                  // Set Location Button
                  GestureDetector(
                    onTap: _canSetLocation()
                        ? () => _setLocation(context)
                        : null,
                    child: Container(
                      width: double.infinity,
                      height: 52.h,
                      decoration: BoxDecoration(
                        color: _canSetLocation()
                            ? kPinkyColor
                            : Colors.grey[300],
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Center(
                        child: Text(
                          'Set Location',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w600,
                            color: _canSetLocation()
                                ? Colors.white
                                : Colors.grey[600],
                          ),
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 32.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getDateTimeText() {
    if (selectedDate == null || selectedTime == null) {
      return 'Select Date & Time';
    }

    final date = DateFormat('yyyy-MM-dd').parse(selectedDate!);
    final formattedDate = DateFormat('MMM dd, yyyy').format(date);

    final timeParts = selectedTime!.split(':');
    final hour = int.parse(timeParts[0]);
    final minute = timeParts[1];
    final period = hour >= 12 ? 'PM' : 'AM';
    final hour12 = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    final formattedTime = '$hour12:$minute $period';

    return '$formattedDate at $formattedTime';
  }

  bool _canSetLocation() {
    return selectedLocation != null &&
        selectedDate != null &&
        selectedTime != null;
  }

  void _setLocation(BuildContext context) {
    if (!_canSetLocation()) return;

    // Create selection using the actual DateLocation from backend
    final selection = LocationDateTimeSelection(
      location: selectedLocation!,
      date: selectedDate!,
      time: selectedTime!,
    );

    // Add to bloc
    context.read<DatePlanningBloc>().add(
      AddLocationDateTimeEvent(selection: selection),
    );

    // Close modal
    Navigator.of(context).pop();
  }
}
