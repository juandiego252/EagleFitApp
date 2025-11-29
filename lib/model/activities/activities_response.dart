class ActivitiesResponse {
  final int totalSteps;
  final int totalDistance;
  final int totalCalories;
  final int totalActivities;
  final int period;

  const ActivitiesResponse({
    required this.totalSteps,
    required this.totalActivities,
    required this.totalDistance,
    required this.totalCalories,
    required this.period,
  });

  factory ActivitiesResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? json;

    return ActivitiesResponse(
      totalSteps: data['totalSteps'] ?? 0,
      totalActivities: data['totalActivities'] ?? 0,
      totalDistance: data['totalDistance'] ?? 0,
      totalCalories: data['totalCalories'] ?? 0,
      period: data['period'] ?? 0,
    );
  }
}
