import 'package:flutter/material.dart';

import '../../game_feel.dart';
import '../../goals.dart';
import '../../management.dart';
import '../../theme/empire_theme.dart';
import 'ui_components.dart';

/// أسابيع حتى الحدث العالمي التالي (0 = هذا الأسبوع).
/// الأحداث كل 8 أسابيع: 8، 16، 24...
int weeksUntilWorldEvent(int week) =>
    week % 8 == 0 ? 0 : 8 - (week % 8);

/// أسابيع متبقية في كتلة تحديات الأسبوع الحالية (تتجدد كل 4 أسابيع).
int weeksLeftInChallengeBlock(int week) => 4 - ((week - 1) % 4);

/// بطاقة «ما القادم؟» — عدّادات تنازلية لأقرب المعالم، لصنع زخم
/// قريب المدى (2–3 أسابيع) دون تغيير أي رقم توازن: كل سطر يعرض
/// رقما موجودا أصلا (مدد مشاريع، تقدم بحث/تدريب، تحدي أسبوع)
/// بصيغة «بعد كم أسبوع»، فلا يبقى اللاعب يتقدم أسبوعا بعد أسبوع
/// دون أن يرى ما يطارهده.
class NextMilestonesCard extends StatelessWidget {
  final ManagementState state;
  final void Function(int navIndex, int subIndex) onJump;

  const NextMilestonesCard({
    super.key,
    required this.state,
    required this.onJump,
  });

  Widget _row({
    required IconData icon,
    required Color color,
    required String title,
    required String detail,
    Widget? trailing,
    Widget? bar,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w800,
                          color: EmpireColors.textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      detail,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                  ],
                ),
                if (bar != null) ...[
                  const SizedBox(height: 4),
                  bar,
                ],
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            trailing,
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = state;
    final research = s.activeResearch;
    final modelJob = s.activeModelJob;
    final worldIn = weeksUntilWorldEvent(s.week);
    final challenges = weeklyChallenges(
      week: s.week,
      users: s.users,
      modelLevel: s.modelLevel,
      launchedCount: s.launchedProducts.length,
    );
    final nextChallenge =
        challenges.where((c) => !c.done).toList(growable: false);
    final challenge = nextChallenge.isNotEmpty ? nextChallenge.first : null;

    return Container(
      key: const Key('next-milestones-card'),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: EmpireColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: EmpireColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const EmpireSectionHeader(
            title: 'ما القادم؟',
            accent: EmpireColors.gold,
            icon: Icons.hourglass_top_rounded,
          ),
          const SizedBox(height: 6),
          if (research != null)
            _row(
              icon: Icons.science_rounded,
              color: EmpireColors.cyan,
              title: 'بحث: ${research.name}',
              detail:
                  'يكتمل خلال ${research.durationWeeks - research.weeksDone} أسابيع',
              bar: AnimatedBar(
                label: 'تقدم البحث',
                fraction: research.weeksDone / research.durationWeeks,
                color: EmpireColors.cyan,
                compact: true,
              ),
            )
          else
            _row(
              icon: Icons.science_outlined,
              color: EmpireColors.textMuted,
              title: 'لا يوجد بحث نشط',
              detail: 'ابدأ واحدا الآن',
              trailing: FilledButton(
                onPressed: () => onJump(1, 1),
                style: FilledButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  minimumSize: Size.zero,
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                child: const Text('ابدأ بحثا'),
              ),
            ),
          if (modelJob != null)
            _row(
              icon: Icons.psychology_rounded,
              color: EmpireColors.indigo,
              title: 'وظيفة نموذج: ${modelJob.name}',
              detail:
                  'تكتمل خلال ${modelJob.durationWeeks - modelJob.weeksDone} أسابيع',
              bar: AnimatedBar(
                label: 'تقدم الوظيفة',
                fraction: modelJob.weeksDone / modelJob.durationWeeks,
                color: EmpireColors.indigo,
                compact: true,
              ),
            )
          else
            _row(
              icon: Icons.psychology_outlined,
              color: EmpireColors.textMuted,
              title: 'لا توجد وظيفة نموذج نشطة',
              detail: 'ابدأ واحدة الآن',
              trailing: FilledButton(
                onPressed: () => onJump(1, 0),
                style: FilledButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  minimumSize: Size.zero,
                  textStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                child: const Text('ابدأ وظيفة'),
              ),
            ),
          _row(
            icon: Icons.public_rounded,
            color: EmpireColors.sky,
            title: 'حدث عالمي',
            detail: worldIn == 0 ? 'هذا الأسبوع' : 'بعد $worldIn أسابيع',
          ),
          _row(
            icon: Icons.trending_up_rounded,
            color: EmpireColors.emerald,
            title: 'النموذج المستوى ${s.modelLevel}',
            detail: 'بحث ${s.researchProgress}% • تدريب ${s.trainingProgress}%',
            bar: AnimatedBar(
              label: 'تقدم البحث',
              fraction: s.researchProgress / 100,
              color: EmpireColors.emerald,
              compact: true,
            ),
          ),
          if (challenge != null)
            _row(
              icon: Icons.flag_rounded,
              color: EmpireColors.gold,
              title: challenge.title,
              detail:
                  '${challenge.current} / ${challenge.target} • يتجدد بعد ${weeksLeftInChallengeBlock(s.week)} أسابيع',
              bar: AnimatedBar(
                label: 'تقدم التحدي',
                fraction: challenge.progress,
                color: EmpireColors.gold,
                compact: true,
              ),
            )
          else
            _row(
              icon: Icons.emoji_events_rounded,
              color: EmpireColors.gold,
              title: 'كل تحديات الأسبوع مكتملة ✓',
              detail:
                  'تتجدد بعد ${weeksLeftInChallengeBlock(s.week)} أسابيع',
            ),
        ],
      ),
    );
  }
}
