import 'dart:convert';

import 'package:ai_empire/data/deterministic_world_deck.dart';
import 'package:ai_empire/game_engine.dart';
import 'package:ai_empire/interactive/hq_pulses.dart';
import 'package:ai_empire/management.dart';
import 'package:ai_empire/screens/management_screen.dart';
import 'package:ai_empire/story/story_engine.dart';
import 'package:ai_empire/widgets/management/cinematic_decision_dialog.dart';
import 'package:ai_empire/widgets/management/interactive_office_scene.dart';
import 'package:ai_empire/widgets/management/neural_minigame_modal.dart';
import 'package:ai_empire/widgets/management/story_dialog.dart';
import 'package:ai_empire/widgets/management/whats_next_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('قانون التنظيم أولاً — صفر عشوائية', () {
    test('تقدّم الأسابيع في ManagementState حتمي 100% بلا تمرير Random', () {
      final a = ManagementState();
      final b = ManagementState();
      for (var i = 0; i < 16; i++) {
        final ra = a.advanceWeek();
        final rb = b.advanceWeek();
        expect(ra.cashAfter, rb.cashAfter);
        expect(ra.usersAfter, rb.usersAfter);
        expect(ra.researchAfter, rb.researchAfter);
        expect(ra.trainingAfter, rb.trainingAfter);
        expect(ra.worldEvent, rb.worldEvent);
        expect(ra.rivalMoves, rb.rivalMoves);
      }
      expect(a.modelLevel, b.modelLevel);
      expect(a.rank, b.rank);
    });

    test('نبضات المقر حتمية تماماً وتعيد نفس النبضتين لنفس الأسبوع والمستوى', () {
      final s1 = ManagementState(week: 4, modelLevel: 2);
      final s2 = ManagementState(week: 4, modelLevel: 2);
      final p1 = generateWeeklyPulses(4, s1);
      final p2 = generateWeeklyPulses(4, s2);
      expect(p1.length, 2);
      expect(p1[0].id, p2[0].id);
      expect(p1[1].id, p2[1].id);
      expect(p1[0].id, isNot(p1[1].id));
    });

    test('اللعبة المصغرة العصبية تتبع جدول موجات حتمي ثابت بلا حظ', () {
      expect(deterministicNeuralWaves.length, 10);
      // العقدة الذهبية تظهر بانتظام في الموجات 3 و6 و9 (الفهارس 2، 5، 8).
      expect(deterministicNeuralWaves[2].primaryIsGold, isTrue);
      expect(deterministicNeuralWaves[5].primaryIsGold, isTrue);
      expect(deterministicNeuralWaves[8].primaryIsGold, isTrue);
      for (final wave in deterministicNeuralWaves) {
        expect({wave.primaryIndex, wave.secondaryIndex, wave.glitchIndex}.length,
            3);
      }
    });

    test('GameEngine يعمل بلا عشوائية ويحافظ على تنوع الشركات بالجدول المتسلسل',
        () {
      final e1 = GameEngine()..newLife();
      final e2 = GameEngine()..newLife();
      expect(e1.person.fullName.isNotEmpty, isTrue);
      expect(e2.person.fullName.isNotEmpty, isTrue);
      expect(e1.currentEvent!.id, 'hook_ai_open');
      expect(e2.currentEvent!.id, 'hook_ai_open');
    });
  });

  group('رزمة سيناريوهات العالم الثابتة وسجل السوابق', () {
    test('جدول الأحداث المجدولة يعيد المواعيد الثابتة 8، 16، 24، 32', () {
      final sched = upcomingWorldSchedule(1, count: 4);
      expect(sched.map((e) => e.week).toList(), [8, 16, 24, 32]);
      expect(sched[0].scenario.id, 'chip_crunch');
      expect(sched[1].scenario.id, 'agent_surge');
      expect(sched[2].scenario.id, 'regulation');
      expect(sched[3].scenario.id, 'chip_crunch');
    });

    test('كل سيناريو عالمي ومواجهة منافسين يعرض نتائج ظاهرة قبل التأكيد', () {
      final state = ManagementState(week: 8, cash: 50000);
      for (final sc in scriptedWorldDeck) {
        expect(sc.triggerLabel.isNotEmpty, isTrue);
        expect(sc.briefingDialogue.isNotEmpty, isTrue);
        expect(sc.options.length, 3);
        for (final opt in sc.options) {
          expect(opt.impactPreview.isNotEmpty, isTrue);
          expect(opt.resultSummary.isNotEmpty, isTrue);
        }
      }
      final showdown = buildRivalShowdownScenario(state);
      expect(showdown.briefingDialogue.length, greaterThanOrEqualTo(2));
      expect(showdown.options.length, 3);
    });

    test('ExecutivePrecedent يُحفظ ويُستعاد عبر JSON دون فقدان', () {
      const item = ExecutivePrecedent(
        week: 8,
        sourceTitle: 'أزمة إمداد رقائق',
        decisionLabel: 'استثمر في الحوسبة فوراً',
        outcomeSummary: 'عوّضت نقص الرقائق بشراء 25 وحدة حوسبة فورية.',
      );
      final restored = ExecutivePrecedent.fromJson(item.toJson());
      expect(restored.week, 8);
      expect(restored.sourceTitle, item.sourceTitle);
      expect(restored.decisionLabel, item.decisionLabel);
      expect(restored.outcomeSummary, item.outcomeSummary);
    });
  });

  group('الفصول القصصية المرقّمة وملفات الفصول', () {
    test('جميع الفصول الستة مرتبة ولها ملف فصل كامل وشروط فتح ظاهرة', () {
      expect(storyChapters.length, greaterThanOrEqualTo(5));
      final state = ManagementState(week: 1, modelLevel: 1);
      for (var i = 0; i < storyChapters.length; i++) {
        final ch = storyChapters[i];
        expect(ch.chapterNumber, i + 1);
        expect(ch.unlockHint.isNotEmpty, isTrue);
        expect(ch.dossier.objective.isNotEmpty, isTrue);
        expect(ch.dossier.rivalsBrief.isNotEmpty, isTrue);
        expect(ch.dossier.resourcesBrief.isNotEmpty, isTrue);
        expect(ch.progressLabel(state).isNotEmpty, isTrue);
      }
      expect(nextUpcomingStoryChapter({})?.id, 'ch1_spark');
      expect(nextUpcomingStoryChapter({'ch1_spark'})?.id, 'ch2_spotlight');
    });

    test('حفظ قديم من 4.2.0 يُحمَّل دون كسر في 4.3.0', () {
      final legacyJson = jsonEncode({
        'week': 9,
        'cash': 77000,
        'modelLevel': 2,
        'users': 210,
        'reputation': 62,
      });
      final restored =
          ManagementState.fromJson(jsonDecode(legacyJson) as Map<String, dynamic>);
      expect(restored.week, 9);
      expect(restored.cash, 77000);
      expect(restored.modelLevel, 2);
      expect(restored.reputation, 62);
    });
  });

  group('واجهات أسلوب المحكمة التفاعلية', () {
    testWidgets('مشهد المكتب التفاعلي يعرض 6 عناصر قابلة للنقر وتستجيب كلها',
        (tester) async {
      final tapped = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: SingleChildScrollView(
                child: InteractiveOfficeScene(
                  companyName: 'إمبراطورية الذكاء',
                  state: ManagementState(),
                  completedStoryCount: 1,
                  hasActiveEvent: false,
                  onTapServers: () => tapped.add('servers'),
                  onTapResearchDesk: () => tapped.add('research'),
                  onTapMarketBoard: () => tapped.add('market'),
                  onTapPhone: () => tapped.add('phone'),
                  onTapVault: () => tapped.add('vault'),
                  onTapChapterDoor: () => tapped.add('door'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (final keyName in [
        'office-hotspot-servers',
        'office-hotspot-research',
        'office-hotspot-market',
        'office-hotspot-phone',
        'office-hotspot-vault',
        'office-hotspot-door',
      ]) {
        await tester.tap(find.byKey(Key(keyName)));
        await tester.pump();
      }
      expect(tapped, ['servers', 'research', 'market', 'phone', 'vault', 'door']);
    });

    testWidgets('شاشة الإدارة تعرض شريط «ما التالي؟» الدائم والمكتب وموارد المكتب الموحّدة',
        (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(const MaterialApp(home: ManagementScreen()));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('unified-office-hud')), findsOneWidget);
      expect(find.byKey(const Key('whats-next-bar')), findsOneWidget);
      expect(find.byKey(const Key('interactive-office-scene')), findsOneWidget);
      expect(find.textContaining('حوسبة:'), findsOneWidget);
      expect(find.textContaining('الموظفون:'), findsOneWidget);
      expect(find.textContaining('السمعة:'), findsOneWidget);
    });

    testWidgets('مشهد القرار السينمائي بآلة كاتبة يعرض معاينة النتائج قبل التأكيد',
        (tester) async {
      final state = ManagementState(week: 8, cash: 50000);
      final scenario = scriptedWorldDeck.first;
      DeterministicDecisionOption? picked;

      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Builder(
              builder: (ctx) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () async {
                      picked = await showCinematicDecisionDialog(
                        context: ctx,
                        scenario: scenario,
                        state: state,
                      );
                    },
                    child: const Text('افتح الجلسة'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('افتح الجلسة'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('cinematic-decision-dialog')), findsOneWidget);

      // متابعة المداولة حتى سطر الطاقم الأخير
      await tester.tap(find.text('متابعة المداولة ◀'));
      await tester.pumpAndSettle();

      // اختيار خيار لعرض معاينة الأثر قبل التأكيد
      await tester.tap(find.text('ادّخر النقد وتجاوز الأزمة بهدوء'));
      await tester.pumpAndSettle();
      expect(find.textContaining('معاينة الأثر قبل التأكيد'), findsOneWidget);

      // التأكيد النهائي
      await tester.tap(find.byKey(const Key('cinematic-confirm-btn')));
      await tester.pumpAndSettle();
      expect(picked, isNotNull);
      expect(picked!.id, 'hold_cash');
    });

    testWidgets('TypewriterArabicText يعرض النص كاملاً عند النقر دون تعليق',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: TypewriterArabicText(
                text: 'مرحباً بك في مكتب القيادة المسرحي.',
                style: TextStyle(fontSize: 14),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('مرحباً بك في مكتب القيادة المسرحي.'), findsOneWidget);
    });

    testWidgets('WhatsNextBar يستجيب للنقر ويعرض الخطوة التالية المطلوبة',
        (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: WhatsNextBar(
                state: ManagementState(week: 2),
                completedStoryIds: const {},
                hasActiveWorldEvent: false,
                onActionTap: () => tapped = true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('ما التالي؟ '), findsOneWidget);
      await tester.tap(find.text('مكتب البحث'));
      await tester.pump();
      expect(tapped, isTrue);
    });
  });
}
