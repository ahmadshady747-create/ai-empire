import 'package:flutter/material.dart';

import '../theme/empire_theme.dart';

/// شاشة البداية الحقيقية (الإصدار 4.2.0+63):
/// تظهر عند كل تشغيل مع عنوان اللعبة، زر لعبة جديدة، زر متابعة (عند وجود حفظ فقط)،
/// زر الإعدادات، ورقم الإصدار. عربية RTL بالكامل وتعمل دون إنترنت.
class StartScreen extends StatelessWidget {
  final VoidCallback onStart;
  final VoidCallback? onContinue;
  final VoidCallback? onOpenSettings;
  final VoidCallback? onManagement;
  final String? savedName;
  final int? savedAge;
  final int? savedWeek;
  final int? savedCash;
  final int livesPlayed;
  final String versionLabel;

  const StartScreen({
    super.key,
    required this.onStart,
    this.onContinue,
    this.onOpenSettings,
    this.onManagement,
    this.savedName,
    this.savedAge,
    this.savedWeek,
    this.savedCash,
    required this.livesPlayed,
    this.versionLabel = 'الإصدار 4.3.0+64',
  });

  @override
  Widget build(BuildContext context) {
    final hasContinue = onContinue != null;
    final continueSubtitle = savedWeek != null
        ? 'الأسبوع $savedWeek${savedCash != null ? ' • النقد $savedCash' : ''}'
        : (savedName != null
            ? 'شركة $savedName (عمر ${savedAge ?? 0})'
            : null);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: EmpireColors.surfaceElevated,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: EmpireColors.border),
                        ),
                        child: Text(
                          versionLabel,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: EmpireColors.textSecondary,
                          ),
                        ),
                      ),
                      if (onOpenSettings != null)
                        IconButton.filledTonal(
                          onPressed: onOpenSettings,
                          tooltip: 'الإعدادات',
                          icon: const Icon(Icons.settings_rounded),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    '🤖',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 68),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'إمبراطورية الذكاء الاصطناعي',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w900,
                      color: EmpireColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'من مرآب صغير إلى إمبراطورية. قراراتك أنت.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.6,
                      color: EmpireColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Row(
                    children: [
                      Expanded(child: _Step(icon: '🚀', label: 'تبدأ')),
                      SizedBox(width: 8),
                      Text('›', style: TextStyle(fontSize: 22)),
                      SizedBox(width: 8),
                      Expanded(child: _Step(icon: '🧭', label: 'تدير')),
                      SizedBox(width: 8),
                      Text('›', style: TextStyle(fontSize: 22)),
                      SizedBox(width: 8),
                      Expanded(child: _Step(icon: '🏛️', label: 'تترك إرثا')),
                    ],
                  ),
                  const SizedBox(height: 28),
                  if (hasContinue) ...[
                    FilledButton.icon(
                      onPressed: onContinue,
                      icon: const Icon(Icons.play_arrow_rounded),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        textStyle: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      label: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('متابعة'),
                          if (continueSubtitle != null)
                            Text(
                              continueSubtitle,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (hasContinue)
                    OutlinedButton.icon(
                      onPressed: onStart,
                      icon: const Icon(Icons.rocket_launch_rounded),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        textStyle: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      label: const Text('لعبة جديدة'),
                    )
                  else
                    FilledButton.icon(
                      onPressed: onStart,
                      icon: const Icon(Icons.rocket_launch_rounded),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        textStyle: const TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      label: const Text('لعبة جديدة'),
                    ),
                  if (onOpenSettings != null) ...[
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: onOpenSettings,
                      icon: const Icon(Icons.settings_rounded),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        textStyle: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      label: const Text('الإعدادات'),
                    ),
                  ],
                  if (onManagement != null) ...[
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: onManagement,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: const Text('لوحة الإدارة 📊'),
                    ),
                  ],
                  if (livesPlayed > 0) ...[
                    const SizedBox(height: 14),
                    Text(
                      'بنيتَ $livesPlayed ${livesPlayed == 1 ? 'شركة' : 'شركات'} حتى الآن',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 13,
                        color: EmpireColors.textSecondary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 22),
                  const Text(
                    'لعبة محاكاة عربية مجانية، تعمل دون إنترنت، ولا تجمع أي بيانات. كل الشركات والأحداث خيالية بالكامل.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: EmpireColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  final String icon;
  final String label;

  const _Step({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
      decoration: BoxDecoration(
        color: EmpireColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: EmpireColors.border),
      ),
      child: Column(
        children: [
          Text(icon, style: const TextStyle(fontSize: 24)),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: EmpireColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
