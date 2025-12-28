// lib/features/feed/presentation/screens/filter_screen.dart
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../auth/presentation/widgets/app_appbar.dart';
import '../../../auth/presentation/widgets/custom_btn.dart';
import '../../../utils/theme.dart';
import '../bloc/feed_bloc.dart';
import '../../data/models/feed_models.dart';

class FilterScreen extends HookWidget {
  const FilterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedGender = useState<String?>(null);
    final selectedLocation = useState<Location?>(null);
    final ageRange = useState<RangeValues>(const RangeValues(23, 40));
    final radiusValue = useState<double>(50);
    final selectedCities = useState<Set<String>>({});
    final heightPreference = useState<String?>('Don\'t care');
    final selectedLanguages = useState<Set<String>>({});
    final isInitialized = useState(false);

    useEffect(() {
      // Load cached filters first
      context.read<FeedBloc>().add(const LoadCachedFilterEvent());
      // Then load locations
      context.read<FeedBloc>().add(const LoadLocationsEvent());
      return null;
    }, []);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Narrow your search",
          style: TextStyle(
            fontSize: 18.sp,
            fontFamily: 'Inter',
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          // ADD CLEAR FILTERS BUTTON
          TextButton(
            onPressed: () {
              // Clear all local state
              selectedGender.value = null;
              selectedLocation.value = null;
              ageRange.value = const RangeValues(23, 40);
              radiusValue.value = 50;
              selectedCities.value = {};
              heightPreference.value = 'Don\'t care';
              selectedLanguages.value = {};
              isInitialized.value = false;

              // Clear cached filters
              context.read<FeedBloc>().add(const ClearFiltersEvent());

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Filters cleared'),
                  backgroundColor: Colors.orange,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
              );
            },
            child: Text(
              'Clear',
              style: TextStyle(
                color: AppTheme.primaryColor,
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: BlocListener<FeedBloc, FeedState>(
        listener: (context, state) {
          // IMPROVED: Better initialization logic
          if (state is FilterLoaded && !isInitialized.value) {
            final filter = state.filter;

            // Set gender
            selectedGender.value = filter.gender;

            // Set age range with fallback
            if (filter.ageRangeStart != null && filter.ageRangeEnd != null) {
              final start = double.tryParse(filter.ageRangeStart!) ?? 23;
              final end = double.tryParse(filter.ageRangeEnd!) ?? 40;
              ageRange.value = RangeValues(start, end);
            }

            // Set radius with fallback
            if (filter.radiusStart != null) {
              radiusValue.value = double.tryParse(filter.radiusStart!) ?? 50;
            }

            // Set cities
            if (filter.cities != null && filter.cities!.isNotEmpty) {
              selectedCities.value = Set<String>.from(filter.cities!);
            } else {
              selectedCities.value = {}; // Clear if null
            }

            // Set height preference
            heightPreference.value = filter.heightPreference ?? 'Don\'t care';

            // Set languages
            if (filter.languages != null && filter.languages!.isNotEmpty) {
              selectedLanguages.value = Set<String>.from(filter.languages!);
            } else {
              selectedLanguages.value = {}; // Clear if null
            }

            isInitialized.value = true;
          } else if (state is LocationsLoaded) {
            // Only set default location if none selected AND not initialized
            if (selectedLocation.value == null &&
                state.locations.isNotEmpty &&
                !isInitialized.value) {
              selectedLocation.value = state.locations.first;
            }
          } else if (state is FilterSaved) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Filters applied successfully'),
                backgroundColor: Colors.green,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
            );

            // Reload feed with new filters
            context.read<FeedBloc>().add(const LoadFeedEvent());
            Future.delayed(const Duration(milliseconds: 500), () {
              if (context.mounted) {
                Navigator.pop(context);
              }
            });
          }
        },
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 20.h),

              // Gender Selection
              _buildSectionTitle('Which gender are you looking for?'),
              SizedBox(height: 16.h),
              _buildGenderSelection(selectedGender),

              SizedBox(height: 30.h),

              // Location Selection
              _buildSectionTitle('Location'),
              SizedBox(height: 16.h),
              _buildLocationSection(context, selectedLocation, radiusValue),

              SizedBox(height: 30.h),

              // City Selection
              _buildSectionTitle('Choose Cities'),
              SizedBox(height: 16.h),
              _buildCitySelection(selectedCities),

              SizedBox(height: 30.h),

              // Age Range
              _buildSectionTitle('Preferred age range'),
              SizedBox(height: 16.h),
              _buildAgeRangeSlider(context, ageRange),

              SizedBox(height: 30.h),

              // Height Preference
              _buildSectionTitle('Preferred height range'),
              SizedBox(height: 16.h),
              _buildHeightPreference(heightPreference),

              SizedBox(height: 30.h),

              // Language Selection
              _buildSectionTitle('Language'),
              SizedBox(height: 16.h),
              _buildLanguageSelection(selectedLanguages),

              SizedBox(height: 40.h),

              // Apply Filters Button
              CustomButton(
                bgColor: AppTheme.primaryColor,
                height: 59.h,
                borderRadius: BorderRadius.circular(15.r),
                width: MediaQuery.of(context).size.width,
                onPressed: () {
                  final filter = FeedFilterRequest(
                    gender: selectedGender.value, // Can be null
                    locationId: selectedLocation.value?.id.toString(),
                    ageRangeStart: ageRange.value.start.round().toString(),
                    ageRangeEnd: ageRange.value.end.round().toString(),
                    radiusStart: radiusValue.value.round().toString(),
                    radiusEnd: '10000',
                    cities: selectedCities.value.isNotEmpty
                        ? selectedCities.value.toList()
                        : null, // Properly set to null if empty
                    heightPreference: heightPreference.value,
                    languages: selectedLanguages.value.isNotEmpty
                        ? selectedLanguages.value.toList()
                        : null, // Properly set to null if empty
                    paginationCount: 10,
                  );

                  context.read<FeedBloc>().add(SaveFilterEvent(filter: filter));
                },
                child: Text(
                  "Apply Filters",
                  style: TextStyle(
                    fontSize: 16.sp,
                    color: Colors.white,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              SizedBox(height: 30.h),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16.sp,
        fontFamily: 'Inter',
        color: Colors.black,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildGenderSelection(ValueNotifier<String?> selectedGender) {
    final genders = ['Male', 'Female', 'Gender nonconforming folks'];

    return Column(
      children: genders.map((gender) {
        final isSelected = selectedGender.value == gender;
        return GestureDetector(
          onTap: () => selectedGender.value = gender,
          child: Container(
            margin: EdgeInsets.only(bottom: 12.h),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            decoration: BoxDecoration(
              border: Border.all(
                color: isSelected
                    ? AppTheme.primaryColor
                    : const Color(0xFFE0E0E0),
                width: 1,
              ),
              borderRadius: BorderRadius.circular(12.r),
              color: Colors.white,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  gender,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontFamily: 'Inter',
                    color: Colors.black87,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Container(
                  width: 20.w,
                  height: 20.h,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? AppTheme.primaryColor
                          : Colors.grey[400]!,
                      width: 2,
                    ),
                    color: Colors.white,
                  ),
                  child: isSelected
                      ? Center(
                          child: Container(
                            width: 10.w,
                            height: 10.h,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                        )
                      : null,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildLocationSection(
    BuildContext context,
    ValueNotifier<Location?> selectedLocation,
    ValueNotifier<double> radiusValue,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Up to ${radiusValue.value.round()} miles away',
              style: TextStyle(
                fontSize: 14.sp,
                fontFamily: 'Inter',
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              '${radiusValue.value.round()} mi',
              style: TextStyle(
                fontSize: 14.sp,
                fontFamily: 'Inter',
                color: AppTheme.primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppTheme.primaryColor,
            inactiveTrackColor: Colors.grey[300],
            thumbColor: AppTheme.primaryColor,
            overlayColor: AppTheme.primaryColor.withOpacity(0.2),
            thumbShape: RoundSliderThumbShape(enabledThumbRadius: 8.r),
            overlayShape: RoundSliderOverlayShape(overlayRadius: 16.r),
          ),
          child: Slider(
            value: radiusValue.value,
            min: 1,
            max: 200,
            divisions: 199,
            onChanged: (value) {
              radiusValue.value = value;
            },
          ),
        ),
        SizedBox(height: 16.h),
        BlocBuilder<FeedBloc, FeedState>(
          builder: (context, state) {
            if (state is LocationsLoaded) {
              return _buildLocationDropdown(state.locations, selectedLocation);
            } else if (state is LocationsLoading) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(20.h),
                  child: const CupertinoActivityIndicator(),
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ],
    );
  }

  Widget _buildLocationDropdown(
    List<Location> locations,
    ValueNotifier<Location?> selectedLocation,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      decoration: BoxDecoration(
        border: Border.all(color: const Color(0xFFE0E0E0)),
        borderRadius: BorderRadius.circular(12.r),
        color: Colors.white,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<Location>(
          isExpanded: true,
          value: selectedLocation.value,
          hint: Text(
            'Select Location',
            style: TextStyle(
              fontSize: 15.sp,
              fontFamily: 'Inter',
              color: Colors.grey[600],
            ),
          ),
          icon: Icon(Icons.keyboard_arrow_down, color: Colors.grey[600]),
          items: locations.map((location) {
            return DropdownMenuItem<Location>(
              value: location,
              child: Text(
                location.name,
                style: TextStyle(
                  fontSize: 15.sp,
                  fontFamily: 'Inter',
                  color: Colors.black87,
                ),
              ),
            );
          }).toList(),
          onChanged: (Location? value) {
            selectedLocation.value = value;
          },
        ),
      ),
    );
  }

  Widget _buildCitySelection(ValueNotifier<Set<String>> selectedCities) {
    final cities = [
      'London',
      'Watford',
      'Brighton',
      'Heathrow',
      'Milton Keynes',
      'Cambridge',
      'Southampton',
      'Northampton',
      'Oxford',
    ];

    return Wrap(
      spacing: 8.w,
      runSpacing: 8.h,
      children: cities.map((city) {
        final isSelected = selectedCities.value.contains(city);
        return GestureDetector(
          onTap: () {
            final newSet = Set<String>.from(selectedCities.value);
            if (isSelected) {
              newSet.remove(city);
            } else {
              newSet.add(city);
            }
            selectedCities.value = newSet;
          },
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: isSelected ? AppTheme.primaryColor : Colors.white,
              border: Border.all(
                color: isSelected
                    ? AppTheme.primaryColor
                    : const Color(0xFFE0E0E0),
              ),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(
              city,
              style: TextStyle(
                fontSize: 14.sp,
                fontFamily: 'Inter',
                color: isSelected ? Colors.white : Colors.black87,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildAgeRangeSlider(
    BuildContext context,
    ValueNotifier<RangeValues> ageRange,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Between ${ageRange.value.start.round()} to ${ageRange.value.end.round()}',
              style: TextStyle(
                fontSize: 14.sp,
                fontFamily: 'Inter',
                color: Colors.black87,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              '${ageRange.value.start.round()}-${ageRange.value.end.round()}',
              style: TextStyle(
                fontSize: 14.sp,
                fontFamily: 'Inter',
                color: AppTheme.primaryColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        SizedBox(height: 8.h),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppTheme.primaryColor,
            inactiveTrackColor: Colors.grey[300],
            thumbColor: AppTheme.primaryColor,
            overlayColor: AppTheme.primaryColor.withOpacity(0.2),
            thumbShape: RoundSliderThumbShape(enabledThumbRadius: 8.r),
            overlayShape: RoundSliderOverlayShape(overlayRadius: 16.r),
          ),
          child: RangeSlider(
            values: ageRange.value,
            min: 18,
            max: 65,
            divisions: 47,
            onChanged: (RangeValues values) {
              ageRange.value = values;
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHeightPreference(ValueNotifier<String?> heightPreference) {
    final options = ['Don\'t care', 'Do care'];

    return Column(
      children: options.map((option) {
        final isSelected = heightPreference.value == option;
        return GestureDetector(
          onTap: () => heightPreference.value = option,
          child: Container(
            margin: EdgeInsets.only(bottom: 12.h),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            decoration: BoxDecoration(
              border: Border.all(
                color: isSelected
                    ? AppTheme.primaryColor
                    : const Color(0xFFE0E0E0),
                width: 1,
              ),
              borderRadius: BorderRadius.circular(12.r),
              color: Colors.white,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  option,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontFamily: 'Inter',
                    color: Colors.black87,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Container(
                  width: 20.w,
                  height: 20.h,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected
                          ? AppTheme.primaryColor
                          : Colors.grey[400]!,
                      width: 2,
                    ),
                    color: Colors.white,
                  ),
                  child: isSelected
                      ? Center(
                          child: Container(
                            width: 10.w,
                            height: 10.h,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                        )
                      : null,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildLanguageSelection(ValueNotifier<Set<String>> selectedLanguages) {
    final languages = ['English', 'Dutch', 'French', 'German'];

    return Column(
      children: languages.map((language) {
        final isSelected = selectedLanguages.value.contains(language);
        return GestureDetector(
          onTap: () {
            final newSet = Set<String>.from(selectedLanguages.value);
            if (isSelected) {
              newSet.remove(language);
            } else {
              newSet.add(language);
            }
            selectedLanguages.value = newSet;
          },
          child: Container(
            margin: EdgeInsets.only(bottom: 12.h),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            decoration: BoxDecoration(
              border: Border.all(
                color: isSelected
                    ? AppTheme.primaryColor
                    : const Color(0xFFE0E0E0),
                width: 1,
              ),
              borderRadius: BorderRadius.circular(12.r),
              color: Colors.white,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  language,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontFamily: 'Inter',
                    color: Colors.black87,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Icon(
                  isSelected ? Icons.check_circle : Icons.circle_outlined,
                  color: isSelected ? AppTheme.primaryColor : Colors.grey[400],
                  size: 20.w,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
