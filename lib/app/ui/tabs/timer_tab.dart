import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../state/app_scope.dart';
import '../../utils/date_keys.dart';
import '../components/goal_chip.dart';
import '../components/primary_cta_button.dart';
import '../components/progress_bar.dart';
import '../components/timo_card.dart';
import '../utils/formatters.dart';

class TimerTab extends StatelessWidget {
  const TimerTab({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final now = c.nowLocal;
    final stats = c.statsForDate(now);
    final goals = c.goals;
    final selected = c.selectedGoal;

    final dateLabel = DateFormat('M월 d일 (E)', 'ko_KR').format(now);
    final progress = stats.overallTargetSeconds == 0
        ? 0.0
        : stats.totalSeconds / stats.overallTargetSeconds;

    return Scaffold(
      appBar: AppBar(title: const Text('집중 타이머')),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TimoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dateLabel,
                    style: const TextStyle(
                      color: Color(0xFF6B7280),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Text(
                        '오늘',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF111827),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '${formatDurationByMode(seconds: stats.totalSeconds, mode: c.settings.timeDisplayMode)} / ${formatDurationByMode(seconds: stats.overallTargetSeconds, mode: c.settings.timeDisplayMode)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF374151),
                        ),
                      ),
                      const Spacer(),
                      if (stats.successOverall)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF111827),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text(
                            '성공 ✅',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ProgressBar(value: progress, color: const Color(0xFFA8E6CF)),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (selected != null)
              TimoCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: selected.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            selected.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF111827),
                            ),
                          ),
                        ),
                        finalGoalBadge(
                          did: stats.perGoalSuccess[selected.id] ?? false,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '오늘 누적: ${formatDurationByMode(seconds: stats.perGoalSeconds[selected.id] ?? 0, mode: c.settings.timeDisplayMode)}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF374151),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '기준일: ${dateKeyOf(now)}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF9CA3AF),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 14),
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: goals.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, i) {
                  final g = goals[i];
                  return GoalChip(
                    label: g.name,
                    color: g.color,
                    selected: c.selectedGoalId == g.id,
                    onTap: () => c.selectGoal(g.id),
                  );
                },
              ),
            ),
            const Spacer(),
            PrimaryCtaButton(
              label: c.isRunning ? '집중 종료' : '집중 시작',
              backgroundColor: c.isRunning
                  ? const Color(0xFFEF4444)
                  : const Color(0xFF111827),
              onPressed: () async {
                HapticFeedback.mediumImpact();
                if (c.isRunning) {
                  await c.stopTimer();
                } else {
                  final goalId = c.selectedGoalId;
                  if (goalId == null) return;
                  await c.startTimer(goalId: goalId);
                }
              },
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () {
                // MVP: 캘린더 탭에서 세션 리스트 확인
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('세션 로그는 캘린더 탭에서 확인할 수 있어요.')),
                );
              },
              child: const Text('오늘 로그 보기'),
            ),
          ],
        ),
      ),
    );
  }

  Widget finalGoalBadge({required bool did}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: did ? const Color(0xFF10B981) : const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        did ? '달성' : '미달성',
        style: TextStyle(
          color: did ? Colors.white : const Color(0xFF6B7280),
          fontWeight: FontWeight.w800,
          fontSize: 12,
        ),
      ),
    );
  }
}
