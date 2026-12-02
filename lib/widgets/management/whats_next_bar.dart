import 'package:flutter/material.dart';

import '../../data/deterministic_world_deck.dart';
import '../../management.dart';
import '../../story/story_engine.dart';
import '../../theme/empire_theme.dart';
import 'next_milestones.dart';

/// شريط «ما التالي؟» الدائم في أعلى الشاشة:
/// يظل ظاهراً فوق كل الشاشات ليخبر اللاعب بالخطوة التالية المطلوبة بالضبط
/// (فصل قادم، حدث عالمي مجدول، بحث/نموذج نشط، أو تحذير سيولة/حوسبة).
class WhatsNextBar extends StatelessWidget {
  final ManagementState state;
  final Set<String> completedStoryIds;
  final bool hasActiveWorldEvent;
  final VoidCallback onActionTap;

  const WhatsNextBar({
    super.key,
    required this.state,
    required this.completedStoryIds,
    required this.hasActiveWorldEvent,
    required this.onActionTap,
  });

  ({String title, String actionLabel, IconData icon, Color accent})
      _resolveNextStep() {
    final s = state;
    if (s.isBankrupt) {
      return (
        title: 'الشركة مفلسة — ابدأ جولة جديدة من الأعلى',
        actionLabel: 'المكتب',
        icon: Icons.warning_amber_rounded,
        accent: EmpireColors.coral,
      );
    }
    if (hasActiveWorldEvent) {
      return (
        title: 'حدث عالمي مجدول الآن — احسم قرارك ونتائجه ظاهرة',
        actionLabel: 'احسم الآن',
        icon: Icons.gavel_rounded,
        accent: EmpireColors.coral,
      );
    }
    if (s.cash < 15000) {
      return (
        title: 'السيولة منخفضة (${s.cash}) — افتح الخزنة أو أطلق منتجاً',
        actionLabel: 'الخزنة',
        icon: Icons.savings_rounded,
        accent: EmpireColors.amber,
      );
    }
    if (s.computeAvailable < 20) {
      return (
        title: 'الحوسبة منخفضة (${s.computeAvailable} وحدة) — وسّع رفّ الخوادم',
        actionLabel: 'الخوادم',
        icon: Icons.dns_rounded,
        accent: EmpireColors.cyan,
      );
    }
    if (s.activeResearch == null) {
      return (
        title: 'لا يوجد بحث نشط — ابدأ مشروع بحث من مكتب البحث',
        actionLabel: 'مكتب البحث',
        icon: Icons.science_rounded,
        accent: EmpireColors.emerald,
      );
    }
    final nextChapter = nextUpcomingStoryChapter(completedStoryIds);
    if (nextChapter != null) {
      return (
        title:
            'الهدف القادم: ${nextChapter.title} (${nextChapter.progressLabel(s)})',
        actionLabel: 'ملف الفصل',
        icon: Icons.auto_stories_rounded,
        accent: EmpireColors.gold,
      );
    }
    final worldIn = weeksUntilWorldEvent(s.week);
    return (
      title: worldIn == 0
          ? 'حدث عالمي مجدول هذا الأسبوع — راقب هاتف الأخبار'
          : 'الحدث العالمي المجدول القادم بعد $worldIn أسابيع • واصل التقدم نحو الصدارة #1',
      actionLabel: 'الجدول',
      icon: Icons.schedule_rounded,
      accent: EmpireColors.sky,
    );
  }

  @override
  Widget build(BuildContext context) {
    final step = _resolveNextStep();
    return Container(
      key: const Key('whats-next-bar'),
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 6),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: EmpireColors.mahoganyDeep,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: step.accent.withValues(alpha: 0.6),
          width: 1.2,
        ),
      ),
      child: Row(
        children: [
          Icon(step.icon, size: 17, color: step.accent),
          const SizedBox(width: 7),
          const Text(
            'ما التالي؟ ',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: EmpireColors.gold,
            ),
          ),
          Expanded(
            child: Text(
              step.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: EmpireColors.parchment,
              ),
            ),
          ),
          const SizedBox(width: 6),
          InkWell(
            onTap: onActionTap,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: step.accent.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: step.accent.withValues(alpha: 0.5)),
              ),
              child: Text(
                step.actionLabel,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: step.accent,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// نافذة «جدول الأحداث المجدولة» (إضافة مقترحة):
/// تعرض رزمة سيناريوهات العالم الثابتة بمواعيدها الدقيقة ومحفّزاتها الظاهرة
/// ليخطط اللاعب بلا أي عشوائية أو مفاجآت مخفية.
Future<void> showWorldScheduleSheet({
  required BuildContext context,
  required ManagementState state,
  VoidCallback? onOpenRivalShowdown,
}) {
  final schedule = upcomingWorldSchedule(state.week, count: 4);
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: EmpireColors.surface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 22),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Row(
                children: [
                  Icon(Icons.phone_in_talk_rounded, color: EmpireColors.gold),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'هاتف الأخبار — جدول الأحداث المجدولة',
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w900,
                        color: EmpireColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'قانون التنظيم أولاً: صفر عشوائية. كل حدث عالمي مجدول مسبقاً وله محفّز ظاهر ونتائج معلنة قبل التأكيد.',
                style: TextStyle(
                  fontSize: 12,
                  color: EmpireColors.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              for (final item in schedule)
                Container(
                  margin: const EdgeInsets.only(bottom: 9),
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: EmpireColors.bg,
                    borderRadius: BorderRadius.circular(13),
                    border: Border.all(
                      color: item.week == state.week
                          ? EmpireColors.coral
                          : EmpireColors.border,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: EmpireColors.gold.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'الأسبوع ${item.week}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w900,
                                color: EmpireColors.gold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              item.scenario.title,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: EmpireColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        item.scenario.effectSummary,
                        style: const TextStyle(
                          fontSize: 12,
                          color: EmpireColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'التحضير: ${item.scenario.prepHint}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: EmpireColors.cyan,
                        ),
                      ),
                    ],
                  ),
                ),
              if (onOpenRivalShowdown != null) ...[
                const SizedBox(height: 6),
                FilledButton.icon(
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    onOpenRivalShowdown();
                  },
                  icon: const Icon(Icons.gavel_rounded, size: 18),
                  label: const Text('اعقد جلسة قرار سينمائية مع الطاقم حول المنافسين'),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}
