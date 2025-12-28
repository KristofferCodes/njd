// lib/features/date/data/models/date_response_models.dart

/// Model specifically for responding to date requests
/// Represents one option from the requester's availability
class DateResponseOption {
  final int locationId;
  final String locationName;
  final String date;
  final String time;

  DateResponseOption({
    required this.locationId,
    required this.locationName,
    required this.date,
    required this.time,
  });

  factory DateResponseOption.fromJson(Map<String, dynamic> json) {
    return DateResponseOption(
      locationId: json['location_id'] ?? 0,
      locationName: json['location_name'] ?? '',
      date: json['date'] ?? '',
      time: json['time'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'location_id': locationId,
      'location_name': locationName,
      'date': date,
      'time': time,
    };
  }

  /// Convert to API submission format
  Map<String, dynamic> toSubmissionFormat() {
    return {'location_id': locationId, 'date': date, 'time': time};
  }
}
