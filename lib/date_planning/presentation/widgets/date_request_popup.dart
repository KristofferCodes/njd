// lib/features/date/presentation/widgets/draft_requests_popup.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:notjustdating/utils/color.dart';

import '../../../date/data/models/draft_date_models.dart';

class DraftRequestsPopup extends StatelessWidget {
  final List<DraftDateRequest> draftRequests;
  final Function(DraftDateRequest) onPayPressed;

  const DraftRequestsPopup({
    super.key,
    required this.draftRequests,
    required this.onPayPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: EdgeInsets.all(20.w),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [kPinkyColor, Color(0xff475BD8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24.r),
                  topRight: Radius.circular(24.r),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(10.w),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.pending_actions,
                      color: Colors.white,
                      size: 24.sp,
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Pending Dates',
                          style: TextStyle(
                            fontSize: 20.sp,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'Inter',
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 2.h),
                        Text(
                          '${draftRequests.length} ${draftRequests.length == 1 ? 'date' : 'dates'} waiting for payment',
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontFamily: 'Inter',
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close, color: Colors.white, size: 24.sp),
                  ),
                ],
              ),
            ),

            // Draft requests list
            Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.6,
              ),
              child: ListView.separated(
                shrinkWrap: true,
                padding: EdgeInsets.all(16.w),
                itemCount: draftRequests.length,
                separatorBuilder: (context, index) => SizedBox(height: 12.h),
                itemBuilder: (context, index) {
                  final draft = draftRequests[index];
                  return _DraftRequestCard(
                    draft: draft,
                    onPayPressed: () => onPayPressed(draft),
                  );
                },
              ),
            ),

            // Footer info
            Container(
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(24.r),
                  bottomRight: Radius.circular(24.r),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Colors.orange[700],
                    size: 20.sp,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      'Unpaid requests will be automatically deleted after 5 days',
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontFamily: 'Inter',
                        color: Colors.orange[700],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DraftRequestCard extends StatelessWidget {
  final DraftDateRequest draft;
  final VoidCallback onPayPressed;

  const _DraftRequestCard({required this.draft, required this.onPayPressed});

  String _getFirstName(String? fullName) {
    if (fullName == null || fullName.isEmpty) return 'Someone';
    return fullName.split(' ').first;
  }

  String _formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('MMM d, yyyy').format(date);
    } catch (e) {
      return dateString;
    }
  }

  String _formatTime(String timeString) {
    try {
      // Parse time string (HH:mm format)
      final parts = timeString.split(':');
      if (parts.length >= 2) {
        final hour = int.parse(parts[0]);
        final minute = int.parse(parts[1]);
        final dateTime = DateTime(2024, 1, 1, hour, minute);
        return DateFormat('h:mm a').format(dateTime);
      }
      return timeString;
    } catch (e) {
      return timeString;
    }
  }

  @override
  Widget build(BuildContext context) {
    final firstName = _getFirstName(draft.requested.fullName);
    final hasPhoto =
        draft.requested.photo != null && draft.requested.photo!.isNotEmpty;

    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.grey[200]!, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // User info row
          Row(
            children: [
              // Profile picture
              Container(
                width: 50.w,
                height: 50.h,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: kPinkyColor.withOpacity(0.3),
                    width: 2,
                  ),
                ),
                child: CircleAvatar(
                  backgroundImage: hasPhoto
                      ? NetworkImage(draft.requested.photo!)
                      : const AssetImage('assets/png/rosie_image.png')
                            as ImageProvider,
                ),
              ),
              SizedBox(width: 12.w),

              // Name and message
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontFamily: 'Inter',
                          color: Colors.black87,
                          height: 1.4,
                        ),
                        children: [
                          const TextSpan(text: 'Your date with '),
                          TextSpan(
                            text: firstName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: kPinkyColor,
                            ),
                          ),
                          const TextSpan(text: ' isn\'t set yet'),
                        ],
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Complete payment to confirm',
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontFamily: 'Inter',
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: 12.h),

          // Date options preview
          if (draft.requesterOptions.isNotEmpty) ...[
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        size: 14.sp,
                        color: kPinkyColor,
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        'Date Options',
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Inter',
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  ...draft.requesterOptions.take(2).map((option) {
                    return Padding(
                      padding: EdgeInsets.only(bottom: 4.h),
                      child: Row(
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 12.sp,
                            color: Colors.grey[600],
                          ),
                          SizedBox(width: 4.w),
                          Expanded(
                            child: Text(
                              '${option.locationName} • ${_formatDate(option.date)} at ${_formatTime(option.time)}',
                              style: TextStyle(
                                fontSize: 11.sp,
                                fontFamily: 'Inter',
                                color: Colors.grey[700],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                  if (draft.requesterOptions.length > 2)
                    Padding(
                      padding: EdgeInsets.only(top: 2.h),
                      child: Text(
                        '+${draft.requesterOptions.length - 2} more option${draft.requesterOptions.length - 2 > 1 ? 's' : ''}',
                        style: TextStyle(
                          fontSize: 10.sp,
                          fontFamily: 'Inter',
                          fontStyle: FontStyle.italic,
                          color: Colors.grey[500],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: 12.h),
          ],

          // Budget info
          Row(
            children: [
              Icon(
                Icons.account_balance_wallet_outlined,
                size: 14.sp,
                color: Colors.grey[600],
              ),
              SizedBox(width: 6.w),
              Text(
                'Budget: ${draft.requesterBudget}',
                style: TextStyle(
                  fontSize: 12.sp,
                  fontFamily: 'Inter',
                  color: Colors.grey[700],
                ),
              ),
            ],
          ),

          SizedBox(height: 12.h),

          // Pay button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onPayPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: kPinkyColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                padding: EdgeInsets.symmetric(vertical: 12.h),
                elevation: 0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.payment, size: 18.sp),
                  SizedBox(width: 8.w),
                  Text(
                    'Pay to Continue',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Inter',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
