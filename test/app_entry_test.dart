import 'dart:convert';

import 'package:ai_empire/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('تثبيت نظيف يفتح شاشة البداية أولاً بلا زر متابعة',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const LifeApp());
    await tester.pumpAndSettle();

    expect(find.text('إمبراطورية الذكاء الاصطناعي'), findsOneWidget);
    expect(find.text('لعبة جديدة'), findsOneWidget);
    expect(find.text('الإعدادات'), findsOneWidget);
    expect(find.text('متابعة'), findsNothing);
    expect(find.text('تقدم أسبوعا ⏭️'), findsNothing);

    await tester.tap(find.text('لعبة جديدة'));
    await tester.pumpAndSettle();

    expect(find.text('تقدم أسبوعا ⏭️'), findsOneWidget);
  });

  testWidgets('وجود حفظ يظهر زر متابعة ويستأنف الإدارة المحفوظة دون كسر',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'ai_management_v1': jsonEncode({'week': 7, 'cash': 9999}),
    });
    await tester.pumpWidget(const LifeApp());
    await tester.pumpAndSettle();

    expect(find.text('متابعة'), findsOneWidget);
    await tester.tap(find.text('متابعة'));
    await tester.pumpAndSettle();

    expect(find.textContaining('تم استئناف إدارة محفوظة'), findsOneWidget);
    expect(find.text('الأسبوع 7'), findsOneWidget);
    expect(find.text('النقد: 9999'), findsOneWidget);

    await tester.tap(find.text('تقدم أسبوعا ⏭️'));
    await tester.pumpAndSettle();
    expect(find.text('الأسبوع 8'), findsOneWidget);
  });
}
