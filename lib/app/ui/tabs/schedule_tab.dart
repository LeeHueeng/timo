import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../models/schedule_rule.dart';
import '../../state/app_scope.dart';
import '../components/timo_card.dart';

class ScheduleTab extends StatelessWidget {
  const ScheduleTab({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('집중 일정세팅'),
        actions: [
          IconButton(
            onPressed: () => _showAddGoal(context),
            icon: const Icon(Icons.add),
            tooltip: '목표 추가',
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
        children: [
          for (final g in c.allGoals)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: TimoCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: g.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            g.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF111827),
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => _showEditRule(context, goalId: g.id),
                          child: const Text('요일/시간 설정'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _rulesSummary(context, goalId: g.id),
                  ],
                ),
              ),
            ),
          TimoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'iOS 집중모드/방해금지 안내(2차)',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF111827),
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'MVP에서는 앱이 시스템 Focus를 직접 제어하지 않고,\n단축어(Shortcuts) 자동화 설정 가이드를 제공하는 방향으로 설계합니다.',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _rulesSummary(BuildContext context, {required String goalId}) {
    final c = AppScope.of(context);
    final rules = c.rules.where((r) => r.goalId == goalId).toList();
    if (rules.isEmpty) {
      return const Text(
        '반복 일정이 없어요. “요일/시간 설정”에서 추가해보세요.',
        style: TextStyle(color: Color(0xFF6B7280), fontWeight: FontWeight.w700),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: rules.map((r) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text(
            '- ${_weekdaysLabel(r.weekdaysBitmask)} · ${r.targetMinutes}분',
            style: const TextStyle(
              color: Color(0xFF374151),
              fontWeight: FontWeight.w800,
            ),
          ),
        );
      }).toList(),
    );
  }

  String _weekdaysLabel(int mask) {
    const labels = ['월', '화', '수', '목', '금', '토', '일'];
    final out = <String>[];
    for (var i = 0; i < 7; i++) {
      if ((mask & (1 << i)) != 0) out.add(labels[i]);
    }
    return out.isEmpty ? '선택 없음' : out.join(',');
  }

  Future<void> _showAddGoal(BuildContext context) async {
    final c = AppScope.of(context);
    final nameCtrl = TextEditingController();
    String colorHex = '#A8E6CF';
    final colors = const [
      '#A8E6CF', // mint
      '#B39DDB', // lilac
      '#FFCCBC', // peach
      '#B3E5FC', // sky
      '#FFE082', // yellow
      '#C8E6C9', // green
    ];

    await showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('목표 추가'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: '목표명'),
              ),
              const SizedBox(height: 12),
              const Text('색상', style: TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: colors.map((hex) {
                  final selected = hex == colorHex;
                  return GestureDetector(
                    onTap: () {
                      colorHex = hex;
                      (context as Element).markNeedsBuild();
                    },
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: Color(
                          int.parse('FF${hex.replaceAll('#', '')}', radix: 16),
                        ),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: selected
                              ? const Color(0xFF111827)
                              : const Color(0xFFE5E7EB),
                          width: selected ? 2 : 1,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('취소'),
            ),
            FilledButton(
              onPressed: () async {
                final name = nameCtrl.text.trim();
                if (name.isEmpty) return;
                await c.addGoal(name: name, colorHex: colorHex);
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('추가'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showEditRule(
    BuildContext context, {
    required String goalId,
  }) async {
    final c = AppScope.of(context);
    final uuid = const Uuid();

    // MVP: goal당 1개 rule만 빠르게 편집 (추후 여러 rule 확장)
    final existing = c.rules.where((r) => r.goalId == goalId).toList();
    final rule = existing.isNotEmpty
        ? existing.first
        : ScheduleRule(
            id: uuid.v4(),
            goalId: goalId,
            weekdaysBitmask: 0,
            targetMinutes: 180,
          );

    var mask = rule.weekdaysBitmask;
    var targetMinutes = rule.targetMinutes;

    await showDialog<void>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('요일/목표시간 설정'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '요일',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: List.generate(7, (i) {
                      const labels = ['월', '화', '수', '목', '금', '토', '일'];
                      final on = (mask & (1 << i)) != 0;
                      return FilterChip(
                        label: Text(labels[i]),
                        selected: on,
                        onSelected: (_) {
                          setState(() {
                            mask ^= (1 << i);
                          });
                        },
                      );
                    }),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    '목표 시간(분)',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => setState(() {
                          targetMinutes = (targetMinutes - 15).clamp(
                            15,
                            12 * 60,
                          );
                        }),
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Expanded(
                        child: Center(
                          child: Text(
                            '$targetMinutes분',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => setState(() {
                          targetMinutes = (targetMinutes + 15).clamp(
                            15,
                            12 * 60,
                          );
                        }),
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                    ],
                  ),
                  Slider(
                    min: 15,
                    max: 12 * 60,
                    divisions: (12 * 60 - 15) ~/ 15,
                    value: targetMinutes.toDouble(),
                    onChanged: (v) => setState(() => targetMinutes = v.round()),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('취소'),
                ),
                FilledButton(
                  onPressed: () async {
                    final next = ScheduleRule(
                      id: rule.id,
                      goalId: goalId,
                      weekdaysBitmask: mask,
                      targetMinutes: targetMinutes,
                      startTimeMinutes: rule.startTimeMinutes,
                      endTimeMinutes: rule.endTimeMinutes,
                      focusRecommendEnabled: rule.focusRecommendEnabled,
                    );
                    await c.upsertScheduleRule(next);
                    if (context.mounted) Navigator.pop(context);
                  },
                  child: const Text('저장'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
