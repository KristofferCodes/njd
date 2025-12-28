// lib/features/date/presentation/widgets/date_time_picker_modal.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:notjustdating/utils/color.dart';
import 'package:table_calendar/table_calendar.dart';

class DateTimePickerModal extends StatefulWidget {
  const DateTimePickerModal({super.key});

  @override
  State<DateTimePickerModal> createState() => _DateTimePickerModalState();
}

class _DateTimePickerModalState extends State<DateTimePickerModal> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  int _selectedHour = 7;
  int _selectedMinute = 59;
  String _selectedPeriod = 'AM';

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
      ),
      child: Column(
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

          // Content
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    'Choose date & time',
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'pick a date and time suitable for your date',
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w400,
                      color: Colors.black.withOpacity(0.6),
                    ),
                  ),
                  SizedBox(height: 20.h),

                  // Month/Year header with navigation
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        DateFormat('MMMM yyyy').format(_focusedDay),
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                      ),
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _focusedDay = DateTime(
                                  _focusedDay.year,
                                  _focusedDay.month - 1,
                                );
                              });
                            },
                            child: Container(
                              width: 32.w,
                              height: 32.h,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.grey[300]!,
                                  width: 1.w,
                                ),
                              ),
                              child: Icon(
                                Icons.chevron_left,
                                size: 20.sp,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _focusedDay = DateTime(
                                  _focusedDay.year,
                                  _focusedDay.month + 1,
                                );
                              });
                            },
                            child: Container(
                              width: 32.w,
                              height: 32.h,
                              decoration: BoxDecoration(
                                color: kPinkyColor,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.chevron_right,
                                color: Colors.white,
                                size: 20.sp,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 16.h),

                  // Calendar widget
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          TableCalendar(
                            firstDay: DateTime.now(),
                            lastDay: DateTime.now().add(
                              const Duration(days: 365),
                            ),
                            focusedDay: _focusedDay,
                            selectedDayPredicate: (day) {
                              return isSameDay(_selectedDay, day);
                            },
                            onDaySelected: (selectedDay, focusedDay) {
                              setState(() {
                                _selectedDay = selectedDay;
                                _focusedDay = focusedDay;
                              });
                            },
                            onPageChanged: (focusedDay) {
                              setState(() {
                                _focusedDay = focusedDay;
                              });
                            },
                            calendarFormat: CalendarFormat.month,
                            headerVisible: false,
                            daysOfWeekHeight: 40.h,
                            rowHeight: 45.h,
                            calendarStyle: CalendarStyle(
                              selectedDecoration: BoxDecoration(
                                color: kPinkyColor,
                                shape: BoxShape.circle,
                              ),
                              selectedTextStyle: TextStyle(
                                color: Colors.white,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                              ),
                              todayDecoration: BoxDecoration(
                                color: kPinkyColor.withOpacity(0.2),
                                shape: BoxShape.circle,
                              ),
                              todayTextStyle: TextStyle(
                                color: kPinkyColor,
                                fontSize: 14.sp,
                                fontWeight: FontWeight.w600,
                              ),
                              outsideDaysVisible: false,
                              defaultTextStyle: TextStyle(
                                fontSize: 14.sp,
                                fontFamily: 'Inter',
                                color: Colors.black87,
                              ),
                              weekendTextStyle: TextStyle(
                                fontSize: 14.sp,
                                fontFamily: 'Inter',
                                color: Colors.black87,
                              ),
                              disabledTextStyle: TextStyle(
                                fontSize: 14.sp,
                                fontFamily: 'Inter',
                                color: Colors.grey[400],
                              ),
                              cellMargin: EdgeInsets.all(4.w),
                              cellPadding: EdgeInsets.zero,
                            ),
                            daysOfWeekStyle: DaysOfWeekStyle(
                              weekdayStyle: TextStyle(
                                fontSize: 12.sp,
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w500,
                                color: Colors.grey[600],
                              ),
                              weekendStyle: TextStyle(
                                fontSize: 12.sp,
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w500,
                                color: Colors.grey[600],
                              ),
                            ),
                          ),
                          SizedBox(height: 24.h),

                          // Time Picker
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Choose time',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          SizedBox(height: 16.h),

                          // Time dropdowns
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              // Hour picker
                              _buildTimeDropdown(
                                value: _selectedHour.toString().padLeft(2, '0'),
                                items: List.generate(
                                  12,
                                  (index) =>
                                      (index + 1).toString().padLeft(2, '0'),
                                ),
                                onChanged: (value) {
                                  setState(() {
                                    _selectedHour = int.parse(value!);
                                  });
                                },
                              ),

                              // Minute picker
                              _buildTimeDropdown(
                                value: _selectedMinute.toString().padLeft(
                                  2,
                                  '0',
                                ),
                                items: List.generate(
                                  60,
                                  (index) => index.toString().padLeft(2, '0'),
                                ),
                                onChanged: (value) {
                                  setState(() {
                                    _selectedMinute = int.parse(value!);
                                  });
                                },
                              ),

                              // AM/PM picker
                              _buildTimeDropdown(
                                value: _selectedPeriod,
                                items: ['AM', 'PM'],
                                onChanged: (value) {
                                  setState(() {
                                    _selectedPeriod = value!;
                                  });
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 20.h),

                  // Set Available Date Button
                  GestureDetector(
                    onTap: _selectedDay != null
                        ? () {
                            // Convert 12-hour to 24-hour format
                            int hour24 = _selectedHour;
                            if (_selectedPeriod == 'PM' &&
                                _selectedHour != 12) {
                              hour24 = _selectedHour + 12;
                            } else if (_selectedPeriod == 'AM' &&
                                _selectedHour == 12) {
                              hour24 = 0;
                            }

                            // Return the selected date and time
                            Navigator.pop(context, {
                              'date': DateFormat(
                                'yyyy-MM-dd',
                              ).format(_selectedDay!),
                              'time':
                                  '${hour24.toString().padLeft(2, '0')}:${_selectedMinute.toString().padLeft(2, '0')}',
                            });
                          }
                        : null,
                    child: Container(
                      width: double.infinity,
                      height: 52.h,
                      decoration: BoxDecoration(
                        color: _selectedDay != null
                            ? kPinkyColor
                            : Colors.grey[300],
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Center(
                        child: Text(
                          'Set available date',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w600,
                            color: _selectedDay != null
                                ? Colors.white
                                : Colors.grey[600],
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 40.h),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimeDropdown({
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      width: 90.w,
      height: 48.h,
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F8F8),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey[200]!, width: 1.w),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          icon: Icon(
            Icons.keyboard_arrow_down,
            size: 20.sp,
            color: Colors.black54,
          ),
          items: items.map((item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Center(
                child: Text(
                  item,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
