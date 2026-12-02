import 'dart:async';

import 'package:flutter/material.dart';

import '../../data/deterministic_world_deck.dart';
import '../../management.dart';
import '../../story/story_engine.dart';
import '../../theme/empire_theme.dart';

/// نص عربي يظهر تدريجياً بأسلوب الآلة الكاتبة (Typewriter) مثل لعبة المحكمة،
/// مع إمكانية النقر لإكمال السطر فوراً دون تعطيل اللعب أو الاختبارات.
class TypewriterArabicText extends StatefulWidget {
  final String text;
  final TextStyle style;
  final Duration charInterval;
  final VoidCallback? onCompleted;

  const TypewriterArabicText({
    super.key,
    required this.text,
    required this.style,
    this.charInterval = const Duration(milliseconds: 18),
    this.onCompleted,
  });

  @override
  State<TypewriterArabicText> createState() => _TypewriterArabicTextState();
}

class _TypewriterArabicTextState extends State<TypewriterArabicText> {
  Timer? _timer;
  int _visibleChars = 0;

  bool get _isDone => _visibleChars >= widget.text.length;

  @override
  void initState() {
    super.initState();
    _startTyping();
  }

  @override
  void didUpdateWidget(covariant TypewriterArabicText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _startTyping();
    }
  }

  void _startTyping() {
    _timer?.cancel();
    _visibleChars = widget.text.isEmpty ? 0 : 1;
    if (widget.text.length <= 1) {
      widget.onCompleted?.call();
      return;
    }
    _timer = Timer.periodic(widget.charInterval, (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_visibleChars >= widget.text.length) {
        timer.cancel();
        widget.onCompleted?.call();
        return;
      }
      setState(() {
        _visibleChars = (_visibleChars + 2).clamp(0, widget.text.length);
      });
    });
  }

  void _finishNow() {
    if (_isDone) return;
    _timer?.cancel();
    setState(() => _visibleChars = widget.text.length);
    widget.onCompleted?.call();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shown = widget.text.substring(0, _visibleChars);
    return GestureDetector(
      onTap: _finishNow,
      child: Text(
        _isDone ? shown : '$shown▍',
        style: widget.style,
      ),
    );
  }
}

/// نافذة عرض فصل القصة السينمائية بأسلوب المحكمة:
/// إضاءة دافئة على المتحدث، ظهور تدريجي للنص (آلة كاتبة)، واختيارات واضحة بنتائج ظاهرة.
Future<StoryChoice?> showStoryChapterDialog({
  required BuildContext context,
  required StoryChapter chapter,
  bool readOnly = false,
}) {
  return showDialog<StoryChoice>(
    context: context,
    barrierDismissible: readOnly,
    builder: (dialogContext) => _StoryDialogBody(
      chapter: chapter,
      readOnly: readOnly,
    ),
  );
}

class _StoryDialogBody extends StatefulWidget {
  final StoryChapter chapter;
  final bool readOnly;

  const _StoryDialogBody({
    required this.chapter,
    required this.readOnly,
  });

  @override
  State<_StoryDialogBody> createState() => _StoryDialogBodyState();
}

class _StoryDialogBodyState extends State<_StoryDialogBody> {
  int _lineIndex = 0;

  @override
  Widget build(BuildContext context) {
    final lines = widget.chapter.dialogue;
    final currentLine = lines[_lineIndex];
    final profile = storyCast[currentLine.speaker]!;
    final isLastLine = _lineIndex >= lines.length - 1;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 24),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: RadialGradient(
            center: const Alignment(0, -0.85),
            radius: 1.35,
            colors: [
              profile.color.withValues(alpha: 0.24),
              EmpireColors.surface,
              EmpireColors.mahoganyDeep,
            ],
          ),
          border: Border.all(
            color: EmpireColors.gold.withValues(alpha: 0.72),
            width: 1.6,
          ),
          boxShadow: [
            BoxShadow(
              color: EmpireColors.warmSpotlight.withValues(alpha: 0.14),
              blurRadius: 24,
              spreadRadius: 2,
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: EmpireColors.gold.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: EmpireColors.gold.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Text(
                      widget.chapter.title,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: EmpireColors.gold,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${_lineIndex + 1} / ${lines.length}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: EmpireColors.textMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // تركيز دافئ وإضاءة مسرحية على المتحدث الحالي
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: EmpireColors.bg.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: profile.color.withValues(alpha: 0.55),
                  ),
                ),
                child: Row(
                  children: [
                    _CharacterPortrait(profile: profile),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile.name,
                            style: const TextStyle(
                              fontSize: 16.5,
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
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: EmpireColors.warmSpotlight.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'متحدث الآن',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: EmpireColors.warmSpotlight,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: EmpireColors.mahoganyDeep,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: EmpireColors.border),
                ),
                child: TypewriterArabicText(
                  key: ValueKey('story-line-${widget.chapter.id}-$_lineIndex'),
                  text: '«${currentLine.text}»',
                  style: const TextStyle(
                    fontSize: 14.5,
                    height: 1.65,
                    color: EmpireColors.parchment,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              if (!isLastLine)
                FilledButton(
                  onPressed: () => setState(() => _lineIndex++),
                  child: const Text('متابعة الحوار ◀'),
                )
              else if (widget.readOnly)
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('إغلاق'),
                )
              else ...[
                const Padding(
                  padding: EdgeInsets.only(bottom: 6),
                  child: Text(
                    'اختر قرارك (كل النتائج ظاهرة أمامك قبل التأكيد):',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: EmpireColors.gold,
                    ),
                  ),
                ),
                _StoryChoiceTile(
                  choice: widget.chapter.choiceA,
                  accent: EmpireColors.gold,
                  onTap: () => Navigator.of(context).pop(widget.chapter.choiceA),
                ),
                const SizedBox(height: 8),
                _StoryChoiceTile(
                  choice: widget.chapter.choiceB,
                  accent: profile.color,
                  onTap: () => Navigator.of(context).pop(widget.chapter.choiceB),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CharacterPortrait extends StatelessWidget {
  final CharacterProfile profile;

  const _CharacterPortrait({required this.profile});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            EmpireColors.warmSpotlight.withValues(alpha: 0.45),
            profile.color.withValues(alpha: 0.42),
            EmpireColors.bg,
          ],
        ),
        border: Border.all(color: profile.color, width: 2.2),
        boxShadow: [
          BoxShadow(
            color: profile.color.withValues(alpha: 0.42),
            blurRadius: 14,
          ),
        ],
      ),
      child: Icon(profile.emblem, color: profile.color, size: 28),
    );
  }
}

class _StoryChoiceTile extends StatelessWidget {
  final StoryChoice choice;
  final Color accent;
  final VoidCallback onTap;

  const _StoryChoiceTile({
    required this.choice,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(13),
      child: Container(
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: EmpireColors.surfaceElevated,
          borderRadius: BorderRadius.circular(13),
          border: Border.all(color: accent.withValues(alpha: 0.65)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              choice.label,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                color: EmpireColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: [
                for (final tag in choice.impactTags)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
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
          ],
        ),
      ),
    );
  }
}

/// نافذة «ملف الفصل» التفصيلية التي تُقرأ قبل اللعب (الهدف، المنافسون، الموارد، شرط الفتح).
Future<void> showChapterDossierDialog({
  required BuildContext context,
  required StoryChapter chapter,
  required ManagementState? state,
  required bool unlocked,
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: EmpireColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: unlocked ? EmpireColors.gold : EmpireColors.border,
          width: 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Icon(Icons.folder_special_rounded,
                      color: EmpireColors.gold),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'ملف الفصل ${chapter.chapterNumber}: ${chapter.dossier.stageLabel}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: EmpireColors.gold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                chapter.title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: EmpireColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              _DossierRow(
                icon: Icons.lock_open_rounded,
                label: 'شرط الفتح الظاهر',
                value: state != null
                    ? '${chapter.unlockHint} — ${chapter.progressLabel(state)}'
                    : chapter.unlockHint,
                accent: unlocked ? EmpireColors.emerald : EmpireColors.amber,
              ),
              _DossierRow(
                icon: Icons.flag_rounded,
                label: 'الهدف',
                value: chapter.dossier.objective,
                accent: EmpireColors.gold,
              ),
              _DossierRow(
                icon: Icons.groups_rounded,
                label: 'المنافسون',
                value: chapter.dossier.rivalsBrief,
                accent: EmpireColors.coral,
              ),
              _DossierRow(
                icon: Icons.inventory_2_rounded,
                label: 'الموارد المتاحة',
                value: chapter.dossier.resourcesBrief,
                accent: EmpireColors.cyan,
              ),
              _DossierRow(
                icon: Icons.lightbulb_outline_rounded,
                label: 'تحضير مقترح',
                value: chapter.dossier.prepAdvice,
                accent: EmpireColors.sky,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: const Text('إغلاق'),
                    ),
                  ),
                  if (unlocked)
                    Expanded(
                      child: FilledButton(
                        onPressed: () {
                          Navigator.of(ctx).pop();
                          showStoryChapterDialog(
                            context: context,
                            chapter: chapter,
                            readOnly: true,
                          );
                        },
                        child: const Text('قراءة الحوار'),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _DossierRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color accent;

  const _DossierRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: EmpireColors.bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EmpireColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: accent),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: EmpireColors.textPrimary,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// نافذة سجل الفصول القصصية المرقّمة (1 ← 6) مع «ملف الفصل» وشروط الفتح الظاهرة
/// وسجل القرارات والسوابق المحفوظة.
Future<void> showStoryJournalSheet({
  required BuildContext context,
  required Set<String> completedChapterIds,
  ManagementState? state,
  List<ExecutivePrecedent> precedents = const [],
}) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: EmpireColors.surface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (sheetContext) => SafeArea(
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        maxChildSize: 0.92,
        builder: (_, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.all(16),
          children: [
            const Row(
              children: [
                Icon(Icons.auto_stories_rounded, color: EmpireColors.gold),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'فصول إمبراطورية الذكاء (6 فصول مرقّمة)',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: EmpireColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'ترتيب ثابت وشروط فتح ظاهرة دائماً — انقر «ملف الفصل» لقراءة الهدف والمنافسين والموارد قبل اللعب.',
              style: TextStyle(
                fontSize: 12,
                color: EmpireColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
            for (final ch in storyChapters) ...[
              Builder(
                builder: (_) {
                  final completed = completedChapterIds.contains(ch.id);
                  final conditionMet =
                      state != null && ch.shouldTrigger(state);
                  return Container(
                    key: Key('chapter-card-${ch.id}'),
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: EmpireColors.bg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: completed
                            ? EmpireColors.gold.withValues(alpha: 0.65)
                            : conditionMet
                                ? EmpireColors.emerald.withValues(alpha: 0.65)
                                : EmpireColors.border,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: (completed
                                        ? EmpireColors.gold
                                        : EmpireColors.surfaceElevated)
                                    .withValues(alpha: completed ? 0.2 : 1),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: completed
                                      ? EmpireColors.gold
                                      : EmpireColors.border,
                                ),
                              ),
                              child: Text(
                                '${ch.chapterNumber}',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w900,
                                  color: completed
                                      ? EmpireColors.gold
                                      : EmpireColors.textSecondary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ch.title,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: EmpireColors.textPrimary,
                                    ),
                                  ),
                                  Text(
                                    completed
                                        ? 'مكتمل ✓ — متاح لإعادة القراءة'
                                        : (state != null
                                            ? '${ch.unlockHint} • ${ch.progressLabel(state)}'
                                            : ch.unlockHint),
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: completed
                                          ? EmpireColors.gold
                                          : EmpireColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'الهدف: ${ch.dossier.objective}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: EmpireColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            OutlinedButton.icon(
                              onPressed: () {
                                showChapterDossierDialog(
                                  context: sheetContext,
                                  chapter: ch,
                                  state: state,
                                  unlocked: completed,
                                );
                              },
                              icon: const Icon(
                                Icons.folder_open_rounded,
                                size: 16,
                              ),
                              label: const Text('ملف الفصل'),
                            ),
                            const SizedBox(width: 8),
                            if (completed)
                              FilledButton(
                                onPressed: () {
                                  showStoryChapterDialog(
                                    context: sheetContext,
                                    chapter: ch,
                                    readOnly: true,
                                  );
                                },
                                child: const Text('قراءة الحوار'),
                              ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
            if (precedents.isNotEmpty) ...[
              const SizedBox(height: 12),
              const Row(
                children: [
                  Icon(Icons.gavel_rounded, color: EmpireColors.gold, size: 18),
                  SizedBox(width: 6),
                  Text(
                    'سجل القرارات والسوابق',
                    style: TextStyle(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: EmpireColors.gold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              for (final p in precedents.reversed.take(10))
                Container(
                  margin: const EdgeInsets.only(bottom: 7),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: EmpireColors.mahoganyDeep,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: EmpireColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'الأسبوع ${p.week} • ${p.sourceTitle}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: EmpireColors.gold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'القرار: ${p.decisionLabel}',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: EmpireColors.textPrimary,
                        ),
                      ),
                      Text(
                        p.outcomeSummary,
                        style: const TextStyle(
                          fontSize: 12,
                          color: EmpireColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    ),
  );
}
