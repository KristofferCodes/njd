// lib/features/date/presentation/screens/request_make_payment_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:notjustdating/auth/presentation/widgets/app_appbar.dart';
import 'package:notjustdating/navigator/navigator_helper.dart';
import 'package:notjustdating/navigator/navigator_service.dart';
import 'package:notjustdating/navigator/routes.dart';
import 'package:notjustdating/navigator/routes_arguments.dart';
import 'package:notjustdating/utils/color.dart';

import '../../data/models/date_models.dart';
import '../../../date_planning/presentation/widgets/payment_gateway_handler.dart';
import '../bloc/date_bloc.dart';

class RequestMakePaymentScreen extends StatelessWidget {
  final DateRequest dateRequest;

  const RequestMakePaymentScreen({super.key, required this.dateRequest});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: OfWhichAppBar(titleText: 'Make Payment'),
      body: BlocConsumer<DateRequestBloc, DateRequestState>(
        listener: (context, state) async {
          if (state is DateRequestErrorState) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.error), backgroundColor: Colors.red),
            );
          } else if (state is DateResponseAwaitingPaymentState) {
            // Payment required - open payment gateway
            final success = await PaymentGatewayHandler.processDatePayment(
              context: context,
              paymentData: state.paymentData,
            );

            if (success && context.mounted) {
              // Payment successful - finalize the request
              context.read<DateRequestBloc>().add(
                FinalizeRequestResponseEvent(
                  paymentReference: state.paymentData['reference_id'],
                ),
              );
            } else if (context.mounted) {
              // Payment failed or cancelled
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Payment was not completed. Please try again.'),
                  backgroundColor: Colors.red,
                ),
              );
              NavigationService.navigateToHomeTabSpace();
            }
          } else if (state is DateResponseSubmittedState) {
            // Success - navigate to success page
            context.navigateTo(
              Routes.successPage,
              arguments: SuccessPageArgs(
                title: 'Date Response Sent!',
                description:
                    'Your response has been submitted successfully. You\'ll be notified once ${dateRequest.requester.fullName?.split(' ').first ?? 'they'} confirm the final details!',
                onPressed: () => NavigationService.navigateToHomeTabSpace(),
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is DateRequestLoadingState) {
            return const Center(
              child: CircularProgressIndicator(color: kSecondaryColor),
            );
          }

          if (state is! DateResponsePlanningState) {
            return const Center(child: Text('Loading...'));
          }

          // Get selected budget range details
          BudgetRange? selectedBudgetRange;
          if (state.selectedBudget != null && state.budgetRanges.isNotEmpty) {
            try {
              final selectedId = int.parse(state.selectedBudget!);
              selectedBudgetRange = state.budgetRanges.firstWhere(
                (range) => range.id == selectedId,
              );
            } catch (e) {
              debugPrint('Error parsing selected budget: $e');
            }
          }

          // Get display amount - use max_spend from selected budget range
          String getDisplayAmount() {
            if (selectedBudgetRange != null) {
              // Format the max_spend value
              final amount = selectedBudgetRange.maxSpend;
              return amount.toString().replaceAllMapped(
                RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
                (Match m) => '${m[1]},',
              );
            }
            return '0';
          }

          // Get currency symbol
          final currencySymbol = state.isInNigeria ? '₦' : '€';

          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
            child: Column(
              children: [
                // Header Card
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20.r),
                    gradient: const LinearGradient(
                      colors: [kPinkyColor, Color(0xff475BD8)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                    image: const DecorationImage(
                      image: AssetImage('assets/png/pattern.png'),
                      fit: BoxFit.cover,
                    ),
                  ),
                  height: 300.h,
                  width: MediaQuery.sizeOf(context).width * .83,
                  padding: EdgeInsets.symmetric(vertical: 24.h),
                  child: Column(
                    children: [
                      Text(
                        'Pay to confirm your date\nwith ${dateRequest.requester.fullName?.split(' ').first ?? 'them'}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16.sp,
                          fontFamily: "Inter",
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 8.h),

                      // Display selected budget range
                      if (selectedBudgetRange != null) ...[
                        Text(
                          selectedBudgetRange.formattedRange,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28.sp,
                            fontFamily: "Inter",
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          selectedBudgetRange.name,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 14.sp,
                            fontFamily: "Inter",
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ] else ...[
                        Text(
                          '$currencySymbol${getDisplayAmount()}',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 32.sp,
                            fontFamily: "Inter",
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],

                      SizedBox(height: 24.h),

                      // User Images with Heart Icon
                      SizedBox(
                        height: 80.h,
                        child: Stack(
                          alignment: Alignment.center,
                          clipBehavior: Clip.none,
                          children: [
                            // Left image (Requester)
                            Positioned(
                              left: 50.w,
                              child: Container(
                                width: 70.w,
                                height: 70.h,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 3.w,
                                  ),
                                ),
                                child: ClipOval(
                                  child:
                                      dateRequest.requester.photo != null &&
                                          dateRequest
                                              .requester
                                              .photo!
                                              .isNotEmpty
                                      ? Image.network(
                                          dateRequest.requester.photo!,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                                return Container(
                                                  color: Colors.grey[300],
                                                  child: Icon(
                                                    Icons.person,
                                                    size: 40.sp,
                                                    color: Colors.grey[600],
                                                  ),
                                                );
                                              },
                                        )
                                      : Container(
                                          color: Colors.grey[300],
                                          child: Icon(
                                            Icons.person,
                                            size: 40.sp,
                                            color: Colors.grey[600],
                                          ),
                                        ),
                                ),
                              ),
                            ),

                            // Right image (Current user placeholder - you can replace with actual user photo)
                            Positioned(
                              right: 50.w,
                              child: Container(
                                width: 70.w,
                                height: 70.h,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white,
                                    width: 3.w,
                                  ),
                                ),
                                child: ClipOval(
                                  child: Container(
                                    color: Colors.grey[300],
                                    child: Icon(
                                      Icons.person,
                                      size: 40.sp,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            // Center icon (Heart)
                            Positioned(
                              child: Container(
                                width: 60.w,
                                height: 60.h,
                                decoration: const BoxDecoration(
                                  color: kPinkyColor,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.favorite,
                                  color: Colors.white,
                                  size: 30.sp,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 32.h),

                // Budget Details Card (Optional - shows breakdown)
                // if (selectedBudgetRange != null)
                //   Container(
                //     padding: EdgeInsets.all(16.w),
                //     decoration: BoxDecoration(
                //       color: Colors.grey[100],
                //       borderRadius: BorderRadius.circular(12.r),
                //     ),
                //     child: Column(
                //       crossAxisAlignment: CrossAxisAlignment.start,
                //       children: [
                //         Row(
                //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
                //           children: [
                //             Text(
                //               'Budget Category',
                //               style: TextStyle(
                //                 fontSize: 14.sp,
                //                 fontFamily: 'Inter',
                //                 fontWeight: FontWeight.w500,
                //                 color: Colors.grey[700],
                //               ),
                //             ),
                //             Text(
                //               selectedBudgetRange.name,
                //               style: TextStyle(
                //                 fontSize: 14.sp,
                //                 fontFamily: 'Inter',
                //                 fontWeight: FontWeight.w600,
                //                 color: Colors.black,
                //               ),
                //             ),
                //           ],
                //         ),
                //         if (selectedBudgetRange.description.isNotEmpty) ...[
                //           SizedBox(height: 8.h),
                //           Text(
                //             selectedBudgetRange.description,
                //             style: TextStyle(
                //               fontSize: 12.sp,
                //               fontFamily: 'Inter',
                //               color: Colors.grey[600],
                //             ),
                //           ),
                //         ],
                //       ],
                //     ),
                //   ),

                // if (selectedBudgetRange != null) SizedBox(height: 24.h),

                // Payment Method Section
                Text(
                  'Payment Method',
                  style: TextStyle(
                    fontSize: 18.sp,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                SizedBox(height: 16.h),

                // Payment method options
                _buildPaymentOption(
                  context,
                  state,
                  title: 'Pay with card',
                  value: 'card',
                  isSelected: state.selectedPaymentMethod == 'card',
                ),
                SizedBox(height: 12.h),
                _buildPaymentOption(
                  context,
                  state,
                  title: 'Pay with your wallet',
                  value: 'wallet',
                  isSelected: state.selectedPaymentMethod == 'wallet',
                  subtitle:
                      'Balance: $currencySymbol${state.walletBalance.toStringAsFixed(2)}',
                ),

                SizedBox(height: 20.h),

                // Pay Now Button
                Padding(
                  padding: EdgeInsets.only(bottom: 16.h),
                  child: GestureDetector(
                    onTap: state.selectedPaymentMethod != null
                        ? () {
                            // Validate wallet balance if wallet payment selected
                            if (state.selectedPaymentMethod == 'wallet' &&
                                selectedBudgetRange != null) {
                              final requiredAmount = selectedBudgetRange
                                  .maxSpend
                                  .toDouble();
                              if (state.walletBalance < requiredAmount) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Insufficient wallet balance. Required: $currencySymbol${requiredAmount.toStringAsFixed(2)}',
                                    ),
                                    backgroundColor: Colors.red,
                                  ),
                                );
                                return;
                              }
                            }

                            // Submit date response - bloc will handle payment flow
                            context.read<DateRequestBloc>().add(
                              SubmitDateResponseEvent(),
                            );
                          }
                        : null,
                    child: Container(
                      width: double.infinity,
                      height: 56.h,
                      decoration: BoxDecoration(
                        color: state.selectedPaymentMethod != null
                            ? kPinkyColor
                            : Colors.grey[300],
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Center(
                        child: Text(
                          'Pay now',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w600,
                            color: state.selectedPaymentMethod != null
                                ? Colors.white
                                : Colors.grey[600],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPaymentOption(
    BuildContext context,
    DateResponsePlanningState state, {
    required String title,
    required String value,
    required bool isSelected,
    String? subtitle,
  }) {
    return GestureDetector(
      onTap: () {
        context.read<DateRequestBloc>().add(
          SelectPaymentMethodEvent(paymentMethod: value),
        );
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 25.h),
        decoration: BoxDecoration(
          color: const Color(0xffe7e7e7).withOpacity(.5),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected ? kPinkyColor : const Color(0xFFE0E0E0),
            width: isSelected ? 2.w : 1.w,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                    ),
                  ),
                  if (subtitle != null) ...[
                    SizedBox(height: 4.h),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w400,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Container(
              width: 24.w,
              height: 24.h,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? kPinkyColor : Colors.grey,
                  width: 2.w,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: Container(
                        width: 12.w,
                        height: 12.h,
                        decoration: const BoxDecoration(
                          color: kPinkyColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
