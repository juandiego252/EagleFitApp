class ActivitiesRequest {
  final String activityType;
  final int duration;
  final int? steps;
  final double? distance;
  final DateTime startDateTime;
  final DateTime endDateTime;

  const ActivitiesRequest({
    required this.activityType,
    required this.distance,
    required this.duration,
    required this.steps,
    required this.endDateTime,
    required this.startDateTime,
  });

  Map<String, dynamic> toJson() {
    return {
      'activityType': activityType,
      'duration': duration,
      'steps': steps,
      'distance': distance,
      'startDateTime': startDateTime.toIso8601String(),
      'endDateTime': endDateTime.toIso8601String(),
    };
  }
}
