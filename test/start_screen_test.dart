import 'package:ai_empire/screens/start_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget wrap(StartScreen screen) {
  return MaterialApp(
    locale: const Locale('ar'),
    home: Directionality(
      textDirection: TextDirection.rtl,
      child: screen,
    ),
  );
}

void main() {
  testWidgets('شاشة البداية: زر لعبة جديدة وزر الإعدادات والإصدار',
      (tester) async {
    var settingsOpened = false;
    await tester.pumpWidget(wrap(StartScreen(
      onStart: () {},
      onOpenSettings: () => settingsOpened = true,
      livesPlayed: 0,
      versionLabel: 'الإصدار 4.2.0+63',
    )));

    expect(find.text('إمبراطورية الذكاء الاصطناعي'), findsOneWidget);
    expect(find.text('لعبة جديدة'), findsOneWidget);
    expect(find.text('الإعدادات'), findsOneWidget);
    expect(find.text('الإصدار 4.2.0+63'), findsOneWidget);
    expect(find.text('متابعة'), findsNothing);
    expect(find.text('تبدأ'), findsOneWidget);
    expect(find.text('تدير'), findsOneWidget);
    expect(find.text('تترك إرثا'), findsOneWidget);

    await tester.tap(find.text('الإعدادات'));
    await tester.pumpAndSettle();
    expect(settingsOpened, isTrue);
  });

  testWidgets('شاشة البداية: زر متابعة يظهر ويعمل عند وجود حفظ',
      (tester) async {
    var continued = false;
    await tester.pumpWidget(wrap(StartScreen(
      onStart: () {},
      onContinue: () => continued = true,
      savedWeek: 12,
      savedCash: 45000,
      livesPlayed: 2,
    )));

    final resume = find.text('متابعة');
    expect(resume, findsOneWidget);
    expect(find.textContaining('الأسبوع 12'), findsOneWidget);
    expect(find.text('بنيتَ 2 شركات حتى الآن'), findsOneWidget);

    await tester.ensureVisible(resume);
    await tester.pumpAndSettle();
    await tester.tap(resume);
    expect(continued, isTrue);
  });
}
