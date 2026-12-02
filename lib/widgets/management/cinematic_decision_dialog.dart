import 'package:flutter/material.dart';

import '../../data/deterministic_world_deck.dart';
import '../../management.dart';
import '../../story/story_engine.dart';
import '../../theme/empire_theme.dart';
import 'story_dialog.dart';

/// مشهد قرار سينمائي بأسلوب المحكمة (لأحداث العالم الكبرى ومواجهات المنافسين):
/// - حوار عربي RTL بأسلوب الآلة الكاتبة مع الطاقم (سامي، ليلى، كريم، فانس)
/// - إضاءة دافئة على المتحدث ولون مميز لكل شخصية
/// - معاينة إلزامية للنتائج الدقيقة قبل التأكيد النهائي (صفر عشوائية)
Future<DeterministicDecisionOption?> showCinematicDecisionDialog({
  required BuildContext context,
  required ScriptedWorldScenario scenario,
  required ManagementState state,
}) {
  return showDialog<DeterministicDecisionOption>(
    context: context,
    barrierDismissible: true,
    builder: (_) => _CinematicDecisionBody(
      scenario: scenario,
      state: state,
    ),
  );
}

class _CinematicDecisionBody extends StatefulWidget {
  final ScriptedWorldScenario scenario;
  final ManagementState state;

  const _CinematicDecisionBody({
    required this.scenario,
    required this.state,
  });

  @override
  State<_CinematicDecisionBody> createState() => _CinematicDecisionBodyState();
}

class _CinematicDecisionBodyState extends State<_CinematicDecisionBody> {
  int _lineIndex = 0;
  DeterministicDecisionOption? _selectedForConfirm;

  @override
  Widget build(BuildContext context) {
    final lines = widget.scenario.briefingDialogue;
    final currentLine = lines[_lineIndex];
    final profile = storyCast[currentLine.speaker]!;
    final isLastLine = _lineIndex >= lines.length - 1;

    return Dialog(
      key: const Key('cinematic-decision-dialog'),
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: RadialGradient(
            center: const Alignment(0, -0.9),
            radius: 1.4,
            colors: [
              profile.color.withValues(alpha: 0.26),
              EmpireColors.surface,
              EmpireColors.mahoganyDeep,
            ],
          ),
          border: Border.all(
            color: EmpireColors.gold.withValues(alpha: 0.8),
            width: 1.6,
          ),
          boxShadow: [
            BoxShadow(
              color: EmpireColors.warmSpotlight.withValues(alpha: 0.16),
              blurRadius: 24,
            ),
          ],
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.gavel_rounded,
                      color: EmpireColors.gold, size: 18),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      widget.scenario.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: EmpireColors.gold,
                      ),
                    ),
                  ),
                  Text(
                    '${_lineIndex + 1}/${lines.length}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: EmpireColors.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: EmpireColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: EmpireColors.border),
                ),
                child: Text(
                  '${widget.scenario.triggerLabel} • ${widget.scenario.effectSummary}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: EmpireColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              // المتحدث تحت الإضاءة المسرحية الدافئة
              Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          EmpireColors.warmSpotlight.withValues(alpha: 0.45),
                          profile.color.withValues(alpha: 0.4),
                          EmpireColors.bg,
                        ],
                      ),
                      border: Border.all(color: profile.color, width: 2),
                    ),
                    child: Icon(profile.emblem, color: profile.color, size: 26),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          profile.name,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w900,
                            color: EmpireColors.textPrimary,
                          ),
                        ),
                        Text(
                          profile.role,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: profile.color,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: EmpireColors.mahoganyDeep,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: profile.color.withValues(alpha: 0.55),
                  ),
                ),
                child: TypewriterArabicText(
                  key: ValueKey('cin-${widget.scenario.id}-$_lineIndex'),
                  text: '«${currentLine.text}»',
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.6,
                    color: EmpireColors.parchment,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (!isLastLine)
                FilledButton(
                  onPressed: () => setState(() => _lineIndex++),
                  child: const Text('متابعة المداولة ◀'),
                )
              else ...[
                const Text(
                  'اختر قرارك (النتائج معروضة بدقة قبل التأكيد):',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: EmpireColors.gold,
                  ),
                ),
                const SizedBox(height: 8),
                for (final opt in widget.scenario.options) ...[
                  Builder(
                    builder: (_) {
                      final available = opt.isAvailable(widget.state);
                      final selected = _selectedForConfirm?.id == opt.id;
                      return InkWell(
                        onTap: available
                            ? () => setState(() => _selectedForConfirm = opt)
                            : null,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(11),
                          decoration: BoxDecoration(
                            color: selected
                                ? EmpireColors.gold.withValues(alpha: 0.16)
                                : EmpireColors.surfaceElevated,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: selected
                                  ? EmpireColors.gold
                                  : available
                                      ? EmpireColors.border
                                      : EmpireColors.border
                                          .withValues(alpha: 0.4),
                              width: selected ? 1.8 : 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      opt.label,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w800,
                                        color: available
                                            ? EmpireColors.textPrimary
                                            : EmpireColors.textMuted,
                                      ),
                                    ),
                                  ),
                                  if (selected)
                                    const Icon(
                                      Icons.check_circle_rounded,
                                      color: EmpireColors.gold,
                                      size: 18,
                                    ),
                                ],
                              ),
                              const SizedBox(height: 5),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: [
                                  for (final tag in opt.impactPreview)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2.5,
                                      ),
                                      decoration: BoxDecoration(
                                        color: (tag.startsWith('-')
                                                ? EmpireColors.coral
                                                : EmpireColors.emerald)
                                            .withValues(alpha: 0.16),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        tag,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: tag.startsWith('-')
                                              ? EmpireColors.coral
                                              : EmpireColors.emerald,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                              if (!available && opt.unavailableReason.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    opt.unavailableReason,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: EmpireColors.coral,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
                if (_selectedForConfirm != null) ...[
                  Container(
                    padding: const EdgeInsets.all(10),
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: EmpireColors.gold.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: EmpireColors.gold),
                    ),
                    child: Text(
                      'معاينة الأثر قبل التأكيد: ${_selectedForConfirm!.resultSummary}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: EmpireColors.parchment,
                      ),
                    ),
                  ),
                  FilledButton.icon(
                    key: const Key('cinematic-confirm-btn'),
                    onPressed: () =>
                        Navigator.of(context).pop(_selectedForConfirm),
                    icon: const Icon(Icons.gavel_rounded, size: 18),
                    label: const Text('تأكيد القرار نهائياً'),
                  ),
                ] else
                  const Text(
                    'انقر على أحد الخيارات أعلاه لمعاينة نتيجته قبل التأكيد.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: EmpireColors.textMuted,
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
