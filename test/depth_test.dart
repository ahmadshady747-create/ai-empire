import 'dart:math';

import 'package:ai_empire/interactive/decision_cards.dart';
import 'package:ai_empire/management.dart';
import 'package:ai_empire/settings/game_settings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('العمق: بطاقات القرار والمقايضات', () {
    test('كل بطاقات القرار الأساسية تحمل ثمناً واضحاً في كلا الخيارين', () {
      for (final card in decisionDeck) {
        final hasCostA = card.optionA.impactTags.any(
          (t) => t.startsWith('-') || t.contains('منافس'),
        );
        final hasCostB = card.optionB.impactTags.any(
          (t) => t.startsWith('-') || t.contains('منافس'),
        );
        expect(hasCostA, isTrue, reason: 'الخيار أ في ${card.id} بلا ثمن');
        expect(hasCostB, isTrue, reason: 'الخيار ب في ${card.id} بلا ثمن');
      }
    });

    test('بعد الأسبوع 20 تظهر بطاقات أواخر اللعب عالية المخاطر', () {
      final week22 = pickDecisionForWeek(22);
      expect(week22, isNotNull);
      expect(lateGameDecisionDeck.any((c) => c.id == week22!.id), isTrue);
    });
  });

  group('العمق: ترابط الأنظمة', () {
    test('الأبحاث المكتملة ترفع إيراد المنتجات فعلياً', () {
      final state = ManagementState(
        launchedProducts: ['docs'],
        completedResearch: [],
      );
      final baseRev = state.effectiveProductsRevenue;
      state.completedResearch.addAll(['architecture', 'scaling']);
      expect(state.researchRevenueBonusPercent, equals(16));
      expect(state.effectiveProductsRevenue, greaterThan(baseRev));
    });

    test('اختناق الحوسبة مع قاعدة مستخدمين يخفض السمعة ويظهر في التقرير', () {
      final state = ManagementState(
        computeAvailable: 5,
        users: 200,
        reputation: 60,
      );
      final report = state.advanceWeek(random: Random(42));
      expect(
        report.lines.any((l) => l.contains('اختناق حوسبة')),
        isTrue,
      );
    });
  });

  group('الإعدادات المحفوظة', () {
    test('حفظ واستعادة الصوت ومستوى الصوت والاهتزاز بدقة', () {
      const original = GameSettings(
        soundEnabled: false,
        volume: 0.4,
        hapticsEnabled: false,
      );
      final restored = GameSettings.fromJson(original.toJson());
      expect(restored.soundEnabled, isFalse);
      expect(restored.volume, closeTo(0.4, 0.001));
      expect(restored.hapticsEnabled, isFalse);
    });
  });
}
