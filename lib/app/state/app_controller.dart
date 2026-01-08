import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../data/app_db.dart';
import '../data/app_repository.dart';
import '../models/goal.dart';
import '../models/schedule_rule.dart';
import '../models/session.dart';
import '../models/settings.dart';
import '../platform/live_activity.dart';
import '../utils/date_keys.dart';

class DayStats {
  DayStats({
    required this.dateKey,
    required this.totalSeconds,
    required this.perGoalSeconds,
    required this.overallTargetSeconds,
    required this.successOverall,
    required this.perGoalSuccess,
    required this.perGoalTargetSeconds,
  });

  final String dateKey;
  final int totalSeconds;
  final Map<String, int> perGoalSeconds;
  final int overallTargetSeconds;
  final bool successOverall;
  final Map<String, bool> perGoalSuccess;
  final Map<String, int> perGoalTargetSeconds;
}

class AppController extends ChangeNotifier {
  AppController({required AppRepository repository})
    : _repo = repository,
      _uuid = const Uuid();

  final AppRepository _repo;
  final Uuid _uuid;

  AppDb _db = AppDb.empty();
  String? _selectedGoalId;
  Timer? _ticker;

  bool get isReady => _isReady;
  bool _isReady = false;

  AppDb get db => _db;
  AppSettings get settings => _db.settings;

  List<Goal> get goals => _db.goals.where((g) => g.isActive).toList();
  List<Goal> get allGoals => _db.goals;
  List<ScheduleRule> get rules => _db.scheduleRules;
  List<Session> get sessions => _db.sessions;

  ActiveTimerState? get activeTimer => _db.activeTimer;
  bool get isRunning => activeTimer != null;

  String? get selectedGoalId => _selectedGoalId ?? goals.firstOrNull?.id;
  Goal? get selectedGoal => selectedGoalId == null
      ? null
      : _db.goals.firstWhereOrNull((g) => g.id == selectedGoalId);

  DateTime get nowLocal => DateTime.now();

  Future<void> init() async {
    _db = await _repo.load();
    _isReady = true;

    // set default selected goal
    _selectedGoalId = _db.activeTimer?.goalId ?? _db.goals.firstOrNull?.id;

    // seed data if empty (nice UX for first run)
    if (_db.goals.isEmpty) {
      final seeded = _seedInitialGoals();
      _db = AppDb(
        goals: seeded,
        scheduleRules: <ScheduleRule>[],
        sessions: <Session>[],
        settings: _db.settings,
        activeTimer: _db.activeTimer,
      );
      await _repo.save(_db);
    }

    _startTicker();
    notifyListeners();
  }

  void disposeController() {
    _ticker?.cancel();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!_isReady) return;
      // UI refresh for running timer / progress
      notifyListeners();
    });
  }

  void selectGoal(String goalId) {
    _selectedGoalId = goalId;
    notifyListeners();
  }

  List<Goal> _seedInitialGoals() {
    return [
      Goal(id: _uuid.v4(), name: '공부', colorHex: '#A8E6CF', isActive: true),
      Goal(id: _uuid.v4(), name: '업무', colorHex: '#B39DDB', isActive: true),
      Goal(id: _uuid.v4(), name: '운동', colorHex: '#FFCCBC', isActive: true),
    ];
  }

  // ---------- Goals ----------
  Future<void> addGoal({required String name, required String colorHex}) async {
    final goal = Goal(
      id: _uuid.v4(),
      name: name,
      colorHex: colorHex,
      isActive: true,
    );
    _db = AppDb(
      goals: [..._db.goals, goal],
      scheduleRules: _db.scheduleRules,
      sessions: _db.sessions,
      settings: _db.settings,
      activeTimer: _db.activeTimer,
    );
    await _repo.save(_db);
    _selectedGoalId ??= goal.id;
    notifyListeners();
  }

  Future<void> updateGoal(Goal updated) async {
    _db = AppDb(
      goals: _db.goals.map((g) => g.id == updated.id ? updated : g).toList(),
      scheduleRules: _db.scheduleRules,
      sessions: _db.sessions,
      settings: _db.settings,
      activeTimer: _db.activeTimer,
    );
    await _repo.save(_db);
    notifyListeners();
  }

  // ---------- Schedule ----------
  Future<void> upsertScheduleRule(ScheduleRule rule) async {
    final exists = _db.scheduleRules.any((r) => r.id == rule.id);
    final nextRules = exists
        ? _db.scheduleRules.map((r) => r.id == rule.id ? rule : r).toList()
        : [..._db.scheduleRules, rule];

    _db = AppDb(
      goals: _db.goals,
      scheduleRules: nextRules,
      sessions: _db.sessions,
      settings: _db.settings,
      activeTimer: _db.activeTimer,
    );
    await _repo.save(_db);
    notifyListeners();
  }

  // ---------- Settings ----------
  Future<void> updateSettings(AppSettings next) async {
    _db = AppDb(
      goals: _db.goals,
      scheduleRules: _db.scheduleRules,
      sessions: _db.sessions,
      settings: next,
      activeTimer: _db.activeTimer,
    );
    await _repo.save(_db);
    notifyListeners();
  }

  // ---------- Timer ----------
  Future<void> startTimer({required String goalId}) async {
    if (isRunning) return;
    final startedAt = DateTime.now();
    final active = ActiveTimerState(goalId: goalId, startedAt: startedAt);

    _db = AppDb(
      goals: _db.goals,
      scheduleRules: _db.scheduleRules,
      sessions: _db.sessions,
      settings: _db.settings,
      activeTimer: active,
    );
    await _repo.save(_db);
    _selectedGoalId = goalId;
    final goalName =
        _db.goals.firstWhereOrNull((g) => g.id == goalId)?.name ?? '집중 중';
    await LiveActivity.start(
      goalId: goalId,
      goalName: goalName,
      startedAt: startedAt,
    );
    notifyListeners();
  }

  Future<void> stopTimer() async {
    final active = _db.activeTimer;
    if (active == null) return;

    final endAt = DateTime.now();
    final segments = _splitByMidnight(startAt: active.startedAt, endAt: endAt);

    final newSessions = [
      ..._db.sessions,
      ...segments.map((seg) {
        final seconds = seg.$2.difference(seg.$1).inSeconds;
        return Session(
          id: _uuid.v4(),
          goalId: active.goalId,
          startAt: seg.$1,
          endAt: seg.$2,
          durationSeconds: seconds.clamp(0, 1 << 31),
          dateKey: dateKeyOf(seg.$1),
        );
      }),
    ];

    _db = AppDb(
      goals: _db.goals,
      scheduleRules: _db.scheduleRules,
      sessions: newSessions,
      settings: _db.settings,
      activeTimer: null,
    );
    await _repo.save(_db);
    await LiveActivity.stop();
    notifyListeners();
  }

  List<(DateTime, DateTime)> _splitByMidnight({
    required DateTime startAt,
    required DateTime endAt,
  }) {
    if (!endAt.isAfter(startAt)) return const [];
    final out = <(DateTime, DateTime)>[];
    var cursor = startAt;
    while (dateKeyOf(cursor) != dateKeyOf(endAt)) {
      final next = startOfNextDay(cursor);
      out.add((cursor, next));
      cursor = next;
    }
    out.add((cursor, endAt));
    return out;
  }

  // ---------- Stats ----------
  DayStats statsForDate(DateTime dateLocal) {
    final key = dateKeyOf(dateLocal);
    final perGoalSeconds = <String, int>{};
    var total = 0;

    for (final s in _db.sessions.where((e) => e.dateKey == key)) {
      perGoalSeconds[s.goalId] =
          (perGoalSeconds[s.goalId] ?? 0) + s.durationSeconds;
      total += s.durationSeconds;
    }

    // include running timer contribution if same day
    final active = _db.activeTimer;
    if (active != null) {
      final now = DateTime.now();
      // only count from start of today or active.startAt (whichever later) for today's display
      if (key == dateKeyOf(now)) {
        final from = active.startedAt.isAfter(startOfDay(now))
            ? active.startedAt
            : startOfDay(now);
        final extra = now.difference(from).inSeconds;
        if (extra > 0) {
          perGoalSeconds[active.goalId] =
              (perGoalSeconds[active.goalId] ?? 0) + extra;
          total += extra;
        }
      }
    }

    final weekday = dateLocal.weekday; // 1..7
    final perGoalTargetSeconds = <String, int>{};
    var overallTargetSeconds = 0;

    for (final r in _db.scheduleRules) {
      if (!r.includesWeekday(weekday)) continue;
      final sec = r.targetMinutes * 60;
      perGoalTargetSeconds[r.goalId] =
          (perGoalTargetSeconds[r.goalId] ?? 0) + sec;
      overallTargetSeconds += sec;
    }
    if (overallTargetSeconds == 0) {
      overallTargetSeconds = _db.settings.defaultDailyTargetMinutes * 60;
    }

    final perGoalSuccess = <String, bool>{};
    for (final entry in perGoalTargetSeconds.entries) {
      final did =
          (perGoalSeconds[entry.key] ?? 0) >= entry.value && entry.value > 0;
      perGoalSuccess[entry.key] = did;
    }
    final successOverall =
        total >= overallTargetSeconds && overallTargetSeconds > 0;

    return DayStats(
      dateKey: key,
      totalSeconds: total,
      perGoalSeconds: perGoalSeconds,
      overallTargetSeconds: overallTargetSeconds,
      successOverall: successOverall,
      perGoalSuccess: perGoalSuccess,
      perGoalTargetSeconds: perGoalTargetSeconds,
    );
  }
}

extension _IterableFirstOrNull<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
}

extension _IterableFirstWhereOrNull<T> on Iterable<T> {
  T? firstWhereOrNull(bool Function(T) test) {
    for (final e in this) {
      if (test(e)) return e;
    }
    return null;
  }
}
