import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:notjustdating/navigator/navigator_helper.dart';

import '../../../navigator/routes.dart';
import '../../../utils/theme.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/app_appbar.dart';
import '../widgets/custom_btn.dart';

class AddPhoto extends HookWidget {
  const AddPhoto({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedImages = useState<List<String>>([]);
    final picker = ImagePicker();

    Future<void> pickImages() async {
      try {
        final List<XFile>? images = await picker.pickMultiImage(
          imageQuality: 80,
          maxHeight: 1024,
          maxWidth: 1024,
        );

        if (images != null && images.isNotEmpty) {
          // Limit to maximum 6 images
          final imagePaths = images.take(6).map((image) => image.path).toList();
          selectedImages.value = [...selectedImages.value, ...imagePaths];

          // Ensure we don't exceed 6 images total
          if (selectedImages.value.length > 6) {
            selectedImages.value = selectedImages.value.take(6).toList();
          }
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to pick images: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }

    Future<void> pickImageFromCamera() async {
      try {
        final XFile? image = await picker.pickImage(
          source: ImageSource.camera,
          imageQuality: 80,
          maxHeight: 1024,
          maxWidth: 1024,
        );

        if (image != null && selectedImages.value.length < 6) {
          selectedImages.value = [...selectedImages.value, image.path];
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to take photo: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }

    void removeImage(int index) {
      final newList = [...selectedImages.value];
      newList.removeAt(index);
      selectedImages.value = newList;
    }

    void showImagePickerOptions() {
      showModalBottomSheet(
        context: context,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (BuildContext context) {
          return SafeArea(
            child: Wrap(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Select Photo',
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Inter',
                        ),
                      ),
                      const SizedBox(height: 20),
                      ListTile(
                        leading: const Icon(Icons.photo_library),
                        title: const Text('Choose from Gallery'),
                        onTap: () {
                          Navigator.pop(context);
                          pickImages();
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.camera_alt),
                        title: const Text('Take a Photo'),
                        onTap: () {
                          Navigator.pop(context);
                          pickImageFromCamera();
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const OfWhichAppBar(
        leadingIcon: true,
        titleText: "Personal Information",
        backgroundColor: Colors.white,
      ),
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is DataStoredState) {
            // Data stored locally, navigate to date of birth screen
            context.navigateTo(Routes.dateOfBrith);
          }
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Add your first photo",
                style: TextStyle(
                  fontSize: 24.sp,
                  fontFamily: 'Inter',
                  color: Colors.black,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 6.h),
              Text.rich(
                TextSpan(
                  text: "You can replace the photo at any time",
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 16.sp,
                    fontFamily: "Inter",
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              SizedBox(height: 35.h),

              // Dynamic content based on selected images
              Expanded(
                child: selectedImages.value.isEmpty
                    ? _buildInitialSelectionButton(showImagePickerOptions)
                    : _buildImageGrid(
                        selectedImages.value,
                        removeImage,
                        showImagePickerOptions,
                      ),
              ),

              // Next button - only show if images are selected
              if (selectedImages.value.isNotEmpty) ...[
                CustomButton(
                  bgColor: AppTheme.primaryColor,
                  height: 59.h,
                  borderRadius: BorderRadius.circular(15.r),
                  width: MediaQuery.of(context).size.width,
                  onPressed: () {
                    // Store selected images in BLoC using context.read
                    context.read<AuthBloc>().add(
                      StoreSelectedImagesEvent(
                        selectedImages: selectedImages.value,
                      ),
                    );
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
                SizedBox(height: 60.h),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInitialSelectionButton(VoidCallback onTap) {
    return Center(
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 60,
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey),
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Select a Photo',
                style: const TextStyle(fontSize: 16, fontFamily: 'Inter'),
              ),
              const Icon(Icons.add),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageGrid(
    List<String> images,
    Function(int) onRemove,
    VoidCallback onAddMore,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "${images.length} photo${images.length > 1 ? 's' : ''} selected",
          style: TextStyle(
            fontSize: 16.sp,
            fontFamily: 'Inter',
            color: AppTheme.primaryColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 20.h),

        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 15,
              mainAxisSpacing: 15,
              childAspectRatio: 0.8,
            ),
            itemCount: images.length < 6 ? images.length + 1 : images.length,
            itemBuilder: (context, index) {
              if (index == images.length && images.length < 6) {
                // Add more button
                return _buildAddMoreButton(onAddMore);
              }

              return _buildImageCard(images[index], index, onRemove);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildImageCard(String imagePath, int index, Function(int) onRemove) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.file(File(imagePath), fit: BoxFit.cover),
            Positioned(
              top: 8,
              right: 8,
              child: GestureDetector(
                onTap: () => onRemove(index),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, color: Colors.white, size: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddMoreButton(VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(
            color: Colors.grey.withOpacity(0.5),
            style: BorderStyle.solid,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12),
          color: Colors.grey.withOpacity(0.1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.add, color: AppTheme.primaryColor, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              'Add More',
              style: TextStyle(
                fontSize: 14.sp,
                fontFamily: 'Inter',
                color: AppTheme.primaryColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
