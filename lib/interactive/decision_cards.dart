import 'package:flutter/material.dart';

import '../management.dart';
import '../theme/empire_theme.dart';

/// خيار واحد داخل بطاقة القرار السريع.
class DecisionOption {
  final String label;
  final List<String> impactTags;
  final String resultNote;
  final void Function(ManagementState state) apply;

  const DecisionOption({
    required this.label,
    required this.impactTags,
    required this.resultNote,
    required this.apply,
  });
}

/// بطاقة موقف وقرار سريع (بأسلوب Reigns / Game Dev Tycoon)
/// تظهر كل أسبوعين لخلق مواقف حيّة بخيارين بمقايضة حقيقية ظاهرة.
class DecisionCardModel {
  final String id;
  final String category;
  final String title;
  final String story;
  final IconData icon;
  final Color accent;
  final DecisionOption optionA;
  final DecisionOption optionB;

  const DecisionCardModel({
    required this.id,
    required this.category,
    required this.title,
    required this.story,
    required this.icon,
    required this.accent,
    required this.optionA,
    required this.optionB,
  });
}

/// مجموعة القرارات الأساسية (الأسابيع 2–20): كل خيار يحمل مكسباً وثمناً واضحين
/// بلا خيار مهيمن أو مكسب مجاني.
final List<DecisionCardModel> decisionDeck = [
  DecisionCardModel(
    id: 'influencer_demo',
    category: 'تسويق وإعلام',
    title: 'صانع محتوى تقني يطلب تجربة نموذجك',
    story:
        'مؤثر شهير يريد بثاً مباشراً لتجربة منتجك أمام مئات الآلاف. البث يجذب موجة مستخدمين لكنه يضغط خوادمك وسيولتك، والنسخة المسجلة تؤخر فريق البحث.',
    icon: Icons.live_tv_rounded,
    accent: EmpireColors.sky,
    optionA: DecisionOption(
      label: 'وافق على البث المباشر',
      impactTags: const ['+180 مستخدم', '+4 سمعة', '-5000 نقد', '-15 حوسبة'],
      resultNote: 'البث نجح وجذب موجة مستخدمين جدد بثمن ملموس على السيولة والحوسبة.',
      apply: (s) {
        s.users += 180;
        s.reputation = (s.reputation + 4).clamp(0, 100);
        s.cash = (s.cash - 5000).clamp(0, 999999999);
        s.computeAvailable = (s.computeAvailable - 15).clamp(0, 200);
      },
    ),
    optionB: DecisionOption(
      label: 'جهّز نسخة مسجّلة مضبوطة',
      impactTags: const ['+45 مستخدم', '+1 سمعة', '-4 بحث'],
      resultNote: 'تغطية آمنة دون ضغط مالي، لكنها شغلت الباحثين وأبطأت البحث قليلاً.',
      apply: (s) {
        s.users += 45;
        s.reputation = (s.reputation + 1).clamp(0, 100);
        s.researchProgress = (s.researchProgress - 4).clamp(0, 100);
      },
    ),
  ),
  DecisionCardModel(
    id: 'angel_investor',
    category: 'تمويل عاجل',
    title: 'مستثمر ملائكي يعرض منحة سريعة',
    story:
        'مستثمر معجب بوتيرة فريقك يعرض ضخ سيولة فورية، لكنه يطلب تركيزاً مؤقتاً على عرض تجاري سريع يؤخر البحث.',
    icon: Icons.handshake_rounded,
    accent: EmpireColors.gold,
    optionA: DecisionOption(
      label: 'اقبل التمويل الفوري',
      impactTags: const ['+14000 نقد', '-10 بحث', '-2 سمعة'],
      resultNote: 'دخلت السيولة خزينتك فوراً مقابل تباطؤ واضح في مسار البحث.',
      apply: (s) {
        s.cash += 14000;
        s.researchProgress = (s.researchProgress - 10).clamp(0, 100);
        s.reputation = (s.reputation - 2).clamp(0, 100);
      },
    ),
    optionB: DecisionOption(
      label: 'ارفض وحافظ على الاستقلالية',
      impactTags: const ['+8 بحث', '+3 سمعة', '-3000 نقد'],
      resultNote: 'أشاد الفريق باستقلالية القرار وتسارع البحث، لكنك تحمّلت كلفة التمويل الذاتي.',
      apply: (s) {
        s.researchProgress = (s.researchProgress + 8).clamp(0, 100);
        s.reputation = (s.reputation + 3).clamp(0, 100);
        s.cash = (s.cash - 3000).clamp(0, 999999999);
      },
    ),
  ),
  DecisionCardModel(
    id: 'gpu_flash_sale',
    category: 'بنية تحتية',
    title: 'عرض تصفية لخوادم GPU مستعملة',
    story:
        'شركة ناشئة أغلقت أبوابها وتبيع حزمة بطاقات حوسبة مستعملة فوراً؛ قد ترفع سعتك لكن أعطالها تؤثر مؤقتاً في السمعة.',
    icon: Icons.memory_rounded,
    accent: EmpireColors.cyan,
    optionA: DecisionOption(
      label: 'اشترِ الخوادم المستعملة الآن',
      impactTags: const ['+20 حوسبة', '-4000 نقد', '-3 سمعة'],
      resultNote: 'ارتفعت حوسبتك المتاحة، لكن صيانة البطاقات المستعملة سببت تذبذباً طفيفاً.',
      apply: (s) {
        if (s.cash >= 4000) {
          s.cash -= 4000;
          s.computeAvailable = (s.computeAvailable + 20).clamp(0, 200);
          s.reputation = (s.reputation - 3).clamp(0, 100);
        } else {
          s.reputation = (s.reputation - 1).clamp(0, 100);
        }
      },
    ),
    optionB: DecisionOption(
      label: 'اضغط خوادمك الحالية بالتدريب',
      impactTags: const ['+10 تدريب', '-10 حوسبة'],
      resultNote: 'دفعت خوادمك الحالية لأقصاها فتسارع التدريب مقابل استنزاف الحوسبة المتاحة.',
      apply: (s) {
        s.trainingProgress = (s.trainingProgress + 10).clamp(0, 100);
        s.computeAvailable = (s.computeAvailable - 10).clamp(0, 200);
      },
    ),
  ),
  DecisionCardModel(
    id: 'open_source_release',
    category: 'مجتمع المطورين',
    title: 'نشر أداة مساعدة مفتوحة المصدر؟',
    story:
        'مهندسوك يقترحون فتح مصدر مكتبة داخلية لتنظيف النصوص؛ ستكسب تعاطف المطورين لكن منافسيك سيستفيدون منها فوراً.',
    icon: Icons.code_rounded,
    accent: EmpireColors.indigo,
    optionA: DecisionOption(
      label: 'انشرها مفتوحة المصدر',
      impactTags: const ['+6 سمعة', '+100 مستخدم', '+1 مستوى لأضعف منافس'],
      resultNote: 'ارتفعت سمعتك وزاد مستخدموك، لكن أحد منافسيك استفاد من الكود وتقدّم مستوى.',
      apply: (s) {
        s.reputation = (s.reputation + 6).clamp(0, 100);
        s.users += 100;
        if (s.rivals.isNotEmpty) {
          final weakest = s.rivals.reduce(
            (a, b) => a.modelLevel <= b.modelLevel ? a : b,
          );
          weakest.modelLevel += 1;
        }
      },
    ),
    optionB: DecisionOption(
      label: 'أبقِها سرية وبِعها كترخيص',
      impactTags: const ['+8000 نقد', '-5 سمعة'],
      resultNote: 'حققت إيراداً سريعاً من الترخيص، لكن مجتمع المطورين انتقد انغلاقك.',
      apply: (s) {
        s.cash += 8000;
        s.reputation = (s.reputation - 5).clamp(0, 100);
      },
    ),
  ),
  DecisionCardModel(
    id: 'security_bug',
    category: 'أزمة تقنية',
    title: 'باحث أمني يكتشف ثغرة في واجهة API',
    story:
        'تلقيت تقريراً خاصاً عن ثغرة تسمح بتجاوز حدود الاستخدام. الشفافية تكلف نقداً، والكتمان يضرب السمعة.',
    icon: Icons.security_rounded,
    accent: EmpireColors.coral,
    optionA: DecisionOption(
      label: 'ادفع مكافأة وأصلحها علناً',
      impactTags: const ['-4500 نقد', '+7 سمعة', '-4 تدريب'],
      resultNote: 'تحوّلت الأزمة إلى قصة شفافية عززت ثقة السوق مقابل كلفة مالية وتوقف جزئي.',
      apply: (s) {
        s.cash = (s.cash - 4500).clamp(0, 999999999);
        s.reputation = (s.reputation + 7).clamp(0, 100);
        s.trainingProgress = (s.trainingProgress - 4).clamp(0, 100);
      },
    ),
    optionB: DecisionOption(
      label: 'أصلحها بصمت دون مكافأة',
      impactTags: const ['-7 سمعة', '+6 تدريب'],
      resultNote: 'تسرّب خبر الثغرة وهبطت سمعتك، لكنك وفّرت النقد وواصلت التدريب.',
      apply: (s) {
        s.reputation = (s.reputation - 7).clamp(0, 100);
        s.trainingProgress = (s.trainingProgress + 6).clamp(0, 100);
      },
    ),
  ),
  DecisionCardModel(
    id: 'university_grant',
    category: 'شراكة بحثية',
    title: 'جامعة تقنية تطلب شراكة بيانات',
    story:
        'مختبر أكاديمي يعرض تبادل مجموعات بيانات نظيفة وحديثة مقابل حصة حوسبة فعلية من مواردك.',
    icon: Icons.school_rounded,
    accent: EmpireColors.emerald,
    optionA: DecisionOption(
      label: 'وقّع الشراكة الأكاديمية',
      impactTags: const ['+12 جودة', '+15 حداثة', '+10 بحث', '-20 حوسبة'],
      resultNote: 'قفزت جودة وحداثة بياناتك وتسارع البحث مقابل التزام حقيقي من الحوسبة.',
      apply: (s) {
        s.dataQuality = (s.dataQuality + 12).clamp(0, 100);
        s.dataFreshness = (s.dataFreshness + 15).clamp(0, 100);
        s.researchProgress = (s.researchProgress + 10).clamp(0, 100);
        s.computeAvailable = (s.computeAvailable - 20).clamp(0, 200);
      },
    ),
    optionB: DecisionOption(
      label: 'اعرض عليهم اشتراكاً تجارياً فقط',
      impactTags: const ['+7500 نقد', '-4 سمعة', '-4 بحث'],
      resultNote: 'حصلت على دخل مباشر لكن الجامعة اختصرت التعاون البحثي.',
      apply: (s) {
        s.cash += 7500;
        s.reputation = (s.reputation - 4).clamp(0, 100);
        s.researchProgress = (s.researchProgress - 4).clamp(0, 100);
      },
    ),
  ),
  DecisionCardModel(
    id: 'enterprise_pilot',
    category: 'صفقة كبرى',
    title: 'بنك إقليمي يطلب تجربة نموذجك',
    story:
        'إدارة بنك كبير تطلب اختباراً سريعاً لخدمة تحليل العقود، ما يعني عوائد كبيرة مقابل استنزاف الحوسبة وتأخير التدريب.',
    icon: Icons.apartment_rounded,
    accent: EmpireColors.gold,
    optionA: DecisionOption(
      label: 'أطلق التجربة فوراً',
      impactTags: const ['+14000 نقد', '+3 سمعة', '-25 حوسبة', '-8 تدريب'],
      resultNote: 'نجح العرض التجريبي وأدرّ عوائد قوية لكنه استنزف الحوسبة وأخّر التدريب.',
      apply: (s) {
        s.cash += 14000;
        s.reputation = (s.reputation + 3).clamp(0, 100);
        s.computeAvailable = (s.computeAvailable - 25).clamp(0, 200);
        s.trainingProgress = (s.trainingProgress - 8).clamp(0, 100);
      },
    ),
    optionB: DecisionOption(
      label: 'اعتذر وركّز على النموذج',
      impactTags: const ['+14 تدريب', '-4 سمعة'],
      resultNote: 'تفرغ الفريق وحقق قفزة قوية في التدريب، لكن السوق لاحظ ترددك التجاري.',
      apply: (s) {
        s.trainingProgress = (s.trainingProgress + 14).clamp(0, 100);
        s.reputation = (s.reputation - 4).clamp(0, 100);
      },
    ),
  ),
  DecisionCardModel(
    id: 'team_hackathon',
    category: 'ثقافة الفريق',
    title: 'هاكاثون داخلي لمدة 48 ساعة',
    story:
        'الفريق متحمس لتجربة أفكار جريئة خارج الخطة الرسمية في عطلة نهاية الأسبوع، لكنه يستهلك ميزانية وحوسبة.',
    icon: Icons.rocket_launch_rounded,
    accent: EmpireColors.indigo,
    optionA: DecisionOption(
      label: 'ادعم الهاكاثون بميزانية وحوسبة',
      impactTags: const ['-4000 نقد', '-10 حوسبة', '+12 تدريب', '+10 بحث'],
      resultNote: 'أثمر الهاكاثون قفزة في التدريب والبحث مقابل كلفة واضحة على النقد والحوسبة.',
      apply: (s) {
        s.cash = (s.cash - 4000).clamp(0, 999999999);
        s.computeAvailable = (s.computeAvailable - 10).clamp(0, 200);
        s.trainingProgress = (s.trainingProgress + 12).clamp(0, 100);
        s.researchProgress = (s.researchProgress + 10).clamp(0, 100);
      },
    ),
    optionB: DecisionOption(
      label: 'امنح الفريق إجازة للراحة والتنظيم',
      impactTags: const ['+5 سمعة', '+6 جودة بيانات', '-6 تدريب'],
      resultNote: 'ارتفعت المعنويات وجودة البيانات مقابل تباطؤ أسبوعي في التدريب.',
      apply: (s) {
        s.reputation = (s.reputation + 5).clamp(0, 100);
        s.dataQuality = (s.dataQuality + 6).clamp(0, 100);
        s.trainingProgress = (s.trainingProgress - 6).clamp(0, 100);
      },
    ),
  ),
];

/// بطاقات أواخر اللعب (بعد الأسبوع 20): ضغوط تنظيمية وحروب أسعار واستقطاب كفاءات
/// لمنع تسطّح التجربة بعد الأسبوع 20.
final List<DecisionCardModel> lateGameDecisionDeck = [
  DecisionCardModel(
    id: 'antitrust_inquiry',
    category: 'ضغط أواخر اللعب — تنظيم',
    title: 'هيئة المنافسة تفتح تحقيقاً في حصتك السوقية',
    story:
        'بعد توسعك السريع، تطلب الجهة التنظيمية تدقيقاً شاملاً لنماذجك وبياناتك. الامتثال مكلف، والطعن القانوني يستهلك سمعتك وباحثيك.',
    icon: Icons.gavel_rounded,
    accent: EmpireColors.coral,
    optionA: DecisionOption(
      label: 'امتثل وادفع كلفة التدقيق الكامل',
      impactTags: const ['-18000 نقد', '+6 سمعة', '+5 جودة بيانات'],
      resultNote: 'خرجت الشركة بسجل نظيف وثقة مؤسسية أعلى مقابل فاتورة امتثال ثقيلة.',
      apply: (s) {
        s.cash = (s.cash - 18000).clamp(0, 999999999);
        s.reputation = (s.reputation + 6).clamp(0, 100);
        s.dataQuality = (s.dataQuality + 5).clamp(0, 100);
      },
    ),
    optionB: DecisionOption(
      label: 'اطعن قانونياً وماطل في التنفيذ',
      impactTags: const ['-10 سمعة', '-10 بحث', '+8000 نقد وفْر'],
      resultNote: 'احتفظت بالسيولة مؤقتاً لكن الجدل الإعلامي أضر بالسمعة وأشغل القيادة.',
      apply: (s) {
        s.reputation = (s.reputation - 10).clamp(0, 100);
        s.researchProgress = (s.researchProgress - 10).clamp(0, 100);
        s.cash += 8000;
      },
    ),
  ),
  DecisionCardModel(
    id: 'rival_price_war',
    category: 'ضغط أواخر اللعب — منافسة',
    title: 'المنافسون يشنّون حرب أسعار شرسة',
    story:
        'خفض منافسوك أسعارهم فجأة لانتزاع عملائك. هل تحرق السيولة للدفاع عن الحصة أم تحمي هوامشك وتخسر مستخدمين؟',
    icon: Icons.trending_down_rounded,
    accent: EmpireColors.gold,
    optionA: DecisionOption(
      label: 'ادخل حرب الأسعار ودافع عن حصتك',
      impactTags: const ['-12000 نقد', '+220 مستخدم', '+3 سمعة'],
      resultNote: 'حافظت على الزخم وجذبت مستخدمين جدداً لكن النزيف النقدي كان حاداً.',
      apply: (s) {
        s.cash = (s.cash - 12000).clamp(0, 999999999);
        s.users += 220;
        s.reputation = (s.reputation + 3).clamp(0, 100);
      },
    ),
    optionB: DecisionOption(
      label: 'حافظ على أسعارك وهوامشك',
      impactTags: const ['+10000 نقد', '-160 مستخدم', '-3 سمعة'],
      resultNote: 'تقلّصت قاعدة المستخدمين لكن الخزينة صمدت بقوة.',
      apply: (s) {
        s.cash += 10000;
        s.users = (s.users - 160).clamp(0, 1000000);
        s.reputation = (s.reputation - 3).clamp(0, 100);
      },
    ),
  ),
  DecisionCardModel(
    id: 'talent_exodus',
    category: 'ضغط أواخر اللعب — كفاءات',
    title: 'محاولة استقطاب جماعي لباحثيك',
    story:
        'منافس مموّل بسخاء يعرض رواتب مضاعفة على ثلاثة من كبار باحثيك. الإبقاء عليهم مكلف جداً، وخسارتهم تقوّي المنافس.',
    icon: Icons.groups_rounded,
    accent: EmpireColors.indigo,
    optionA: DecisionOption(
      label: 'امنحهم مكافآت إبقاء فورية',
      impactTags: const ['-15000 نقد', '+12 بحث', '+8 تدريب'],
      resultNote: 'بقي الفريق الأساسي وتضاعفت الإنتاجية مقابل ضربة قاسية للسيولة.',
      apply: (s) {
        s.cash = (s.cash - 15000).clamp(0, 999999999);
        s.researchProgress = (s.researchProgress + 12).clamp(0, 100);
        s.trainingProgress = (s.trainingProgress + 8).clamp(0, 100);
      },
    ),
    optionB: DecisionOption(
      label: 'ارفض المزايدة واعتمد على البدلاء',
      impactTags: const ['-12 بحث', '-6 سمعة', '+1 مستوى لمنافس'],
      resultNote: 'غادر الباحثون إلى منافس مباشر فارتفع مستواه وتراجع تقدمك البحثي.',
      apply: (s) {
        s.researchProgress = (s.researchProgress - 12).clamp(0, 100);
        s.reputation = (s.reputation - 6).clamp(0, 100);
        if (s.rivals.isNotEmpty) {
          s.rivals.first.modelLevel += 1;
        }
      },
    ),
  ),
  DecisionCardModel(
    id: 'hyperscale_outage',
    category: 'ضغط أواخر اللعب — بنية',
    title: 'ذروة استخدام تهدد بإسقاط الخوادم',
    story:
        'تضاعف الطلب على نماذجك فجأة وباتت مراكز البيانات عند حافة الانهيار. الاستئجار الطارئ باهظ، والتقييد يغضب العملاء.',
    icon: Icons.bolt_rounded,
    accent: EmpireColors.cyan,
    optionA: DecisionOption(
      label: 'استأجر سعة طوارئ فورية',
      impactTags: const ['-14000 نقد', '+25 حوسبة', '+4 سمعة'],
      resultNote: 'صمدت الخدمة دون انقطاع وكسبت ثقة السوق بثمن مالي مرتفع.',
      apply: (s) {
        s.cash = (s.cash - 14000).clamp(0, 999999999);
        s.computeAvailable = (s.computeAvailable + 25).clamp(0, 200);
        s.reputation = (s.reputation + 4).clamp(0, 100);
      },
    ),
    optionB: DecisionOption(
      label: 'قيّد الاستخدام ووجّه الموارد للتدريب',
      impactTags: const ['-180 مستخدم', '-7 سمعة', '+12 تدريب'],
      resultNote: 'غادر مستخدمون غاضبون وتراجعت السمعة، لكنك حوّلت الفائض لتسريع التدريب.',
      apply: (s) {
        s.users = (s.users - 180).clamp(0, 1000000);
        s.reputation = (s.reputation - 7).clamp(0, 100);
        s.trainingProgress = (s.trainingProgress + 12).clamp(0, 100);
      },
    ),
  ),
];

/// يعيد بطاقة قرار كل أسبوعين (الأسبوع 2، 4، 6...).
/// بعد الأسبوع 20 تظهر بطاقات أواخر اللعب عالية المخاطر بالتناوب حتى لا يصبح اللعب مسطحاً.
DecisionCardModel? pickDecisionForWeek(int week) {
  if (week < 2 || week % 2 != 0) return null;
  if (week > 20) {
    final lateStep = (week - 22) ~/ 2;
    if (lateStep % 2 == 0) {
      return lateGameDecisionDeck[(lateStep ~/ 2) % lateGameDecisionDeck.length];
    }
    return decisionDeck[(lateStep ~/ 2) % decisionDeck.length];
  }
  final idx = ((week ~/ 2) - 1) % decisionDeck.length;
  return decisionDeck[idx];
}
