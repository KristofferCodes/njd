import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:notjustdating/navigator/navigator_helper.dart';

class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.onTap, this.arrowColor});
  final VoidCallback? onTap;
  final Color? arrowColor;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap:
          onTap ??
          () {
            context.goBack();
          },
      child: Container(
        height: 41.h,
        width: 41.w,
        decoration: BoxDecoration(
          //border: Border.all(color: const Color(0xFF9D9D9D), width: 0.6.w),
          //borderRadius: BorderRadius.circular(8.r),
          color: const Color.fromARGB(255, 241, 240, 240),
          shape: BoxShape.circle,
        ),
        child: Image.asset(
          "assets/png/back_btn.png",
          //  height: 41.h,
          //   width: 41.w,
        ),
      ),
    );
  }
}
