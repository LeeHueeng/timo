class ScheduleRule {
  ScheduleRule({
    required this.id,
    required this.goalId,
    required this.weekdaysBitmask,
    required this.targetMinutes,
    this.startTimeMinutes,
    this.endTimeMinutes,
    this.focusRecommendEnabled = false,
  });

  final String id;
  final String goalId;

  /// Monday=bit0 ... Sunday=bit6
  final int weekdaysBitmask;

  /// e.g. 180 for 3h
  final int targetMinutes;

  /// minutes since 00:00 (optional)
  final int? startTimeMinutes;
  final int? endTimeMinutes;

  final bool focusRecommendEnabled;

  bool includesWeekday(int weekday1to7) {
    final index = (weekday1to7 - 1).clamp(0, 6);
    return (weekdaysBitmask & (1 << index)) != 0;
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'goalId': goalId,
    'weekdaysBitmask': weekdaysBitmask,
    'targetMinutes': targetMinutes,
    'startTimeMinutes': startTimeMinutes,
    'endTimeMinutes': endTimeMinutes,
    'focusRecommendEnabled': focusRecommendEnabled,
  };

  static ScheduleRule fromJson(Map<String, dynamic> json) {
    return ScheduleRule(
      id: json['id'] as String,
      goalId: json['goalId'] as String,
      weekdaysBitmask: json['weekdaysBitmask'] as int,
      targetMinutes: json['targetMinutes'] as int,
      startTimeMinutes: json['startTimeMinutes'] as int?,
      endTimeMinutes: json['endTimeMinutes'] as int?,
      focusRecommendEnabled: (json['focusRecommendEnabled'] as bool?) ?? false,
    );
  }
}
