// lib/features/date/presentation/widgets/payment_gateway_handler.dart

import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:notjustdating/utils/color.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PaymentGatewayHandler {
  /// Process payment using the payment data from backend
  static Future<bool> processDatePayment({
    required BuildContext context,
    required Map<String, dynamic> paymentData,
  }) async {
    try {
      // Extract payment details
      final String baseUrl = paymentData['payment_service_base_url'];
      final String referenceId = paymentData['reference_id'];
      final String name = paymentData['name'];
      final String email = paymentData['email'];
      final int amount = paymentData['amount'];
      final String callbackUrl = paymentData['success_callback_url'];

      // Determine paytype (local or international)
      final String paytype = await _determinePaytype();

      // Build payment URL with query parameters including paytype
      final paymentUrl = Uri.parse(baseUrl)
          .replace(
            queryParameters: {
              'ref': referenceId,
              'email': email,
              'amount': amount.toString(),
              'paytype': paytype,
            },
          )
          .toString();

      debugPrint('💳 Payment URL: $paymentUrl');
      debugPrint('💳 Paytype: $paytype');

      // Open payment gateway in WebView
      final result = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (context) =>
              PaymentWebView(paymentUrl: paymentUrl, referenceId: referenceId),
        ),
      );

      return result ?? false;
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Payment error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return false;
    }
  }

  /// Determine if payment should be local or international
  static Future<String> _determinePaytype() async {
    try {
      // Try to get user's current location
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        debugPrint(
          '⚠️ Location services disabled, defaulting to international',
        );
        return 'international';
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          debugPrint(
            '⚠️ Location permission denied, defaulting to international',
          );
          return 'international';
        }
      }

      if (permission == LocationPermission.deniedForever) {
        debugPrint(
          '⚠️ Location permission permanently denied, defaulting to international',
        );
        return 'international';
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

      debugPrint(
        '📍 User location: ${position.latitude}, ${position.longitude}',
      );
      debugPrint('🇳🇬 Is in Nigeria: $isInNigeria');

      return isInNigeria ? 'local' : 'international';
    } catch (e) {
      debugPrint(
        '⚠️ Error determining location: $e, defaulting to international',
      );
      return 'international';
    }
  }
}

/// Payment WebView Screen with Enhanced Loading Experience
class PaymentWebView extends StatefulWidget {
  final String paymentUrl;
  final String referenceId;

  const PaymentWebView({
    super.key,
    required this.paymentUrl,
    required this.referenceId,
  });

  @override
  State<PaymentWebView> createState() => _PaymentWebViewState();
}

class _PaymentWebViewState extends State<PaymentWebView> {
  late final WebViewController _controller;
  bool _isLoading = true;

  static const String successConfirmationUrl =
      'https://njd.findartisansnigeria.com/web/payment/successful/confirm';

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            setState(() {
              _isLoading = true;
            });

            if (url.contains(successConfirmationUrl)) {
              debugPrint(
                '✅ Payment successful - confirmation URL detected: $url',
              );
              // Payment successful - close WebView immediately
              if (mounted) {
                Navigator.of(context).pop(true);
              }
            }
          },
          onPageFinished: (String url) {
            setState(() {
              _isLoading = false;
            });

            // Check if payment was successful
            if (url.contains(successConfirmationUrl)) {
              debugPrint(
                '✅ Payment successful - confirmation URL detected on page finish: $url',
              );
              Future.delayed(const Duration(milliseconds: 500), () {
                if (mounted) {
                  Navigator.of(context).pop(true);
                }
              });
            } else if (url.contains('cancel') ||
                url.contains('failed') ||
                url.contains('error')) {
              // Payment failed
              Future.delayed(const Duration(seconds: 1), () {
                if (mounted) {
                  Navigator.of(context).pop(false);
                }
              });
            }
          },
          onWebResourceError: (WebResourceError error) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Error loading payment page: ${error.description}',
                  ),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.paymentUrl));
  }

  Future<bool> _onWillPop() async {
    // Show confirmation dialog when user tries to go back
    final shouldPop = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
        title: Text(
          'Cancel Payment?',
          style: TextStyle(
            fontSize: 20.sp,
            fontWeight: FontWeight.w600,
            fontFamily: 'Inter',
          ),
        ),
        content: Text(
          'Are you sure you want to cancel? Your progress will be lost and you\'ll need to start over.',
          style: TextStyle(
            fontSize: 14.sp,
            fontFamily: 'Inter',
            color: Colors.grey[700],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(
              'No, continue',
              style: TextStyle(
                color: kPinkyColor,
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                fontFamily: 'Inter',
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              backgroundColor: Colors.red.withOpacity(0.1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.r),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              child: Text(
                'Yes, cancel',
                style: TextStyle(
                  color: Colors.red,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Inter',
                ),
              ),
            ),
          ),
        ],
      ),
    );

    if (shouldPop == true && mounted) {
      Navigator.of(context).pop(false); // Return false to indicate cancelled
    }

    return false; // Prevent default back action
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: Text(
            'Complete Payment',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          leading: IconButton(
            icon: const Icon(Icons.close, color: Colors.black),
            onPressed: () async {
              final shouldCancel = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20.r),
                  ),
                  title: Text(
                    'Cancel Payment?',
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Inter',
                    ),
                  ),
                  content: Text(
                    'Are you sure you want to cancel? Your progress will be lost.',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontFamily: 'Inter',
                      color: Colors.grey[700],
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: Text(
                        'No',
                        style: TextStyle(
                          color: kPinkyColor,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Inter',
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.red.withOpacity(0.1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                      ),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 4.h,
                        ),
                        child: Text(
                          'Yes, cancel',
                          style: TextStyle(
                            color: Colors.red,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );

              if (shouldCancel == true && context.mounted) {
                Navigator.of(context).pop(false);
              }
            },
          ),
        ),
        body: Stack(
          children: [
            WebViewWidget(controller: _controller),
            if (_isLoading) const RomanticLoadingOverlay(),
          ],
        ),
      ),
    );
  }
}

/// Romantic Loading Overlay with Hearts and Love Quotes
class RomanticLoadingOverlay extends StatefulWidget {
  const RomanticLoadingOverlay({super.key});

  @override
  State<RomanticLoadingOverlay> createState() => _RomanticLoadingOverlayState();
}

class _RomanticLoadingOverlayState extends State<RomanticLoadingOverlay>
    with TickerProviderStateMixin {
  late AnimationController _heartAnimationController;
  late Timer _quoteTimer;
  int _currentQuoteIndex = 0;

  static const List<String> _loveQuotes = [
    "Love is not about finding the perfect person, but learning to see an imperfect person perfectly.",
    "The best thing to hold onto in life is each other.",
    "In all the world, there is no heart for me like yours.",
    "Love is composed of a single soul inhabiting two bodies.",
    "You know you're in love when you can't fall asleep because reality is finally better than your dreams.",
    "Love is a friendship set to music.",
    "The greatest happiness of life is the conviction that we are loved.",
    "Love recognizes no barriers.",
  ];

  @override
  void initState() {
    super.initState();

    // Heart animation controller
    _heartAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    // Quote rotation timer
    _quoteTimer = Timer.periodic(const Duration(seconds: 6), (timer) {
      if (mounted) {
        setState(() {
          _currentQuoteIndex = (_currentQuoteIndex + 1) % _loveQuotes.length;
        });
      }
    });
  }

  @override
  void dispose() {
    _heartAnimationController.dispose();
    _quoteTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Stack(
        children: [
          // Animated hearts background
          ...List.generate(8, (index) {
            return AnimatedHeart(
              key: ValueKey('heart_$index'),
              delay: index * 0.3,
            );
          }),

          // Centered content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Main animated heart icon
                AnimatedBuilder(
                  animation: _heartAnimationController,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: 1.0 + (_heartAnimationController.value * 0.2),
                      child: Icon(
                        Icons.favorite,
                        size: 80.sp,
                        color: kPinkyColor.withOpacity(
                          0.7 + (_heartAnimationController.value * 0.3),
                        ),
                      ),
                    );
                  },
                ),

                SizedBox(height: 40.h),

                // Loading text
                Text(
                  'Preparing your payments...',
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'Inter',
                    color: Colors.black87,
                  ),
                ),

                SizedBox(height: 12.h),

                // Loading dots
                const LoadingDots(),

                SizedBox(height: 40.h),

                // Animated quote
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  child: Padding(
                    key: ValueKey(_currentQuoteIndex),
                    padding: EdgeInsets.symmetric(horizontal: 40.w),
                    child: Text(
                      '"${_loveQuotes[_currentQuoteIndex]}"',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontStyle: FontStyle.italic,
                        fontFamily: 'Inter',
                        color: Colors.grey[600],
                        height: 1.5,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Animated Heart Widget
class AnimatedHeart extends StatefulWidget {
  final double delay;

  const AnimatedHeart({super.key, required this.delay});

  @override
  State<AnimatedHeart> createState() => _AnimatedHeartState();
}

class _AnimatedHeartState extends State<AnimatedHeart>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _positionAnimation;
  late Animation<double> _opacityAnimation;
  late double _leftPosition;
  late double _heartSize;

  @override
  void initState() {
    super.initState();

    // Random positioning and size
    final random = Random();
    _leftPosition = random.nextDouble();
    _heartSize = 20.0 + random.nextDouble() * 30.0;

    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: 8 + random.nextInt(4)),
    );

    _positionAnimation = Tween<double>(
      begin: 1.2,
      end: -0.2,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.linear));

    _opacityAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 0.0, end: 0.6), weight: 20),
      TweenSequenceItem(tween: Tween<double>(begin: 0.6, end: 0.6), weight: 60),
      TweenSequenceItem(tween: Tween<double>(begin: 0.6, end: 0.0), weight: 20),
    ]).animate(_controller);

    // Start animation after delay
    Future.delayed(Duration(milliseconds: (widget.delay * 1000).toInt()), () {
      if (mounted) {
        _controller.repeat();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Positioned(
          left: MediaQuery.of(context).size.width * _leftPosition,
          top: MediaQuery.of(context).size.height * _positionAnimation.value,
          child: Opacity(
            opacity: _opacityAnimation.value,
            child: Icon(Icons.favorite, size: _heartSize, color: kPinkyColor),
          ),
        );
      },
    );
  }
}

/// Loading Dots Animation
class LoadingDots extends StatefulWidget {
  const LoadingDots({super.key});

  @override
  State<LoadingDots> createState() => _LoadingDotsState();
}

class _LoadingDotsState extends State<LoadingDots>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (index) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            double delay = index * 0.2;
            double value = (_controller.value - delay) % 1.0;
            double opacity = value < 0.5 ? value * 2 : 2 - (value * 2);

            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Opacity(
                opacity: opacity.clamp(0.3, 1.0),
                child: Container(
                  width: 8.w,
                  height: 8.h,
                  decoration: BoxDecoration(
                    color: kPinkyColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
