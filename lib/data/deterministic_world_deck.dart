import '../management.dart';
import '../story/story_engine.dart';

/// خيار قرار حتمي داخل سيناريو حدث عالمي أو مواجهة منافسين.
/// يعرض كل نتائجه الرقمية بوضوح تام قبل التأكيد (صفر عشوائية، صفر أرقام مخفية).
class DeterministicDecisionOption {
  final String id;
  final String label;
  final List<String> impactPreview;
  final String resultSummary;
  final bool Function(ManagementState state) isAvailable;
  final String unavailableReason;
  final void Function(ManagementState state) apply;

  const DeterministicDecisionOption({
    required this.id,
    required this.label,
    required this.impactPreview,
    required this.resultSummary,
    required this.isAvailable,
    this.unavailableReason = '',
    required this.apply,
  });
}

/// سيناريو حدث عالمي ثابت ومكتوب مسبقاً ضمن «رزمة سيناريوهات العالم».
/// يقع عند محفّز أسبوعي ظاهر ومجدول (8، 16، 24، 32، 40، 48...) بلا أي عشوائية.
class ScriptedWorldScenario {
  final String id;
  final int scheduledWeek;
  final String triggerLabel;
  final String title;
  final String effectSummary;
  final StorySpeaker briefingSpeaker;
  final List<StoryLine> briefingDialogue;
  final String prepHint;
  final List<DeterministicDecisionOption> options;

  const ScriptedWorldScenario({
    required this.id,
    required this.scheduledWeek,
    required this.triggerLabel,
    required this.title,
    required this.effectSummary,
    required this.briefingSpeaker,
    required this.briefingDialogue,
    required this.prepHint,
    required this.options,
  });
}

/// سجل قرار مُثبت في «سجل القرارات والسوابق» للشركة.
class ExecutivePrecedent {
  final int week;
  final String sourceTitle;
  final String decisionLabel;
  final String outcomeSummary;

  const ExecutivePrecedent({
    required this.week,
    required this.sourceTitle,
    required this.decisionLabel,
    required this.outcomeSummary,
  });

  Map<String, dynamic> toJson() => {
        'week': week,
        'sourceTitle': sourceTitle,
        'decisionLabel': decisionLabel,
        'outcomeSummary': outcomeSummary,
      };

  factory ExecutivePrecedent.fromJson(Map<String, dynamic> j) =>
      ExecutivePrecedent(
        week: (j['week'] as num?)?.toInt() ?? 1,
        sourceTitle: (j['sourceTitle'] as String?) ?? '',
        decisionLabel: (j['decisionLabel'] as String?) ?? '',
        outcomeSummary: (j['outcomeSummary'] as String?) ?? '',
      );
}

/// رزمة سيناريوهات العالم الثابتة (6 سيناريوهات مكتوبة بحتمية كاملة،
/// متوافقة مع دورة الأسابيع 8، 16، 24، 32، 40، 48 ثم تتكرر بانتظام واضح).
final List<ScriptedWorldScenario> scriptedWorldDeck = [
  ScriptedWorldScenario(
    id: 'chip_crunch',
    scheduledWeek: 8,
    triggerLabel: 'المحفّز الظاهر: الأسبوع 8 (وكل 24 أسبوعاً)',
    title: 'أزمة إمداد رقائق',
    effectSummary: 'حوسبتك المتاحة تنقص 20 وحدة هذا الأسبوع نتيجة اختناق سلاسل التوريد.',
    briefingSpeaker: StorySpeaker.sami,
    briefingDialogue: const [
      StoryLine(
        StorySpeaker.sami,
        'سلاسل توريد البطاقات اختنقت هذا الصباح؛ فقدنا 20 وحدة حوسبة من الرصيد الأسبوعي، لكن كل الخيارات أمامنا محسوبة بالأرقام.',
      ),
      StoryLine(
        StorySpeaker.layla,
        'القرار الآن بين شراء حوسبة بديلة فوراً، أو تحويل الضغط إلى بحث كفاءة، أو الاحتفاظ بالنقد في الخزنة.',
      ),
    ],
    prepHint: 'احتفظ بأكثر من 4000 نقد أو 40 وحدة حوسبة قبل الأسبوع 8.',
    options: [
      DeterministicDecisionOption(
        id: 'buy_compute',
        label: 'استثمر في الحوسبة فوراً',
        impactPreview: const ['-4000 نقد', '+25 حوسبة متاحة'],
        resultSummary: 'عوّضت نقص الرقائق بشراء 25 وحدة حوسبة فورية.',
        isAvailable: (s) => s.cash >= 4000 && s.computeAvailable < 200,
        unavailableReason: 'يلزم 4000 نقد وحوسبة أقل من 200.',
        apply: (s) => s.buyCompute(),
      ),
      DeterministicDecisionOption(
        id: 'optimize_training',
        label: 'أعد ضغط النموذج لتقليل الاستهلاك',
        impactPreview: const ['+10 تقدم تدريب', '+5 جودة بيانات', '-1500 نقد'],
        resultSummary: 'نجح سامي في ضغط المسارات التدريبية وتقليل الهدر.',
        isAvailable: (s) => s.cash >= 1500,
        unavailableReason: 'يلزم 1500 نقد.',
        apply: (s) {
          s.cash -= 1500;
          s.trainingProgress = (s.trainingProgress + 10).clamp(0, 100);
          s.dataQuality = (s.dataQuality + 5).clamp(0, 100);
        },
      ),
      DeterministicDecisionOption(
        id: 'hold_cash',
        label: 'ادّخر النقد وتجاوز الأزمة بهدوء',
        impactPreview: const ['0 تكلفة نقدية', '+2 سمعة انضباط مالي'],
        resultSummary: 'حفظت سيولة الخزنة بالكامل وتجاوزت الأسبوع بلا مخاطرة.',
        isAvailable: (_) => true,
        apply: (s) {
          s.reputation = (s.reputation + 2).clamp(0, 100);
        },
      ),
    ],
  ),
  ScriptedWorldScenario(
    id: 'agent_surge',
    scheduledWeek: 16,
    triggerLabel: 'المحفّز الظاهر: الأسبوع 16 (وكل 24 أسبوعاً)',
    title: 'طفرة طلب على الوكلاء',
    effectSummary: 'مستخدموك ينمون 10 إضافية هذا الأسبوع مع ازدياد الطلب على الوكلاء الأذكياء.',
    briefingSpeaker: StorySpeaker.karim,
    briefingDialogue: const [
      StoryLine(
        StorySpeaker.karim,
        'السوق يشهد موجة إقبال غير مسبوقة على وكلاء الذكاء الاصطناعي! كل الأنظار تتجه إلى قدرة خوادمك على استيعاب الموجة.',
      ),
      StoryLine(
        StorySpeaker.layla,
        'تذكّر القاعدة: كل مستخدم جديد يرفع الإيراد الأسبوعي، لكنه يرفع أيضاً تكلفة الاستدلال في الأسابيع القادمة.',
      ),
    ],
    prepHint: 'تأكد من توفر حوسبة فوق 30 وحدة قبل الأسبوع 16 لتجنب الاختناق.',
    options: [
      DeterministicDecisionOption(
        id: 'expand_servers',
        label: 'وسّع البنية لاستيعاب الموجة',
        impactPreview: const ['-4000 نقد', '+25 حوسبة', '+60 مستخدم'],
        resultSummary: 'استقبلت موجة الوكلاء ببنية قوية وزاد جمهورك فوراً.',
        isAvailable: (s) => s.cash >= 4000,
        unavailableReason: 'يلزم 4000 نقد.',
        apply: (s) {
          s.buyCompute();
          s.users += 60;
        },
      ),
      DeterministicDecisionOption(
        id: 'enterprise_package',
        label: 'أطلق باقة شركات منضبطة',
        impactPreview: const ['+8000 نقد', '+4 سمعة'],
        resultSummary: 'وقّعت ليلى باقة شركات مضمونة الدخل دون إرهاق الخوادم.',
        isAvailable: (_) => true,
        apply: (s) {
          s.cash += 8000;
          s.reputation = (s.reputation + 4).clamp(0, 100);
        },
      ),
      DeterministicDecisionOption(
        id: 'focus_research',
        label: 'حوّل الزخم إلى تطوير بحثي',
        impactPreview: const ['+14 تقدم بحث', '+6 حداثة بيانات'],
        resultSummary: 'استثمرت اهتمام السوق في تسريع البحث وتحديث البيانات.',
        isAvailable: (_) => true,
        apply: (s) {
          s.researchProgress = (s.researchProgress + 14).clamp(0, 100);
          s.dataFreshness = (s.dataFreshness + 6).clamp(0, 100);
        },
      ),
    ],
  ),
  ScriptedWorldScenario(
    id: 'regulation',
    scheduledWeek: 24,
    triggerLabel: 'المحفّز الظاهر: الأسبوع 24 (وكل 24 أسبوعاً)',
    title: 'تشديد تنظيمي مؤقت',
    effectSummary: 'سمعتك تنقص 3 نقاط هذا الأسبوع مع دخول معايير شفافية جديدة حيّز التنفيذ.',
    briefingSpeaker: StorySpeaker.vance,
    briefingDialogue: const [
      StoryLine(
        StorySpeaker.vance,
        'هيئات التنظيم أعلنت معايير تدقيق صارمة للنماذج الرائدة. من يثبت شفافيته أولاً يكسب ثقة العقود الكبرى.',
      ),
      StoryLine(
        StorySpeaker.sami,
        'يمكننا نشر تقرير أمان كامل اليوم، أو استثمار الوقت في ترقية جودة البيانات لرفع الموثوقية.',
      ),
    ],
    prepHint: 'احتفظ بسمعة عالية و6000 نقد قبل الأسبوع 24 للاستفادة من الامتثال.',
    options: [
      DeterministicDecisionOption(
        id: 'full_compliance',
        label: 'انشر تقرير شفافية وأمان كامل',
        impactPreview: const ['-6000 نقد', '+9 سمعة', '+8 جودة بيانات'],
        resultSummary: 'أصبحت شركتك مرجعاً في الشفافية وارتفعت ثقة السوق.',
        isAvailable: (s) => s.cash >= 6000,
        unavailableReason: 'يلزم 6000 نقد.',
        apply: (s) {
          s.cash -= 6000;
          s.reputation = (s.reputation + 9).clamp(0, 100);
          s.dataQuality = (s.dataQuality + 8).clamp(0, 100);
        },
      ),
      DeterministicDecisionOption(
        id: 'policy_coalition',
        label: 'شارك في صياغة المعايير مع المطورين',
        impactPreview: const ['-2500 نقد', '+5 سمعة', '+8 تقدم بحث'],
        resultSummary: 'عززت مكانتك المؤسسية بأقل تكلفة ممكنة.',
        isAvailable: (s) => s.cash >= 2500,
        unavailableReason: 'يلزم 2500 نقد.',
        apply: (s) {
          s.cash -= 2500;
          s.reputation = (s.reputation + 5).clamp(0, 100);
          s.researchProgress = (s.researchProgress + 8).clamp(0, 100);
        },
      ),
      DeterministicDecisionOption(
        id: 'hold_steady',
        label: 'التزم بالحد الأدنى واحفظ النقد',
        impactPreview: const ['0 تكلفة نقدية', '+3 حداثة بيانات'],
        resultSummary: 'تجاوزت المراجعة التنظيمية دون إنفاق إضافي.',
        isAvailable: (_) => true,
        apply: (s) {
          s.dataFreshness = (s.dataFreshness + 3).clamp(0, 100);
        },
      ),
    ],
  ),
];

/// يعيد السيناريو المجدول لأسبوع محدد (أو null إذا لم يكن أسبوع حدث عالمي).
ScriptedWorldScenario? scriptedWorldScenarioForWeek(int week) {
  if (week <= 0 || week % 8 != 0) return null;
  final idx = ((week ~/ 8) - 1) % scriptedWorldDeck.length;
  return scriptedWorldDeck[idx];
}

/// يعيد السيناريو المطابق لاسم الحدث العالمي المعروض في التقرير.
ScriptedWorldScenario scriptedWorldScenarioByName(String eventName) {
  for (final item in scriptedWorldDeck) {
    if (item.title == eventName) return item;
  }
  return scriptedWorldDeck.first;
}

/// يعيد قائمة الأحداث العالمية المجدولة القادمة بدءاً من الأسبوع الحالي (حتمي 100%).
List<({int week, ScriptedWorldScenario scenario})> upcomingWorldSchedule(
  int currentWeek, {
  int count = 4,
}) {
  final firstMultiple = currentWeek % 8 == 0
      ? currentWeek
      : currentWeek + (8 - (currentWeek % 8));
  final result = <({int week, ScriptedWorldScenario scenario})>[];
  for (var i = 0; i < count; i++) {
    final targetWeek = firstMultiple + (i * 8);
    final scenario = scriptedWorldScenarioForWeek(targetWeek)!;
    result.add((week: targetWeek, scenario: scenario));
  }
  return result;
}

/// مشهد قرار سينمائي خاص بمواجهة المنافسين (يُستدعى عند تقدم منافس أو من لوحة السوق).
ScriptedWorldScenario buildRivalShowdownScenario(ManagementState state) {
  final topRival = state.rivals.reduce(
    (a, b) => a.modelLevel >= b.modelLevel ? a : b,
  );
  return ScriptedWorldScenario(
    id: 'rival_showdown_w${state.week}',
    scheduledWeek: state.week,
    triggerLabel: 'جلسة مواجهة استراتيجية • ترتيبك #${state.rank}',
    title: 'جلسة مجلس القيادة: الرد على ${topRival.name}',
    effectSummary:
        'المنافس الأبرز (${topRival.name}) عند المستوى ${topRival.modelLevel} باستراتيجية «${topRival.strategy}». اختر ردك المدروس ونتائجه ظاهرة أمامك.',
    briefingSpeaker: StorySpeaker.layla,
    briefingDialogue: [
      StoryLine(
        StorySpeaker.karim,
        'تقارير السوق اليوم تؤكد أن ${topRival.name} يضغط بقوة عند المستوى ${topRival.modelLevel}. الجمهور يسأل: ما هي خطوتكم التالية؟',
      ),
      const StoryLine(
        StorySpeaker.sami,
        'الرد التقني المباشر يسرّع تدريب نموذجنا، لكنه يحتاج تمويلاً واضحاً. أما ليلى فترى أن تعزيز الثقة والبيانات أضمن.',
      ),
      const StoryLine(
        StorySpeaker.layla,
        'كل الأرقام موضوعة على الطاولة أمامك يا قائد. اختر المسار الذي يخدم خطتك للفصل الحالي.',
      ),
    ],
    prepHint: 'كل خيار يعرض أثره الدقيق قبل التأكيد.',
    options: [
      DeterministicDecisionOption(
        id: 'sprint_training',
        label: 'إطلاق دفعة تدريب مركّزة لمجاراة المنافس',
        impactPreview: const ['-5000 نقد', '+16 تقدم تدريب', '+4 سمعة'],
        resultSummary: 'ردّ فريق سامي بدفعة تدريب منظّمة قرّبتكم من الترقية القادمة.',
        isAvailable: (s) => s.cash >= 5000,
        unavailableReason: 'يلزم 5000 نقد.',
        apply: (s) {
          s.cash -= 5000;
          s.trainingProgress = (s.trainingProgress + 16).clamp(0, 100);
          s.reputation = (s.reputation + 4).clamp(0, 100);
        },
      ),
      DeterministicDecisionOption(
        id: 'quality_showcase',
        label: 'عرض موثوقية وشفافية علني أمام العملاء',
        impactPreview: const ['+8 جودة بيانات', '+6 سمعة', '+45 مستخدم'],
        resultSummary: 'كسبت ثقة العملاء بجودة نموذجك دون استنزاف الخزينة.',
        isAvailable: (_) => true,
        apply: (s) {
          s.dataQuality = (s.dataQuality + 8).clamp(0, 100);
          s.reputation = (s.reputation + 6).clamp(0, 100);
          s.users += 45;
        },
      ),
      DeterministicDecisionOption(
        id: 'fortify_treasury',
        label: 'تحصين الخزينة بعقد استشاري سريع',
        impactPreview: const ['+7000 نقد', '+5 تقدم بحث'],
        resultSummary: 'أمّنت ليلى سيولة إضافية لدعم خطة الأسابيع المقبلة.',
        isAvailable: (_) => true,
        apply: (s) {
          s.cash += 7000;
          s.researchProgress = (s.researchProgress + 5).clamp(0, 100);
        },
      ),
    ],
  );
}
