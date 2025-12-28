// lib/features/date/presentation/screens/make_payment_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:notjustdating/auth/presentation/widgets/app_appbar.dart';
import 'package:notjustdating/navigator/navigator_helper.dart';
import 'package:notjustdating/utils/color.dart';

import '../../../feed/data/models/feed_models.dart';
import '../../../navigator/navigator_service.dart';
import '../../../navigator/routes.dart';
import '../../../navigator/routes_arguments.dart';
import '../bloc/date_planning_bloc.dart';
import '../bloc/date_planning_event.dart';
import '../bloc/date_planning_state.dart';
import '../widgets/payment_gateway_handler.dart';

class MakePaymentScreen extends StatelessWidget {
  final FeedUser matchedUser;
  final String amount;

  const MakePaymentScreen({
    super.key,
    required this.matchedUser,
    required this.amount,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: OfWhichAppBar(titleText: 'Make Payment'),
      body: BlocConsumer<DatePlanningBloc, DatePlanningState>(
        listener: (context, state) async {
          if (state is DatePlanningError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          } else if (state is DateRequestSubmittedAwaitingPayment) {
            // Payment required - open payment gateway
            final success = await PaymentGatewayHandler.processDatePayment(
              context: context,
              paymentData: state.paymentData,
            );

            if (success && context.mounted) {
              // Payment successful
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Payment successful! Date request submitted.'),
                  backgroundColor: Colors.green,
                ),
              );
              // Navigate to success page
              context.navigateTo(
                Routes.successPage,
                arguments: SuccessPageArgs(
                  title: 'Date Confirmed!',
                  description:
                      'Your date has been successfully scheduled. Get ready for an amazing experience!',
                  onPressed: () {
                    NavigationService.navigateToHomeTabSpace();
                  },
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
          } else if (state is DateRequestSubmitted) {
            // Wallet payment - completed immediately
            context.navigateTo(
              Routes.successPage,
              arguments: SuccessPageArgs(
                title: 'Date Confirmed!',
                description: state.message,
                onPressed: () {
                  NavigationService.navigateToHomeTabSpace();
                },
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is DatePlanningLoading) {
            return const Center(
              child: CircularProgressIndicator(color: kSecondaryColor),
            );
          }

          if (state is! DatePlanningDataLoaded) {
            return const Center(child: Text('Loading...'));
          }

          // Get selected budget details from state
          final selectedBudget = state.selectedBudget;
          final currencySymbol = state.isInNigeria ? '₦' : '€';

          // Get the corresponding API budget range for more details
          final matchingApiRange =
              state.budgetRanges.isNotEmpty && selectedBudget != null
              ? state.budgetRanges.firstWhere(
                  (range) =>
                      selectedBudget.rangeText == range.formattedRange ||
                      selectedBudget.displayValue == range.formattedRange,
                  orElse: () => state.budgetRanges.first,
                )
              : null;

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
                        'Pay to schedule your date\nwith ${matchedUser.fullName?.split(' ').first ?? 'them'}',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16.sp,
                          fontFamily: "Inter",
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 8.h),

                      // Display budget range
                      if (matchingApiRange != null) ...[
                        Text(
                          matchingApiRange.formattedRange,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28.sp,
                            fontFamily: "Inter",
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          matchingApiRange.name,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 14.sp,
                            fontFamily: "Inter",
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ] else if (selectedBudget != null) ...[
                        Text(
                          selectedBudget.displayValue,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28.sp,
                            fontFamily: "Inter",
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ] else ...[
                        Text(
                          amount,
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
                            // Left image (Current user)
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
                                      state.currentUser.photo != null &&
                                          state.currentUser.photo!.isNotEmpty
                                      ? Image.network(
                                          state.currentUser.photo!,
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

                            // Right image (Matched user)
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
                                  child:
                                      matchedUser.photo != null &&
                                          matchedUser.photo!.isNotEmpty
                                      ? Image.network(
                                          matchedUser.photo!,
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

                // Budget Details Card (if we have API range data)
                // if (matchingApiRange != null)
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
                //               matchingApiRange.name,
                //               style: TextStyle(
                //                 fontSize: 14.sp,
                //                 fontFamily: 'Inter',
                //                 fontWeight: FontWeight.w600,
                //                 color: Colors.black,
                //               ),
                //             ),
                //           ],
                //         ),
                //         if (matchingApiRange.description.isNotEmpty) ...[
                //           SizedBox(height: 8.h),
                //           Text(
                //             matchingApiRange.description,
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

                // if (matchingApiRange != null) SizedBox(height: 24.h),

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
                      'Balance: $currencySymbol${state.currentUser.walletBalance.toStringAsFixed(2)}',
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
                                matchingApiRange != null) {
                              final requiredAmount = matchingApiRange.maxSpend
                                  .toDouble();
                              if (state.currentUser.walletBalance <
                                  requiredAmount) {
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

                            // Submit date request
                            context.read<DatePlanningBloc>().add(
                              const SubmitDateRequestEvent(),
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
    DatePlanningDataLoaded state, {
    required String title,
    required String value,
    required bool isSelected,
    String? subtitle,
  }) {
    return GestureDetector(
      onTap: () {
        context.read<DatePlanningBloc>().add(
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
