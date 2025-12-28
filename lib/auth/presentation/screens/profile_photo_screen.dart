import 'dart:developer';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:notjustdating/navigator/navigator_helper.dart';
import 'package:notjustdating/utils/theme.dart';

import '../../../navigator/routes.dart';
import '../../../utils/color.dart';
import '../widgets/app_appbar.dart';
import '../widgets/custom_btn.dart';

class ProfilePhotosScreen extends HookWidget {
  const ProfilePhotosScreen({
    super.key,
    this.selectedPhoto,
    this.userName,
    this.userType,
    this.fullname,
  });

  final File? selectedPhoto;
  final String? userName;
  final String? fullname;
  final String? userType;

  @override
  Widget build(BuildContext context) {
    //final model = getIt<ProfileViewModel>();

    // Local state with hooks
    final secondImagePath = useState<String>("");
    final thirdImagePath = useState<String>("");
    final fourthImagePath = useState<String>("");
    final fifthImagePath = useState<String>("");
    final sixthImagePath = useState<String>("");

    final isSecondLoading = useState(false);
    final isThirdLoading = useState(false);
    final isFourthLoading = useState(false);
    final isFifthLoading = useState(false);
    final isSixthLoading = useState(false);

    final isSecondDone = useState(false);
    final isThirdDone = useState(false);
    final isFourthDone = useState(false);
    final isFifthDone = useState(false);
    final isSixthDone = useState(false);

    Future<void> pickAndUploadImage({
      required ValueNotifier<String> targetPath,
      required ValueNotifier<bool> isLoading,
      required ValueNotifier<bool> isDone,
      required Function(File) setModelImage,
    }) async {
      final picked = await showModalBottomSheet<File?>(
        context: context,
        builder: (_) => const ImageSelection(),
      );

      if (picked == null) return;

      setModelImage(picked);

      // final uploadedPath = await model.uploadUserPhoto(
      //   image: picked,
      //   loadingStarted: () => isLoading.value = true,
      //   loadingFinished: () => isLoading.value = false,
      //   setDone: () => isDone.value = true,
      // );

      //targetPath.value = uploadedPath;
    }

    Widget buildSmallBox({
      required bool isLoading,
      required bool isDone,
      required String path,
      required VoidCallback onTap,
    }) {
      if (isLoading) return const CircularProgressIndicator(color: kPinkyColor);

      return GestureDetector(
        onTap: onTap,
        child: Container(
          height: MediaQuery.of(context).size.height * 0.135,
          width: MediaQuery.of(context).size.width * 0.28,
          decoration: isDone
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(20.r),
                  image: DecorationImage(
                    fit: BoxFit.cover,
                    image: CachedNetworkImageProvider(path),
                  ),
                )
              : BoxDecoration(
                  color: Colors.grey,
                  borderRadius: BorderRadius.circular(20.r),
                ),
          child: isDone
              ? null
              : Icon(Icons.add_circle, color: Colors.grey.shade600),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const OfWhichAppBar(
        leadingIcon: true,
        titleText: "Personal Information",
        backgroundColor: Colors.white,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.0.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 20.h),
            Text(
              "You can add more photos here",
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 26.sp,
                color: Colors.black,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 5.h),
            Text(
              "You can replace the photos at any time",
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 16.sp,
                color: Colors.black,
                fontWeight: FontWeight.w400,
              ),
            ),
            SizedBox(height: 35.h),
            // Column(
            //   children: [
            //     Row(
            //       children: [
            //         // Main large photo
            //         Container(
            //           decoration: BoxDecoration(
            //             image: DecorationImage(
            //               fit: BoxFit.cover,
            //               image: FileImage(File(selectedPhoto!.path)),
            //             ),
            //             borderRadius: BorderRadius.circular(20.r),
            //           ),
            //           height: MediaQuery.of(context).size.height * 0.28,
            //           width: MediaQuery.of(context).size.width * 0.6,
            //         ),
            //         SizedBox(width: 10.w),
            //         Column(
            //           children: [
            //             // buildSmallBox(
            //             //   isLoading: isSecondLoading.value,
            //             //   isDone: isSecondDone.value,
            //             //   path: secondImagePath.value,
            //             //   onTap: () => pickAndUploadImage(
            //             //     targetPath: secondImagePath,
            //             //     isLoading: isSecondLoading,
            //             //     isDone: isSecondDone,
            //             //     setModelImage: (file) {},
            //             //   ),
            //             // ),
            //             SizedBox(height: 10.h),
            //             // buildSmallBox(
            //             //   isLoading: isThirdLoading.value,
            //             //   isDone: isThirdDone.value,
            //             //   path: thirdImagePath.value,
            //             //   onTap: () => pickAndUploadImage(
            //             //     targetPath: thirdImagePath,
            //             //     isLoading: isThirdLoading,
            //             //     isDone: isThirdDone,
            //             //     setModelImage: (file) {},
            //             //   ),
            //             // ),
            //           ],
            //         ),
            //       ],
            //     ),
            //     SizedBox(height: 10.h),
            //     Row(
            //       children: [
            //         // buildSmallBox(
            //         //   isLoading: isFourthLoading.value,
            //         //   isDone: isFourthDone.value,
            //         //   path: fourthImagePath.value,
            //         //   onTap: () => pickAndUploadImage(
            //         //     targetPath: fourthImagePath,
            //         //     isLoading: isFourthLoading,
            //         //     isDone: isFourthDone,
            //         //     setModelImage: (file) {},
            //         //   ),
            //         // ),
            //         SizedBox(width: 12.w),
            //         // buildSmallBox(
            //         //   isLoading: isFifthLoading.value,
            //         //   isDone: isFifthDone.value,
            //         //   path: fifthImagePath.value,
            //         //   onTap: () => pickAndUploadImage(
            //         //     targetPath: fifthImagePath,
            //         //     isLoading: isFifthLoading,
            //         //     isDone: isFifthDone,
            //         //     setModelImage: (file) {},
            //         //   ),
            //         // ),
            //         SizedBox(width: 11.w),
            //         // buildSmallBox(
            //         //   isLoading: isSixthLoading.value,
            //         //   isDone: isSixthDone.value,
            //         //   path: sixthImagePath.value,
            //         //   onTap: () => pickAndUploadImage(
            //         //     targetPath: sixthImagePath,
            //         //     isLoading: isSixthLoading,
            //         //     isDone: isSixthDone,
            //         //     setModelImage: (f) {},
            //         //   ),
            //         // ),
            //       ],
            //     ),
            //   ],
            // ),
            const Spacer(),
            CustomButton(
              height: 60.h,
              borderRadius: BorderRadius.circular(10.r),
              bgColor: AppTheme.primaryColor,
              width: MediaQuery.of(context).size.width,
              onPressed: () {
                context.navigateTo(Routes.dateOfBrith);
                // getIt<AppRouter>().push(
                //   DateOfBirthRoute(
                //     userType: userType ?? "user",
                //     selectedPhoto: selectedPhoto,
                //     usernname: userName,
                //     firstName: fullname,
                //   ),
                // );
                log("firstName :::: $fullname");
                log("username::::: $userName");
              },
              child: Text(
                "Next",
                style: TextStyle(
                  fontSize: 16.sp,
                  color: Colors.white,
                  fontFamily: 'Inter',
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }
}

class ImageSelection extends StatefulWidget {
  const ImageSelection({super.key});

  @override
  State<ImageSelection> createState() => _ImageSelectionState();
}

class _ImageSelectionState extends State<ImageSelection> {
  File? selectedPhoto;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.0.w, vertical: 20.w),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.17,
        child: Column(
          children: [
            InkResponse(
              onTap: () async {
                //getIt<AppRouter>().pop(selectedPhoto);
                log(selectedPhoto?.path ?? "Emtpy");
              },
              child: Row(
                children: [
                  Image.asset("assets/images/pngs/camera_icon.png", scale: 1.5),
                  SizedBox(width: 10.w),
                  Text(
                    "Open camera",
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.h),
            SizedBox(
              height: 10.h,
              width: MediaQuery.of(context).size.width,
              child: const Divider(),
            ),
            SizedBox(height: 20.h),
            InkResponse(
              onTap: () async {
                // selectedPhoto =
                //     await getIt<ProfileViewModel>().selextImage(type: "camera");
                // getIt<AppRouter>().pop(selectedPhoto);
              },
              child: Row(
                children: [
                  Image.asset(
                    "assets/images/pngs/gallery_icon.png",
                    scale: 1.5,
                  ),
                  SizedBox(width: 10.w),
                  Text(
                    "Choose from gallery",
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontFamily: 'Inter',
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }
}

class Util {
  static String formatData({required int dateString}) {
    // int timeStamp = int.parse(dateString);
    DateTime dateTime = DateTime.fromMillisecondsSinceEpoch(dateString);

    // Determine if it's AM or PM
    String period = dateTime.hour >= 12 ? 'PM' : 'AM';

    // Convert hour to 12-hour format
    int hour = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;

    // Format the date and time as dd-mm-yyyy hh:mm AM/PM
    String formattedDate =
        // '${dateTime.day.toString().padLeft(2, '0')}-'
        //                        '${dateTime.month.toString().padLeft(2, '0')}-'
        //                        '${dateTime.year} '
        '${hour.toString().padLeft(2, '0')}:'
        '${dateTime.minute.toString().padLeft(2, '0')} $period';

    // print(formattedDate); // Output: 10-09-2024 01:11 AM
    return formattedDate; // Output: 10-09-2024 01:11
  }
}
