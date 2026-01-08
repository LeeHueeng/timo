import '../models/goal.dart';
import '../models/schedule_rule.dart';
import '../models/session.dart';
import '../models/settings.dart';

class ActiveTimerState {
  ActiveTimerState({required this.goalId, required this.startedAt});

  final String goalId;
  final DateTime startedAt;

  Map<String, dynamic> toJson() => {
    'goalId': goalId,
    'startedAt': startedAt.toIso8601String(),
  };

  static ActiveTimerState fromJson(Map<String, dynamic> json) {
    return ActiveTimerState(
      goalId: json['goalId'] as String,
      startedAt: DateTime.parse(json['startedAt'] as String),
    );
  }
}

class AppDb {
  AppDb({
    required this.goals,
    required this.scheduleRules,
    required this.sessions,
    required this.settings,
    required this.activeTimer,
  });

  final List<Goal> goals;
  final List<ScheduleRule> scheduleRules;
  final List<Session> sessions;
  final AppSettings settings;
  final ActiveTimerState? activeTimer;

  static AppDb empty() => AppDb(
    goals: <Goal>[],
    scheduleRules: <ScheduleRule>[],
    sessions: <Session>[],
    settings: AppSettings.defaults(),
    activeTimer: null,
  );

  Map<String, dynamic> toJson() => {
    'goals': goals.map((e) => e.toJson()).toList(),
    'scheduleRules': scheduleRules.map((e) => e.toJson()).toList(),
    'sessions': sessions.map((e) => e.toJson()).toList(),
    'settings': settings.toJson(),
    'activeTimer': activeTimer?.toJson(),
  };

  static AppDb fromJson(Map<String, dynamic> json) {
    final goalsJson = (json['goals'] as List?) ?? const [];
    final rulesJson = (json['scheduleRules'] as List?) ?? const [];
    final sessionsJson = (json['sessions'] as List?) ?? const [];
    final settingsJson =
        (json['settings'] as Map?)?.cast<String, dynamic>() ?? const {};
    final activeTimerJson = (json['activeTimer'] as Map?)
        ?.cast<String, dynamic>();

    return AppDb(
      goals: goalsJson
          .map((e) => Goal.fromJson((e as Map).cast<String, dynamic>()))
          .toList(),
      scheduleRules: rulesJson
          .map((e) => ScheduleRule.fromJson((e as Map).cast<String, dynamic>()))
          .toList(),
      sessions: sessionsJson
          .map((e) => Session.fromJson((e as Map).cast<String, dynamic>()))
          .toList(),
      settings: AppSettings.fromJson(settingsJson),
      activeTimer: activeTimerJson == null
          ? null
          : ActiveTimerState.fromJson(activeTimerJson),
    );
  }
}
