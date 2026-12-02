import 'package:flutter/material.dart';

import 'theme/empire_theme.dart';

/// مشهد حدث العالم التفاعلي بأسلوب المحكمة (صفر عشوائية):
/// يعرض المحفّز الظاهر والنتائج الرقمية الكاملة لكل قرار قبل التأكيد،
/// مع إمكانية فتح جلسة قرار سينمائية مع الطاقم (سامي، ليلى، كريم، فانس).
class WorldEventScene extends StatelessWidget {
  final String eventName;
  final String eventEffect;
  final int streakWeeks;
  final bool canBuyCompute;
  final bool canStartResearch;
  final VoidCallback onBuyCompute;
  final VoidCallback onStartResearch;
  final VoidCallback onSaveCash;
  final VoidCallback? onOpenCinematicSession;

  const WorldEventScene({
    super.key,
    required this.eventName,
    required this.eventEffect,
    required this.streakWeeks,
    required this.canBuyCompute,
    required this.canStartResearch,
    required this.onBuyCompute,
    required this.onStartResearch,
    required this.onSaveCash,
    this.onOpenCinematicSession,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('world-event-scene'),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            EmpireColors.gold.withValues(alpha: 0.16),
            EmpireColors.surface,
            EmpireColors.mahoganyDeep,
          ],
        ),
        border: Border.all(
          color: EmpireColors.gold.withValues(alpha: 0.72),
          width: 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(
                    color: EmpireColors.gold.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.public_rounded,
                    size: 22,
                    color: EmpireColors.gold,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'مشهد حدث العالم',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: EmpireColors.gold,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: EmpireColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: EmpireColors.border),
                  ),
                  child: Text(
                    'سلسلة أسابيعك دون إفلاس: $streakWeeks',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: EmpireColors.gold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: EmpireColors.mahoganyDeep,
                borderRadius: BorderRadius.circular(9),
                border: Border.all(color: EmpireColors.border),
              ),
              child: const Text(
                'رزمة سيناريوهات ثابتة (صفر عشوائية) • كل النتائج معروضة قبل التأكيد',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: EmpireColors.cyan,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              eventName,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: EmpireColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              eventEffect,
              style: const TextStyle(
                fontSize: 13.5,
                color: EmpireColors.textSecondary,
              ),
            ),
            if (onOpenCinematicSession != null) ...[
              const SizedBox(height: 10),
              FilledButton.icon(
                key: const Key('world-event-cinematic-btn'),
                onPressed: onOpenCinematicSession,
                icon: const Icon(Icons.gavel_rounded, size: 18),
                label: const Text('اعقد جلسة قرار سينمائية مع الطاقم (آلة كاتبة)'),
              ),
            ],
            const SizedBox(height: 10),
            const Text(
              'كيف ترد إداريا؟ اختر إجراء واحدا — أثره يظهر فورا في أرقامك:',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: EmpireColors.textPrimary,
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: canBuyCompute ? onBuyCompute : null,
              icon: const Icon(Icons.memory_rounded, size: 18),
              label: Text(
                canBuyCompute
                    ? 'استثمر في الحوسبة: شراء 25 وحدة (4000)'
                    : 'شراء الحوسبة غير متاح الآن',
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 2, bottom: 6, right: 6),
              child: Text(
                'النتيجة قبل التأكيد: -4000 نقد • +25 وحدة حوسبة متاحة فوراً',
                style: TextStyle(
                  fontSize: 11,
                  color: EmpireColors.textSecondary,
                ),
              ),
            ),
            OutlinedButton.icon(
              onPressed: canStartResearch ? onStartResearch : null,
              icon: const Icon(Icons.science_rounded, size: 18),
              label: Text(
                canStartResearch
                    ? 'ركّز على البحث: ابدأ أول مشروع بحث بمقدورك'
                    : 'بدء البحث غير متاح الآن',
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 2, bottom: 6, right: 6),
              child: Text(
                'النتيجة قبل التأكيد: بدء أقرب مشروع بحث متاح بخصم تكلفته المعلنة',
                style: TextStyle(
                  fontSize: 11,
                  color: EmpireColors.textSecondary,
                ),
              ),
            ),
            OutlinedButton.icon(
              onPressed: onSaveCash,
              icon: const Icon(Icons.savings_rounded, size: 18),
              label: const Text('ادّخر النقد: لا إجراء الآن'),
            ),
            const Padding(
              padding: EdgeInsets.only(top: 2, right: 6),
              child: Text(
                'النتيجة قبل التأكيد: 0 تكلفة نقدية • حفظ كامل السيولة للأسبوع القادم',
                style: TextStyle(
                  fontSize: 11,
                  color: EmpireColors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
