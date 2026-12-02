import 'package:flutter/material.dart';

/// الهوية البصرية المسرحية لأسلوب المحكمة — الإصدار 4.3.0+64
/// (ماهوغني داكن + ذهبي ملكي + خط Noto Sans Arabic + إضاءة دافئة على المتحدث).
/// تحافظ على جميع أسماء الثوابت السابقة لضمان توافق كل الشاشات والاختبارات.
class EmpireColors {
  const EmpireColors._();

  // لوحة الماهوغني الداكن المسرحي (مستلهمة من قاعة المحكمة الدافئة)
  static const Color bg = Color(0xFF140B09);
  static const Color surface = Color(0xFF1F120E);
  static const Color surfaceElevated = Color(0xFF2B1913);
  static const Color border = Color(0xFF4A3224);

  // ألوان مسرحية إضافية للمكتب التفاعلي والإضاءة الدافئة
  static const Color mahoganyDeep = Color(0xFF0E0705);
  static const Color mahoganyWood = Color(0xFF3A2218);
  static const Color brassLine = Color(0xFF8A6533);
  static const Color warmSpotlight = Color(0xFFFFD87A);
  static const Color parchment = Color(0xFFF3E5CF);

  // الألوان المميزة للمؤشرات وللطاقم (لكل شخصية لونها المميز)
  static const Color cyan = Color(0xFF38C6B8); // سامي المنصور (CTO) والتقنية
  static const Color indigo = Color(0xFF9B7BF7); // البحث والهيبة
  static const Color gold = Color(0xFFE6B84C); // د. ألكسندر فانس والذهبي الرئيسي
  static const Color emerald = Color(0xFF34C77B); // ليلى الحربي (COO) والنقد
  static const Color coral = Color(0xFFE85468); // التنبيهات والتكاليف
  static const Color amber = Color(0xFFF2A93B); // التحذير الدافئ
  static const Color sky = Color(0xFF5AB8F0); // كريم زيدان (الصحفي) والأخبار

  static const Color textPrimary = Color(0xFFFBF6EE);
  static const Color textSecondary = Color(0xFFCBB9A4);
  static const Color textMuted = Color(0xFF8C7765);
}

ThemeData buildEmpireTheme() {
  const colorScheme = ColorScheme.dark(
    primary: EmpireColors.gold,
    onPrimary: Color(0xFF231504),
    primaryContainer: Color(0xFF422C0F),
    onPrimaryContainer: Color(0xFFFFEAB5),
    secondary: EmpireColors.cyan,
    onSecondary: Color(0xFF07221F),
    secondaryContainer: Color(0xFF173632),
    onSecondaryContainer: Color(0xFFC5FAF3),
    tertiary: EmpireColors.indigo,
    onTertiary: Colors.white,
    error: EmpireColors.coral,
    onError: Colors.white,
    surface: EmpireColors.surface,
    onSurface: EmpireColors.textPrimary,
    onSurfaceVariant: EmpireColors.textSecondary,
    outline: EmpireColors.border,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: 'NotoSansArabic',
    colorScheme: colorScheme,
    scaffoldBackgroundColor: EmpireColors.bg,
    appBarTheme: const AppBarTheme(
      backgroundColor: EmpireColors.bg,
      foregroundColor: EmpireColors.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'NotoSansArabic',
        color: EmpireColors.textPrimary,
        fontSize: 18.5,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.1,
      ),
    ),
    cardTheme: const CardThemeData(
      color: EmpireColors.surface,
      elevation: 0,
      margin: EdgeInsets.symmetric(vertical: 5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(18)),
        side: BorderSide(color: EmpireColors.border, width: 1.1),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: EmpireColors.gold,
        foregroundColor: const Color(0xFF231504),
        disabledBackgroundColor: EmpireColors.surfaceElevated,
        disabledForegroundColor: EmpireColors.textMuted,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        textStyle: const TextStyle(
          fontFamily: 'NotoSansArabic',
          fontSize: 15,
          fontWeight: FontWeight.w900,
        ),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: EmpireColors.mahoganyWood,
        foregroundColor: EmpireColors.parchment,
        disabledBackgroundColor: EmpireColors.surfaceElevated,
        disabledForegroundColor: EmpireColors.textMuted,
        elevation: 0,
        side: const BorderSide(color: EmpireColors.brassLine, width: 1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        textStyle: const TextStyle(
          fontFamily: 'NotoSansArabic',
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: EmpireColors.gold,
        disabledForegroundColor: EmpireColors.textMuted,
        side: const BorderSide(color: EmpireColors.border, width: 1.2),
        backgroundColor: EmpireColors.surfaceElevated,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(13),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        textStyle: const TextStyle(
          fontFamily: 'NotoSansArabic',
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: EmpireColors.textSecondary,
        textStyle: const TextStyle(
          fontFamily: 'NotoSansArabic',
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: EmpireColors.gold,
      inactiveTrackColor: EmpireColors.border,
      thumbColor: EmpireColors.gold,
      overlayColor: EmpireColors.gold.withValues(alpha: 0.2),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: EmpireColors.surface,
      surfaceTintColor: Colors.transparent,
      indicatorColor: EmpireColors.gold.withValues(alpha: 0.18),
      height: 62,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontFamily: 'NotoSansArabic',
          fontSize: 12,
          fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
          color: selected ? EmpireColors.gold : EmpireColors.textSecondary,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          size: 22,
          color: selected ? EmpireColors.gold : EmpireColors.textSecondary,
        );
      }),
    ),
    dividerTheme: const DividerThemeData(
      color: EmpireColors.border,
      thickness: 1,
    ),
    textTheme: const TextTheme(
      bodyMedium: TextStyle(
        fontFamily: 'NotoSansArabic',
        color: EmpireColors.textPrimary,
        fontSize: 14,
        height: 1.5,
      ),
      bodySmall: TextStyle(
        fontFamily: 'NotoSansArabic',
        color: EmpireColors.textSecondary,
        fontSize: 12.5,
        height: 1.45,
      ),
      titleLarge: TextStyle(
        fontFamily: 'NotoSansArabic',
        color: EmpireColors.textPrimary,
        fontSize: 20,
        fontWeight: FontWeight.w800,
      ),
      titleMedium: TextStyle(
        fontFamily: 'NotoSansArabic',
        color: EmpireColors.textPrimary,
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
