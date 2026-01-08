import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../models/session.dart';
import '../../state/app_controller.dart';
import '../../state/app_scope.dart';
import '../../utils/date_keys.dart';
import '../components/progress_bar.dart';
import '../components/timo_card.dart';
import '../utils/formatters.dart';

class CalendarTab extends StatefulWidget {
  const CalendarTab({super.key});

  @override
  State<CalendarTab> createState() => _CalendarTabState();
}

class _CalendarTabState extends State<CalendarTab> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final selected = _selectedDay ?? DateTime.now();
    final stats = c.statsForDate(selected);
    final dateLabel = DateFormat('M월 d일 (E)', 'ko_KR').format(selected);

    final sessions = _sessionsForDay(c.sessions, dateKeyOf(selected));

    return Scaffold(
      appBar: AppBar(title: const Text('캘린더')),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
        child: ListView(
          children: [
            TimoCard(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: TableCalendar(
                firstDay: DateTime.utc(2020, 1, 1),
                lastDay: DateTime.utc(2035, 12, 31),
                focusedDay: _focusedDay,
                rowHeight: 60,
                locale: 'ko_KR',
                startingDayOfWeek: c.settings.weekStartsOnMonday
                    ? StartingDayOfWeek.monday
                    : StartingDayOfWeek.sunday,
                selectedDayPredicate: (day) =>
                    _selectedDay != null && isSameDay(day, _selectedDay),
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                },
                onPageChanged: (day) => setState(() => _focusedDay = day),
                headerStyle: const HeaderStyle(
                  titleCentered: true,
                  formatButtonVisible: false,
                  leftChevronIcon: Icon(Icons.chevron_left),
                  rightChevronIcon: Icon(Icons.chevron_right),
                ),
                calendarStyle: const CalendarStyle(
                  outsideDaysVisible: false,
                  cellMargin: EdgeInsets.symmetric(horizontal: 2, vertical: 3),
                  // builder에서 직접 그립니다.
                  todayDecoration: BoxDecoration(),
                  selectedDecoration: BoxDecoration(),
                ),
                calendarBuilders: CalendarBuilders(
                  defaultBuilder: (context, day, focusedDay) =>
                      _DayCell(day: day, focusedDay: focusedDay),
                  todayBuilder: (context, day, focusedDay) =>
                      _DayCell(day: day, focusedDay: focusedDay, isToday: true),
                  selectedBuilder: (context, day, focusedDay) => _DayCell(
                    day: day,
                    focusedDay: focusedDay,
                    isSelected: true,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            TimoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        dateLabel,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF111827),
                        ),
                      ),
                      const Spacer(),
                      if (stats.successOverall)
                        const Text('✅', style: TextStyle(fontSize: 18)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '총 집중: ${formatDurationByMode(seconds: stats.totalSeconds, mode: c.settings.timeDisplayMode)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF374151),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ProgressBar(
                    value: stats.overallTargetSeconds == 0
                        ? 0
                        : stats.totalSeconds / stats.overallTargetSeconds,
                    color: const Color(0xFFA8E6CF),
                  ),
                  const SizedBox(height: 14),
                  ..._perGoalRows(context, stats),
                  const SizedBox(height: 14),
                  const Text(
                    '세션 타임라인',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF111827),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (sessions.isEmpty)
                    const Text(
                      '기록이 없어요.',
                      style: TextStyle(
                        color: Color(0xFF6B7280),
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  else
                    ...sessions.map((s) => _SessionRow(session: s)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _perGoalRows(BuildContext context, DayStats stats) {
    final c = AppScope.of(context);
    final items = stats.perGoalSeconds.entries.toList()
      ..sort(
        (MapEntry<String, int> a, MapEntry<String, int> b) =>
            b.value.compareTo(a.value),
      );
    if (items.isEmpty) {
      return const [
        Text(
          '목표별 기록이 없어요.',
          style: TextStyle(
            color: Color(0xFF6B7280),
            fontWeight: FontWeight.w700,
          ),
        ),
      ];
    }
    return items.map((e) {
      var name = '알 수 없음';
      var color = const Color(0xFFE5E7EB);
      for (final g in c.allGoals) {
        if (g.id == e.key) {
          name = g.name;
          color = g.color;
          break;
        }
      }
      final target = stats.perGoalTargetSeconds[e.key] ?? 0;
      final actual = e.value;
      final ratio = target <= 0 ? 0.0 : actual / target;

      final String stateLabel;
      final IconData stateIcon;
      final Color stateColor;
      if (target > 0 && actual >= target) {
        stateLabel = '달성';
        stateIcon = Icons.celebration;
        stateColor = const Color(0xFF10B981);
      } else if (actual > 0) {
        stateLabel = '진행중';
        stateIcon = Icons.timelapse;
        stateColor = const Color(0xFFF59E0B);
      } else {
        stateLabel = '미실행';
        stateIcon = Icons.warning_amber_rounded;
        stateColor = const Color(0xFFEF4444);
      }

      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF111827),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: stateColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(stateIcon, size: 14, color: stateColor),
                      const SizedBox(width: 6),
                      Text(
                        stateLabel,
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                          color: stateColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  '목표 ${target > 0 ? formatDurationByMode(seconds: target, mode: c.settings.timeDisplayMode) : '미설정'}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF6B7280),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '실제 ${formatDurationByMode(seconds: actual, mode: c.settings.timeDisplayMode)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF374151),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: Container(
                height: 10,
                color: const Color(0xFFF3F4F6),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: ratio.clamp(0, 1),
                    child: Container(color: color.withOpacity(0.9)),
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  List<Session> _sessionsForDay(List<Session> all, String dateKey) {
    final filtered = all.where((e) => e.dateKey == dateKey).toList()
      ..sort((a, b) => a.startAt.compareTo(b.startAt));
    return filtered;
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.focusedDay,
    this.isToday = false,
    this.isSelected = false,
  });

  final DateTime day;
  final DateTime focusedDay;
  final bool isToday;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final stats = c.statsForDate(day);

    final goalColors = {for (final g in c.allGoals) g.id: g.color};

    // “일정별” 우선: 그날 스케줄 타겟이 있는 목표들
    final scheduled = stats.perGoalTargetSeconds.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // 스케줄이 없으면, 그날 실제 기록이 있는 목표를 표시
    final actualOnly = stats.perGoalSeconds.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final entries = scheduled.isNotEmpty ? scheduled : actualOnly;

    final numberBg = isSelected
        ? const Color(0xFF10B981)
        : (isToday ? const Color(0xFF111827) : null);
    final numberFg = numberBg == null ? const Color(0xFF111827) : Colors.white;

    final showBars = c.settings.showDistribution && !c.settings.showSuccessOnly;
    final showSuccessOnly = c.settings.showSuccessOnly;

    return LayoutBuilder(
      builder: (context, constraints) {
        // TableCalendar가 셀 높이를 52px 정도로 제한하는 경우가 있어, 그 안에서도
        // 무조건 오버플로우가 안 나도록 “컴팩트 모드”로 렌더링합니다.
        final maxH = constraints.maxHeight;
        final maxLines = maxH < 50 ? 1 : 2;
        final showRemain = maxH >= 56;

        final visible = entries.take(maxLines).toList();
        final remain = entries.length - visible.length;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
          child: Column(
            mainAxisSize: MainAxisSize.max,
            children: [
              Container(
                width: 20,
                height: 20,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: numberBg,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${day.day}',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 10.5,
                    color: numberFg,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              if (showSuccessOnly && stats.successOverall)
                const Icon(
                  Icons.check_circle,
                  size: 11,
                  color: Color(0xFF10B981),
                )
              else if (showBars && visible.isNotEmpty) ...[
                for (final e in visible)
                  _ScheduleBarRow(
                    color: goalColors[e.key] ?? const Color(0xFFE5E7EB),
                    actualSeconds: stats.perGoalSeconds[e.key] ?? 0,
                    targetSeconds: scheduled.isNotEmpty
                        ? e.value
                        : (stats.perGoalSeconds[e.key] ?? 0),
                  ),
                if (remain > 0 && showRemain)
                  Padding(
                    padding: const EdgeInsets.only(top: 1),
                    child: Text(
                      '+$remain',
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF9CA3AF),
                      ),
                    ),
                  ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _ScheduleBarRow extends StatelessWidget {
  const _ScheduleBarRow({
    required this.color,
    required this.actualSeconds,
    required this.targetSeconds,
  });

  final Color color;
  final int actualSeconds;
  final int targetSeconds;

  @override
  Widget build(BuildContext context) {
    final ratio = targetSeconds <= 0 ? 0.0 : actualSeconds / targetSeconds;

    // 아이콘 규칙:
    // - 완료(>=100%): 성공 아이콘
    // - 일부(>0): 중간 아이콘
    // - 0: 위험 아이콘
    final IconData icon;
    final Color iconColor;
    if (actualSeconds >= targetSeconds && targetSeconds > 0) {
      icon = Icons.check_circle;
      iconColor = const Color(0xFF10B981);
    } else if (actualSeconds > 0) {
      icon = Icons.timelapse;
      iconColor = const Color(0xFFF59E0B);
    } else {
      icon = Icons.warning_amber_rounded;
      iconColor = const Color(0xFFEF4444);
    }

    return Padding(
      padding: const EdgeInsets.only(top: 1),
      child: Row(
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: Container(
                height: 4,
                color: const Color(0xFFF3F4F6),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: ratio.clamp(0, 1),
                    child: Container(color: color.withOpacity(0.95)),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Icon(icon, size: 9, color: iconColor),
        ],
      ),
    );
  }
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({required this.session});

  final Session session;

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final goal = c.allGoals.firstWhere(
      (g) => g.id == session.goalId,
      orElse: () => c.allGoals.first,
    );
    final timeFmt = DateFormat('HH:mm');
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: goal.color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              goal.name,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: Color(0xFF111827),
              ),
            ),
          ),
          Text(
            '${timeFmt.format(session.startAt)}~${timeFmt.format(session.endAt)}',
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: Color(0xFF6B7280),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            formatHms(session.durationSeconds),
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              color: Color(0xFF374151),
            ),
          ),
        ],
      ),
    );
  }
}
