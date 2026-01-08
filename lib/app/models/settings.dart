class AppSettings {
  AppSettings({
    required this.defaultDailyTargetMinutes,
    required this.weekStartsOnMonday,
    required this.showSuccessOnly,
    required this.showDistribution,
    required this.timeDisplayMode,
  });

  final int defaultDailyTargetMinutes; // e.g. 180
  final bool weekStartsOnMonday;
  final bool showSuccessOnly;
  final bool showDistribution;
  /// 'auto' (h/m), 'minutes' (분), 'seconds' (초)
  final String timeDisplayMode;

  static AppSettings defaults() => AppSettings(
        defaultDailyTargetMinutes: 180,
        weekStartsOnMonday: true,
        showSuccessOnly: false,
        showDistribution: true,
        timeDisplayMode: 'auto',
      );

  AppSettings copyWith({
    int? defaultDailyTargetMinutes,
    bool? weekStartsOnMonday,
    bool? showSuccessOnly,
    bool? showDistribution,
    String? timeDisplayMode,
  }) {
    return AppSettings(
      defaultDailyTargetMinutes:
          defaultDailyTargetMinutes ?? this.defaultDailyTargetMinutes,
      weekStartsOnMonday: weekStartsOnMonday ?? this.weekStartsOnMonday,
      showSuccessOnly: showSuccessOnly ?? this.showSuccessOnly,
      showDistribution: showDistribution ?? this.showDistribution,
      timeDisplayMode: timeDisplayMode ?? this.timeDisplayMode,
    );
  }

  Map<String, dynamic> toJson() => {
        'defaultDailyTargetMinutes': defaultDailyTargetMinutes,
        'weekStartsOnMonday': weekStartsOnMonday,
        'showSuccessOnly': showSuccessOnly,
        'showDistribution': showDistribution,
        'timeDisplayMode': timeDisplayMode,
      };

  static AppSettings fromJson(Map<String, dynamic> json) {
    return AppSettings(
      defaultDailyTargetMinutes:
          (json['defaultDailyTargetMinutes'] as int?) ?? 180,
      weekStartsOnMonday: (json['weekStartsOnMonday'] as bool?) ?? true,
      showSuccessOnly: (json['showSuccessOnly'] as bool?) ?? false,
      showDistribution: (json['showDistribution'] as bool?) ?? true,
      timeDisplayMode: (json['timeDisplayMode'] as String?) ?? 'auto',
    );
  }
}


