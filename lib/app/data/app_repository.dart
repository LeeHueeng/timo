import '../models/goal.dart';
import '../models/schedule_rule.dart';
import '../models/session.dart';
import '../models/settings.dart';
import 'app_db.dart';
import 'json_file_store.dart';

class AppRepository {
  AppRepository._(this._store);

  static Future<AppRepository> create() async {
    return AppRepository._(JsonFileStore(fileName: 'timo_db.json'));
  }

  final JsonFileStore _store;

  Future<AppDb> load() async {
    final json = await _store.readJsonMap();
    if (json == null) return AppDb.empty();
    try {
      return AppDb.fromJson(json);
    } catch (_) {
      // fallback if corrupted
      return AppDb.empty();
    }
  }

  Future<void> save(AppDb db) => _store.writeJsonMap(db.toJson());

  // Convenience helpers
  Future<void> saveGoals(List<Goal> goals) async {
    final db = await load();
    await save(
      AppDb(
        goals: goals,
        scheduleRules: db.scheduleRules,
        sessions: db.sessions,
        settings: db.settings,
        activeTimer: db.activeTimer,
      ),
    );
  }

  Future<void> saveScheduleRules(List<ScheduleRule> rules) async {
    final db = await load();
    await save(
      AppDb(
        goals: db.goals,
        scheduleRules: rules,
        sessions: db.sessions,
        settings: db.settings,
        activeTimer: db.activeTimer,
      ),
    );
  }

  Future<void> saveSessions(List<Session> sessions) async {
    final db = await load();
    await save(
      AppDb(
        goals: db.goals,
        scheduleRules: db.scheduleRules,
        sessions: sessions,
        settings: db.settings,
        activeTimer: db.activeTimer,
      ),
    );
  }

  Future<void> saveSettings(AppSettings settings) async {
    final db = await load();
    await save(
      AppDb(
        goals: db.goals,
        scheduleRules: db.scheduleRules,
        sessions: db.sessions,
        settings: settings,
        activeTimer: db.activeTimer,
      ),
    );
  }

  Future<void> saveActiveTimer(ActiveTimerState? activeTimer) async {
    final db = await load();
    await save(
      AppDb(
        goals: db.goals,
        scheduleRules: db.scheduleRules,
        sessions: db.sessions,
        settings: db.settings,
        activeTimer: activeTimer,
      ),
    );
  }
}
