// lib/features/date/utils/draft_checker.dart

import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../../../date/data/models/draft_date_models.dart';
import '../../../navigator/navigator_service.dart';
import '../../../navigator/routes.dart';
import '../../../navigator/routes_arguments.dart';
import '../../domain/repository/abstract_repo.dart';
import 'date_request_popup.dart';
import 'payment_gateway_handler.dart';

class DraftDateRequestChecker {
  final DateRepository _repository;

  DraftDateRequestChecker(this._repository);

  /// Check for draft date requests and show popup if any exist
  Future<void> checkAndShowDrafts(BuildContext context) async {
    try {
      log('🔍 Checking for draft date requests...');

      final response = await _repository.getDraftDateRequests();

      if (response.status == 200 && response.data.dateRequests.isNotEmpty) {
        log('📋 Found ${response.data.dateRequests.length} draft(s)');

        // Show popup with drafts
        if (context.mounted) {
          await NavigationService.showCustomDialog(
            dialog: DraftRequestsPopup(
              draftRequests: response.data.dateRequests,
              onPayPressed: (draft) async {
                // Close the popup first
                Navigator.of(context).pop();

                // Process payment for this draft
                await _processDraftPayment(context, draft);
              },
            ),
            barrierDismissible: true,
          );
        }
      } else {
        log('✅ No draft date requests found');
      }
    } catch (e, stack) {
      log('❌ Error checking for drafts: ${e.toString()}');
      log(stack.toString());
      // Silently fail - don't show error to user for draft check
    }
  }

  /// Process payment for a draft date request
  Future<void> _processDraftPayment(
    BuildContext context,
    DraftDateRequest draft,
  ) async {
    try {
      // Determine payment gateway based on user location
      final paymentGateway = await _determinePaymentGateway();

      log('💳 Processing draft payment with gateway: $paymentGateway');

      // Create continue payment request
      final request = ContinueDraftPaymentRequest(
        dateRequestId: draft.id,
        paymentMethod: 'card', // Default to card for drafts
        paymentGateway: 'stripe',
      );

      // Call API to continue payment
      final response = await _repository.continueDraftPayment(request);

      if (response.status == 200 || response.status == 201) {
        // Check if payment data is present (requires payment gateway)
        if (response.data?.paymentData != null && context.mounted) {
          // Open payment gateway
          final success = await PaymentGatewayHandler.processDatePayment(
            context: context,
            paymentData: response.data!.paymentData!,
          );

          if (success && context.mounted) {
            // Payment successful
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Payment successful! Date request confirmed.'),
                backgroundColor: Colors.green,
              ),
            );

            // Navigate to success page
            NavigationService.navigateTo(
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
                content: Text(
                  'Payment was not completed. You can try again from your drafts.',
                ),
                backgroundColor: Colors.red,
              ),
            );
            NavigationService.navigateToHomeTabSpace();
          }
        } else if (context.mounted) {
          // Wallet payment - completed immediately
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response.message),
              backgroundColor: Colors.green,
            ),
          );

          // Navigate to success page
          NavigationService.navigateTo(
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
        }
      } else if (context.mounted) {
        // Error from API
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response.message),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e, stack) {
      log('❌ Error processing draft payment: ${e.toString()}');
      log(stack.toString());

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error processing payment: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Determine payment gateway based on user location
  Future<String> _determinePaymentGateway() async {
    try {
      // Try to get user's current location
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        log('⚠️ Location services disabled, defaulting to stripe');
        return 'stripe';
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          log('⚠️ Location permission denied, defaulting to stripe');
          return 'stripe';
        }
      }

      if (permission == LocationPermission.deniedForever) {
        log('⚠️ Location permission permanently denied, defaulting to stripe');
        return 'stripe';
      }

      // Get current position with timeout
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low,
        timeLimit: const Duration(seconds: 5),
      );

      // Check if user is in Nigeria (latitude: 4° to 14° N, longitude: 3° to 15° E)
      final bool isInNigeria =
          position.latitude >= 4.0 &&
          position.latitude <= 14.0 &&
          position.longitude >= 3.0 &&
          position.longitude <= 15.0;

      log('📍 User location: ${position.latitude}, ${position.longitude}');
      log('🇳🇬 Is in Nigeria: $isInNigeria');

      return isInNigeria ? 'paystack' : 'stripe';
    } catch (e) {
      log('⚠️ Error determining location: $e, defaulting to stripe');
      return 'stripe';
    }
  }
}
