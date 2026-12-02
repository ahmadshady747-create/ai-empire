import 'dart:convert';

import 'package:ai_empire/management.dart';
import 'package:ai_empire/screens/management_screen.dart';
import 'package:ai_empire/widgets/management/next_milestones.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// اختبارات إيقاع الجولة 1: التسريع الحقيقي، والعدّادات التنازلية،
/// ومفترق الدقيقة الأولى. الأرقام هنا من التشخيص المقاس
/// (PACING_DIAGNOSIS.md): «4×» كانت تتقدم أسبوعا واحدا دائما.
void main() {
  test('عدّاد الحدث العالمي: كل 8 أسابيع، وصفر في أسبوع الحدث نفسه',
      () {
    expect(weeksUntilWorldEvent(1), 7);
    expect(weeksUntilWorldEvent(7), 1);
    expect(weeksUntilWorldEvent(8), 0);
    expect(weeksUntilWorldEvent(9), 7);
    expect(weeksUntilWorldEvent(16), 0);
    expect(weeksUntilWorldEvent(24), 0);
  });

  test('عدّاد كتلة التحدي: يتجدد كل 4 أسابيع', () {
    expect(weeksLeftInChallengeBlock(1), 4);
    expect(weeksLeftInChallengeBlock(4), 1);
    expect(weeksLeftInChallengeBlock(5), 4);
    expect(weeksLeftInChallengeBlock(8), 1);
  });

  testWidgets('«4×» من الأسبوع 1 تتقدم 4 أسابيع: بطاقة قرار وقصة لا توقفانها',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
        const MaterialApp(home: ManagementScreen()));
    await tester.pumpAndSettle();
    expect(find.text('الأسبوع 1'), findsOneWidget);
    await tester.tap(find.text('4× ⏩'));
    await tester.pumpAndSettle();
    // بطاقة قرار الأسبوع 2 وفصل القصة 1 (الأسبوع 3) لا يقطعان الدفعة.
    expect(find.text('الأسبوع 5'), findsOneWidget);
  });

  testWidgets('«4×» تتوقف عند حدث عالمي فقط: من الأسبوع 6 تصل الأسبوع 9',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'ai_management_v1':
          jsonEncode(ManagementState(week: 6, cash: 150000).toJson()),
      // إيقاف القصة في هذا الاختبار لتبقى نافذة الحدث وحدها ظاهرة.
      'ai_settings_v40': jsonEncode({
        'sound': true,
        'vol': 0.8,
        'haptics': true,
        'vfx': true,
        'unlockAll': false,
        'autoPause': true,
        'story': false,
      }),
    });
    await tester.pumpWidget(
        const MaterialApp(home: ManagementScreen()));
    await tester.pumpAndSettle();
    expect(find.text('الأسبوع 6'), findsOneWidget);
    await tester.tap(find.text('4× ⏩'));
    await tester.pumpAndSettle();
    // لعبت الدفعة الأسابيع 6 و7 و8: بطاقة قرار الأسبوع 8 لم توقفها،
    // وحدث الأسبوع 8 العالمي أوقفها بعد 3 أسابيع لا 4.
    expect(find.text('الأسبوع 9'), findsOneWidget);
    expect(find.byKey(const Key('world-event-scene')), findsOneWidget);
    // المشهد أسفل بطاقة «ما القادم؟» الجديدة فقد يكون خارج الشاشة
    // في نافذة الاختبار — تمريره إلى الظهور قبل النقر عليه.
    await tester.ensureVisible(find.text('ادّخر النقد: لا إجراء الآن'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ادّخر النقد: لا إجراء الآن'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('world-event-scene')), findsNothing);
  });

  testWidgets(
      'الدقيقة الأولى: بطاقة «ما القادم؟» ظاهرة، والخطوة 1 مفترق بحث/منتج',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
        const MaterialApp(home: ManagementScreen()));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('next-milestones-card')), findsOneWidget);
    expect(find.text('ما القادم؟'), findsOneWidget);
    await tester.tap(find.text('تقدم أسبوعا ⏭️'));
    await tester.pumpAndSettle();
    // نصا الزرين الكاملين (التلميح يذكر العبارتين أيضا، فالنص
    // الجزئي يجدهما مرتين).
    expect(
        find.text('ابدأ مشروع بحث (مواءمة وأمان — 5000، 4 أسابيع)'),
        findsOneWidget);
    expect(
        find.text('أطلق أول منتج (روبوت محادثة — 9000، إيراد 600/أسبوع)'),
        findsOneWidget);
    // إطلاق المنتج قرار إداري حقيقي: ينقل التعليم إلى الخطوة 3.
    // الزر أسفل بطاقة «ما القادم؟» فقد يكون خارج الشاشة في نافذة
    // الاختبار — تمريره إلى الظهور قبل النقر عليه.
    await tester.ensureVisible(
        find.text('أطلق أول منتج (روبوت محادثة — 9000، إيراد 600/أسبوع)'));
    await tester.pumpAndSettle();
    await tester.tap(
        find.text('أطلق أول منتج (روبوت محادثة — 9000، إيراد 600/أسبوع)'));
    await tester.pumpAndSettle();
    expect(find.textContaining('الخطوة 3 من 3'), findsOneWidget);
  });
}
