// lib/features/profile/presentation/screens/personal_information_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:notjustdating/auth/presentation/widgets/app_appbar.dart';
import 'package:notjustdating/utils/color.dart';

import '../../data/models/profile_models.dart';
import '../bloc/profile_bloc.dart';
import '../widgets/edit_dialog.dart';

class PersonalInformationScreen extends HookWidget {
  const PersonalInformationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedImage = useState<File?>(null);
    final imagePicker = ImagePicker();

    useEffect(() {
      context.read<ProfileBloc>().add(FetchProfileEvent());
      return null;
    }, []);

    Future<void> pickAndUploadImage(ProfileData profile) async {
      try {
        final XFile? pickedFile = await imagePicker.pickImage(
          source: ImageSource.gallery,
          imageQuality: 80,
          maxWidth: 1024,
          maxHeight: 1024,
        );

        if (pickedFile != null) {
          selectedImage.value = File(pickedFile.path);

          // Create update request with required fields + profile picture
          final request = UpdateProfileRequest(
            fullName: profile.fullName,
            gender: profile.gender,
            dob: profile.dob,
            username: profile.username,
            preference: profile.preference,
            relationshipStatus: profile.relationshipStatus,
            interests: profile.interests,
            bio: profile.bio,
            address: profile.address.address,
            latitude: double.tryParse(profile.address.latitude),
            longitude: double.tryParse(profile.address.longitude),
            jobTitle: profile.jobTitle,
            employer: profile.employer,
            languages: profile.languages,
            height: profile.height > 0 ? profile.height.toString() : null,
            noOfKids: profile.noOfKids.toString(),
            sexualOrientation: profile.sexualOrientation,
            exercise: profile.exercise,
            educationLevel: profile.educationLevel,
            drinks: profile.drinks,
            smokes: profile.smokes,
            pets: profile.pets,
            religion: profile.religion,
            profilePicture: selectedImage.value,
          );

          context.read<ProfileBloc>().add(UpdateProfileEvent(request: request));
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking image: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: OfWhichAppBar(titleText: 'Personal information'),
      body: BlocConsumer<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state is ProfileUpdatedState) {
            selectedImage.value = null;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Profile updated successfully'),
                backgroundColor: Colors.green,
              ),
            );
          }
          if (state is ProfileUpdateErrorState) {
            selectedImage.value = null;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.error), backgroundColor: Colors.red),
            );
          }
        },
        builder: (context, state) {
          if (state is ProfileLoadingState) {
            return const Center(
              child: CircularProgressIndicator(color: kSecondaryColor),
            );
          }

          if (state is ProfileErrorState) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Error loading profile',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontFamily: 'Inter',
                      color: Colors.black,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 10.h),
                  Text(
                    state.error,
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontFamily: 'Inter',
                      color: Colors.grey,
                      fontWeight: FontWeight.w400,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 20.h),
                  ElevatedButton(
                    onPressed: () {
                      context.read<ProfileBloc>().add(FetchProfileEvent());
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (state is ProfileLoadedState ||
              state is ProfileUpdatingState ||
              state is ProfileUpdatedState) {
            final ProfileData profileData;

            if (state is ProfileLoadedState) {
              profileData = state.profileData;
            } else if (state is ProfileUpdatedState) {
              profileData = state.profileData;
            } else {
              return const Center(
                child: CircularProgressIndicator(color: kPinkyColor),
              );
            }

            return Stack(
              children: [
                SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildProfilePhotoSection(
                        context,
                        profileData,
                        selectedImage.value,
                        () => pickAndUploadImage(profileData),
                      ),
                      SizedBox(height: 16.h),
                      _buildAboutMeSection(context, profileData),
                      SizedBox(height: 16.h),
                      _buildLookingForSection(context, profileData),
                      SizedBox(height: 16.h),
                      _buildMyBasicsSection(context, profileData),
                      SizedBox(height: 16.h),
                      _buildLocationLanguageSection(context, profileData),
                      SizedBox(height: 16.h),
                      _buildSchoolWorkSection(context, profileData),
                      SizedBox(height: 16.h),
                      _buildBasicInformationSection(context, profileData),
                      SizedBox(height: 30.h),
                    ],
                  ),
                ),
                if (state is ProfileUpdatingState)
                  Container(
                    color: Colors.black.withOpacity(0.3),
                    child: const Center(
                      child: CircularProgressIndicator(color: kPinkyColor),
                    ),
                  ),
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildProfilePhotoSection(
    BuildContext context,
    ProfileData profile,
    File? selectedImage,
    VoidCallback onTap,
  ) {
    final hasProfilePhoto = profile.photo != null && profile.photo!.isNotEmpty;

    return Container(
      color: Colors.white,
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Profile photo',
            style: TextStyle(
              fontSize: 16.sp,
              fontFamily: 'Inter',
              color: Colors.black,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 16.h),
          Center(
            child: Column(
              children: [
                GestureDetector(
                  onTap: onTap,
                  child: Container(
                    width: 120.w,
                    height: 120.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFF5F5F5),
                      border: Border.all(
                        color: selectedImage != null
                            ? kPinkyColor
                            : const Color(0xFFE0E0E0),
                        width: 2,
                      ),
                    ),
                    child: ClipOval(
                      child: selectedImage != null
                          ? Image.file(selectedImage, fit: BoxFit.cover)
                          : hasProfilePhoto
                          ? Image.network(
                              profile.photo!,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) {
                                return _buildEmptyPhotoIcon();
                              },
                              loadingBuilder:
                                  (context, child, loadingProgress) {
                                    if (loadingProgress == null) return child;
                                    return Center(
                                      child: CircularProgressIndicator(
                                        value:
                                            loadingProgress
                                                    .expectedTotalBytes !=
                                                null
                                            ? loadingProgress
                                                      .cumulativeBytesLoaded /
                                                  loadingProgress
                                                      .expectedTotalBytes!
                                            : null,
                                        color: kPinkyColor,
                                        strokeWidth: 2,
                                      ),
                                    );
                                  },
                            )
                          : _buildEmptyPhotoIcon(),
                    ),
                  ),
                ),
                SizedBox(height: 12.h),
                Text(
                  'Tap to add or change profile photo',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontFamily: 'Inter',
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyPhotoIcon() {
    return Center(
      child: Icon(Icons.person_outline, color: Colors.grey[400], size: 60.w),
    );
  }

  Widget _buildAboutMeSection(BuildContext context, ProfileData profile) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'About Me',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontFamily: 'Inter',
                  color: Colors.black,
                  fontWeight: FontWeight.w600,
                ),
              ),
              TextButton(
                onPressed: () {},
                child: Text(
                  'Edit',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontFamily: 'Inter',
                    color: const Color(0xFFFF6B9D),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            profile.bio ??
                'Let your personality shine! Tell us about yourself...',
            style: TextStyle(
              fontSize: 14.sp,
              fontFamily: 'Inter',
              color: profile.bio != null ? Colors.black : Colors.grey,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLookingForSection(BuildContext context, ProfileData profile) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'I\'m looking for',
                style: TextStyle(
                  fontSize: 18.sp,
                  fontFamily: 'Inter',
                  color: Colors.black,
                  fontWeight: FontWeight.w600,
                ),
              ),
              TextButton(
                onPressed: () {
                  showEditPreferenceDialog(context, profile);
                },
                child: Text(
                  'Edit',
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontFamily: 'Inter',
                    color: const Color(0xFFFF6B9D),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          _buildInfoRow('Preference', profile.preference ?? 'Not specified'),
          _buildInfoRow(
            'Relationship status',
            profile.relationshipStatus ?? 'Not specified',
          ),
        ],
      ),
    );
  }

  Widget _buildMyBasicsSection(BuildContext context, ProfileData profile) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'My Basics',
            style: TextStyle(
              fontSize: 18.sp,
              fontFamily: 'Inter',
              color: Colors.black,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 12.h),
          _buildEditableInfoRow(
            context,
            'Name',
            profile.fullName,
            'name.png',
            () => showEditNameDialog(context, profile),
          ),
          _buildEditableInfoRow(
            context,
            'Gender',
            profile.gender ?? 'Not specified',
            'gender.png',
            () => showEditGenderDialog(context, profile),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationLanguageSection(
    BuildContext context,
    ProfileData profile,
  ) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Location & Language',
            style: TextStyle(
              fontSize: 16.sp,
              fontFamily: 'Inter',
              color: Colors.black,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 12.h),
          _buildEditableInfoRow(
            context,
            'Location',
            profile.address.address ?? 'Not specified',
            'loc.png',
            () => showEditLocationDialog(context, profile),
          ),
          _buildEditableInfoRow(
            context,
            'Language',
            profile.languages != null && profile.languages!.isNotEmpty
                ? profile.languages!.join(', ')
                : 'Not specified',
            'studied.png',
            () => showEditLanguageDialog(context, profile),
          ),
        ],
      ),
    );
  }

  Widget _buildSchoolWorkSection(BuildContext context, ProfileData profile) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'School and Work',
            style: TextStyle(
              fontSize: 16.sp,
              fontFamily: 'Inter',
              color: Colors.black,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 12.h),
          _buildEditableInfoRow(
            context,
            'Job title',
            profile.jobTitle ?? 'Not specified',
            'jobber.png',
            () => showEditJobTitleDialog(context, profile),
          ),
          _buildEditableInfoRow(
            context,
            'Employer',
            profile.employer ?? 'Not specified',
            'jobber.png',
            () => showEditEmployerDialog(context, profile),
          ),
        ],
      ),
    );
  }

  Widget _buildBasicInformationSection(
    BuildContext context,
    ProfileData profile,
  ) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Basic Information',
            style: TextStyle(
              fontSize: 16.sp,
              fontFamily: 'Inter',
              color: Colors.black,
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: 12.h),
          _buildEditableInfoRow(
            context,
            'Height',
            profile.height > 0 ? '${profile.height}ft' : 'Not specified',
            'height.png',
            () => showEditHeightDialog(context, profile),
          ),
          _buildEditableInfoRow(
            context,
            'Body Type',
            profile.weight > 0 ? '${profile.weight}' : 'Not specified',
            'body_type.png',
            null,
          ),
          _buildEditableInfoRow(
            context,
            'Sign',
            'Not specified',
            'signs.png',
            () {},
          ),
          _buildEditableInfoRow(
            context,
            'Exercise',
            profile.exercise ?? 'Not specified',
            'body_type.png',
            () => showEditExerciseDialog(context, profile),
          ),
          _buildEditableInfoRow(
            context,
            'Education',
            profile.educationLevel ?? 'Not specified',
            'education.png',
            () => showEditEducationDialog(context, profile),
          ),
          _buildEditableInfoRow(
            context,
            'Children',
            profile.noOfKids > 0 ? '${profile.noOfKids}' : 'None',
            'gender.png',
            () => showEditChildrenDialog(context, profile),
          ),
          _buildEditableInfoRow(
            context,
            'Drinking',
            profile.drinks ?? 'Not specified',
            'alcohol.png',
            () {},
          ),
          _buildEditableInfoRow(
            context,
            'Smoking',
            profile.smokes ?? 'Not specified',
            'smoke.png',
            () {},
          ),
          _buildEditableInfoRow(
            context,
            'Pet',
            profile.pets ?? 'Not specified',
            'gender.png',
            () {},
          ),
          _buildEditableInfoRow(
            context,
            'Religion',
            profile.religion ?? 'Not specified',
            'religion.png',
            () => showEditReligionDialog(context, profile),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: Color(0xffe7e7e7)),
          borderRadius: BorderRadius.circular(15),
          color: Colors.white,
        ),
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Image.asset('assets/png/name.png', height: 20, width: 20),
                  SizedBox(width: 5),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontFamily: 'Inter',
                      color: Colors.black,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14.sp,
                  fontFamily: 'Inter',
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEditableInfoRow(
    BuildContext context,
    String label,
    String value,
    String imgPath,
    VoidCallback? onEdit,
  ) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: GestureDetector(
        onTap: onEdit,
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: Color(0xffe7e7e7)),
            borderRadius: BorderRadius.circular(15),
            color: Colors.white,
          ),
          child: Padding(
            padding: const EdgeInsets.all(15.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Image.asset('assets/png/$imgPath', height: 20, width: 20),
                    SizedBox(width: 5),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontFamily: 'Inter',
                        color: Colors.black,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Text(
                      value,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontFamily: 'Inter',
                        color: Colors.black,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (onEdit != null) ...[
                      SizedBox(width: 8.w),
                      Image.asset(
                        'assets/png/enter.png',
                        height: 18,
                        width: 18,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
