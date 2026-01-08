import 'package:flutter/material.dart';

import '../../state/app_scope.dart';
import '../components/timo_card.dart';

class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final settings = c.settings;

    return Scaffold(
      appBar: AppBar(title: const Text('세팅')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
        children: [
          TimoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '기본 하루 목표',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    IconButton(
                      onPressed: () => c.updateSettings(
                        settings.copyWith(
                          defaultDailyTargetMinutes:
                              (settings.defaultDailyTargetMinutes - 15).clamp(
                                15,
                                12 * 60,
                              ),
                        ),
                      ),
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          '${settings.defaultDailyTargetMinutes}분',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => c.updateSettings(
                        settings.copyWith(
                          defaultDailyTargetMinutes:
                              (settings.defaultDailyTargetMinutes + 15).clamp(
                                15,
                                12 * 60,
                              ),
                        ),
                      ),
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          TimoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '시간 표시 단위',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF111827),
                  ),
                ),
                const SizedBox(height: 10),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'auto', label: Text('자동(시간/분)')),
                    ButtonSegment(value: 'minutes', label: Text('분/시간')),
                    ButtonSegment(value: 'seconds', label: Text('초')),
                  ],
                  selected: {settings.timeDisplayMode},
                  onSelectionChanged: (s) {
                    final v = s.first;
                    c.updateSettings(settings.copyWith(timeDisplayMode: v));
                  },
                ),
                const SizedBox(height: 6),
                const Text(
                  '캘린더/타이머의 시간 표기 형식을 바꿉니다.',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          TimoCard(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text(
                    '주 시작 요일: 월요일',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  value: settings.weekStartsOnMonday,
                  onChanged: (v) => c.updateSettings(
                    settings.copyWith(weekStartsOnMonday: v),
                  ),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text(
                    '캘린더: 하루 성공만 표시',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: const Text('분포 스트립을 숨깁니다.'),
                  value: settings.showSuccessOnly,
                  onChanged: (v) =>
                      c.updateSettings(settings.copyWith(showSuccessOnly: v)),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text(
                    '캘린더: 목표 분포 표시',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: const Text('날짜 셀 하단에 목표별 색 비율 스트립'),
                  value: settings.showDistribution,
                  onChanged: (v) =>
                      c.updateSettings(settings.copyWith(showDistribution: v)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          TimoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  '데이터/동기화(2차)',
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF111827),
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'MVP는 로컬 저장(JSON) 기반입니다.\n2차에서 iCloud 동기화/백업을 추가할 수 있어요.',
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
}
