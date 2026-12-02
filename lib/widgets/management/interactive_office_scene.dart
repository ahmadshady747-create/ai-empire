import 'package:flutter/material.dart';

import '../../management.dart';
import '../../story/story_engine.dart';
import '../../theme/empire_theme.dart';
import 'next_milestones.dart';

/// «العالم هو القائمة» — مشهد المكتب التنفيذي المسرحي التفاعلي بأسلوب المحكمة:
/// 6 عناصر حية قابلة للنقر داخل مكتب ماهوغني دافئ بإضاءة مسرحية:
/// 1) رفّ الخوادم = الحوسبة
/// 2) مكتب البحث = المشاريع والنماذج
/// 3) لوحة السوق = السوق والمنافسون
/// 4) الهاتف = الأخبار وجدول الأحداث المجدولة
/// 5) الخزنة = المال والائتمان
/// 6) الباب = الفصول القصصية وملفاتها
class InteractiveOfficeScene extends StatelessWidget {
  final String companyName;
  final ManagementState state;
  final int completedStoryCount;
  final bool hasActiveEvent;
  final VoidCallback onTapServers;
  final VoidCallback onTapResearchDesk;
  final VoidCallback onTapMarketBoard;
  final VoidCallback onTapPhone;
  final VoidCallback onTapVault;
  final VoidCallback onTapChapterDoor;

  const InteractiveOfficeScene({
    super.key,
    required this.companyName,
    required this.state,
    required this.completedStoryCount,
    required this.hasActiveEvent,
    required this.onTapServers,
    required this.onTapResearchDesk,
    required this.onTapMarketBoard,
    required this.onTapPhone,
    required this.onTapVault,
    required this.onTapChapterDoor,
  });

  @override
  Widget build(BuildContext context) {
    final s = state;
    final worldIn = weeksUntilWorldEvent(s.week);
    final moodAccent = s.isBankrupt
        ? EmpireColors.coral
        : s.leadershipVictory
            ? EmpireColors.emerald
            : EmpireColors.gold;

    return Container(
      key: const Key('interactive-office-scene'),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: moodAccent.withValues(alpha: 0.65),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: EmpireColors.mahoganyDeep.withValues(alpha: 0.6),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18.5),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _MahoganyOfficePainter(
                  accent: moodAccent,
                  computeRatio: (s.computeAvailable / 200).clamp(0.0, 1.0),
                  reputationRatio: (s.reputation / 100).clamp(0.0, 1.0),
                  hasAlert: hasActiveEvent || s.isBankrupt,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // لافتة القاعة / المكتب
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: EmpireColors.mahoganyDeep.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: EmpireColors.gold.withValues(alpha: 0.55),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.account_balance_rounded,
                              size: 14,
                              color: moodAccent,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'مكتب القيادة — $companyName',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w900,
                                color: EmpireColors.parchment,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: EmpireColors.gold.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'انقر على أي غرض',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: EmpireColors.gold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // الصف الخلفي المسرحي: رفّ الخوادم + لوحة السوق + الباب (الفصول)
                  Row(
                    children: [
                      Expanded(
                        child: _OfficePropHotspot(
                          hotspotKey: const Key('office-hotspot-servers'),
                          icon: Icons.dns_rounded,
                          title: 'رفّ الخوادم',
                          subtitle: 'الحوسبة',
                          badge: '${s.computeAvailable} وحدة',
                          accent: EmpireColors.cyan,
                          onTap: onTapServers,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _OfficePropHotspot(
                          hotspotKey: const Key('office-hotspot-market'),
                          icon: Icons.analytics_rounded,
                          title: 'لوحة السوق',
                          subtitle: 'السوق والمنافسون',
                          badge: 'الترتيب #${s.rank}',
                          accent: EmpireColors.indigo,
                          onTap: onTapMarketBoard,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _OfficePropHotspot(
                          hotspotKey: const Key('office-hotspot-door'),
                          icon: Icons.door_front_door_rounded,
                          title: 'باب الفصول',
                          subtitle: 'الفصول القصصية',
                          badge: '$completedStoryCount/${storyChapters.length}',
                          accent: EmpireColors.gold,
                          onTap: onTapChapterDoor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // الصف الأمامي المسرحي: مكتب البحث + الهاتف + الخزنة
                  Row(
                    children: [
                      Expanded(
                        child: _OfficePropHotspot(
                          hotspotKey: const Key('office-hotspot-research'),
                          icon: Icons.science_rounded,
                          title: 'مكتب البحث',
                          subtitle: 'المشاريع والنماذج',
                          badge: s.activeResearch != null
                              ? s.activeResearch!.name
                              : 'مستوى ${s.modelLevel}',
                          accent: EmpireColors.emerald,
                          onTap: onTapResearchDesk,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _OfficePropHotspot(
                          hotspotKey: const Key('office-hotspot-phone'),
                          icon: hasActiveEvent
                              ? Icons.ring_volume_rounded
                              : Icons.phone_in_talk_rounded,
                          title: 'هاتف الأخبار',
                          subtitle: 'الأحداث المجدولة',
                          badge: hasActiveEvent
                              ? 'حدث عاجل!'
                              : (worldIn == 0
                                  ? 'هذا الأسبوع'
                                  : 'بعد $worldIn أسابيع'),
                          accent: hasActiveEvent
                              ? EmpireColors.coral
                              : EmpireColors.sky,
                          pulseGlow: hasActiveEvent,
                          onTap: onTapPhone,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _OfficePropHotspot(
                          hotspotKey: const Key('office-hotspot-vault'),
                          icon: Icons.savings_rounded,
                          title: 'الخزنة',
                          subtitle: 'المال والائتمان',
                          badge: '${s.cash}',
                          accent: s.cash < 15000
                              ? EmpireColors.coral
                              : EmpireColors.gold,
                          onTap: onTapVault,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OfficePropHotspot extends StatelessWidget {
  final Key hotspotKey;
  final IconData icon;
  final String title;
  final String subtitle;
  final String badge;
  final Color accent;
  final bool pulseGlow;
  final VoidCallback onTap;

  const _OfficePropHotspot({
    required this.hotspotKey,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.accent,
    this.pulseGlow = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: hotspotKey,
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          constraints: const BoxConstraints(minHeight: 92),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 9),
          decoration: BoxDecoration(
            color: EmpireColors.mahoganyDeep.withValues(alpha: 0.78),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: pulseGlow
                  ? accent
                  : accent.withValues(alpha: 0.55),
              width: pulseGlow ? 1.8 : 1.15,
            ),
            boxShadow: pulseGlow
                ? [
                    BoxShadow(
                      color: accent.withValues(alpha: 0.3),
                      blurRadius: 12,
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 20, color: accent),
              ),
              const SizedBox(height: 5),
              Text(
                title,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: EmpireColors.parchment,
                ),
              ),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10,
                  color: EmpireColors.textSecondary,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  badge,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// رسّام خلفية المكتب الماهوغني المسرحي (جدران خشبية + إضاءة علوية دافئة + خطوط نحاسية).
class _MahoganyOfficePainter extends CustomPainter {
  final Color accent;
  final double computeRatio;
  final double reputationRatio;
  final bool hasAlert;

  const _MahoganyOfficePainter({
    required this.accent,
    required this.computeRatio,
    required this.reputationRatio,
    required this.hasAlert,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final bgRect = Offset.zero & size;
    // خلفية خشب الماهوغني الدافئ
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF281611),
          Color(0xFF1A0E0B),
          Color(0xFF110806),
        ],
      ).createShader(bgRect);
    canvas.drawRect(bgRect, bgPaint);

    // ألواح الخشب العمودية المسرحية
    final panelPaint = Paint()
      ..color = EmpireColors.brassLine.withValues(alpha: 0.14)
      ..strokeWidth = 1;
    for (var i = 1; i < 6; i++) {
      final x = size.width * (i / 6);
      canvas.drawLine(Offset(x, 0), Offset(x, size.height * 0.68), panelPaint);
    }

    // خط إفريز نحاسي فاصل بين الجدار وأرضية المكتب
    final horizonY = size.height * 0.62;
    final brassPaint = Paint()
      ..color = EmpireColors.gold.withValues(alpha: 0.28)
      ..strokeWidth = 1.6;
    canvas.drawLine(Offset(0, horizonY), Offset(size.width, horizonY), brassPaint);

    // مخروط إضاءة مسرحية دافئة من الأعلى
    final spotlightPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0, -1.0),
        radius: 1.25,
        colors: [
          (hasAlert ? EmpireColors.coral : EmpireColors.warmSpotlight)
              .withValues(alpha: 0.24),
          accent.withValues(alpha: 0.08),
          Colors.transparent,
        ],
      ).createShader(bgRect);
    canvas.drawRect(bgRect, spotlightPaint);

    // مؤشر بصري خفيف لنبض الحوسبة والسمعة في شريط السقف
    final ledWidth = (size.width - 32) * computeRatio;
    final ledPaint = Paint()
      ..color = EmpireColors.cyan.withValues(alpha: 0.35)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      const Offset(16, 4),
      Offset(16 + ledWidth, 4),
      ledPaint,
    );

    final repWidth = (size.width - 32) * reputationRatio;
    final repPaint = Paint()
      ..color = EmpireColors.gold.withValues(alpha: 0.4)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(16, size.height - 4),
      Offset(16 + repWidth, size.height - 4),
      repPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _MahoganyOfficePainter oldDelegate) =>
      oldDelegate.accent != accent ||
      oldDelegate.computeRatio != computeRatio ||
      oldDelegate.reputationRatio != reputationRatio ||
      oldDelegate.hasAlert != hasAlert;
}
