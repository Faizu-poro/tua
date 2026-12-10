import 'cycle_predictor.dart';

// Educational content for the Cycle tab.
// General information only. It is not medical advice, and every body is
// different. Hormone numbers are rough, commonly cited ranges; labs differ.

extension CyclePhaseLabel on CyclePhase {
  String get label {
    switch (this) {
      case CyclePhase.menstrual:
        return 'Menstrual';
      case CyclePhase.follicular:
        return 'Follicular';
      case CyclePhase.ovulatory:
        return 'Ovulatory';
      case CyclePhase.luteal:
        return 'Luteal';
    }
  }

  String get emoji {
    switch (this) {
      case CyclePhase.menstrual:
        return '🌸';
      case CyclePhase.follicular:
        return '🌱';
      case CyclePhase.ovulatory:
        return '🌿';
      case CyclePhase.luteal:
        return '🌙';
    }
  }
}

class HormoneNote {
  const HormoneNote(this.name, this.level, this.detail, this.approx);
  final String name;
  final String level;
  final String detail;
  final String approx;
}

class PhaseInfo {
  const PhaseInfo({
    required this.phase,
    required this.daysLabel,
    required this.tagline,
    required this.whatsHappening,
    required this.hormones,
    required this.feel,
    required this.symptoms,
    required this.selfCare,
    required this.whenToGetHelp,
  });

  final CyclePhase phase;
  final String daysLabel;
  final String tagline;
  final String whatsHappening;
  final List<HormoneNote> hormones;
  final List<String> feel;
  final List<String> symptoms;
  final List<String> selfCare;
  final String whenToGetHelp;
}

class DayGuide {
  const DayGuide(this.day, this.phase, this.hormones, this.feel, this.symptoms);
  final int day;
  final CyclePhase phase;
  final String hormones;
  final String feel;
  final String symptoms;
}

class CycleContent {
  static const String disclaimer =
      'Educational information only, not medical advice. Cycles vary a lot from person to person. '
      'If something worries you, talk to a doctor or pharmacist.';

  static const List<String> basics = [
    "Day 1 of your cycle is the first day of real bleeding (not light spotting). The cycle ends the day before your next period starts.",
    "A typical adult cycle is 21 to 35 days (teens: 21 to 45). The '28 days with ovulation on day 14' pattern is just an average, and many healthy cycles look different.",
    "The follicular phase (before ovulation) changes length the most. The luteal phase (after ovulation) is steadier, usually about 10 to 16 days, often 12 to 14.",
    "Stress, illness, travel, big changes in sleep, weight or exercise, thyroid problems, PCOS, breastfeeding, and some medicines can all shift your cycle.",
    "Ovulation can happen earlier or later than expected, even in regular cycles, so a prediction is a guide and not a guarantee.",
  ];

  static const String basicsHelp =
      "See a doctor if: your periods stop for 3 months or more (and you are not pregnant), cycles are often shorter than 21 or longer than 35 days, "
      "bleeding lasts more than 7 days, you soak a pad or tampon every hour for several hours, or pain stops you from doing normal things.";

  static const List<PhaseInfo> phases = [
    PhaseInfo(
      phase: CyclePhase.menstrual,
      daysLabel: 'About days 1 to 5 (bleeding lasts 2 to 7 days)',
      tagline: 'Release and rest',
      whatsHappening:
          'If there is no pregnancy, estrogen and progesterone drop and the thickened lining of the uterus '
          'breaks down and leaves the body as your period. Total blood loss is usually around 30 to 80 ml over the whole period.',
      hormones: [
        HormoneNote('Estrogen', 'Low', 'Lowest around day 1, then starts to climb slowly as new egg follicles begin to grow.', 'about 20 to 80 pg/mL'),
        HormoneNote('Progesterone', 'Very low', 'Stays low until after ovulation.', 'under 1 ng/mL'),
        HormoneNote('FSH', 'Starting to rise', 'Nudges a group of follicles to start maturing.', 'about 3 to 10 mIU/mL'),
        HormoneNote('LH', 'Low', 'Quiet for now.', 'about 2 to 12 mIU/mL'),
        HormoneNote('Prostaglandins', 'High in the womb lining', 'Not a sex hormone. They make the uterus contract, which causes cramps.', 'no standard number'),
      ],
      feel: [
        'Tired or low on energy, wanting rest and quiet',
        'Mood can feel flat or tender on days 1 to 2, then often lifts',
        'Some people feel relief once PMS ends',
      ],
      symptoms: [
        'Cramps (lower belly or thighs)',
        'Lower back ache',
        'Fatigue',
        'Headache',
        'Bloating',
        'Loose stools',
        'Breast tenderness fading',
      ],
      selfCare: [
        'A heat pad or warm bath on the lower belly',
        'Iron-rich foods (lentils, leafy greens, eggs, jaggery) and plenty of water',
        'Gentle walking or stretching, and earlier bedtimes',
        'Ask a pharmacist or doctor which pain relief is right for you',
      ],
      whenToGetHelp:
          'Soaking through a pad or tampon every hour for several hours, clots bigger than a coin, bleeding over 7 days, '
          'feeling dizzy or faint, or pain that stops you from your usual day.',
    ),
    PhaseInfo(
      phase: CyclePhase.follicular,
      daysLabel: 'About days 6 to 12 (the follicular phase starts on day 1)',
      tagline: 'Building up',
      whatsHappening:
          'FSH helps several follicles grow, and one usually becomes dominant. The growing follicle makes more and more estrogen, '
          'which rebuilds and thickens the uterine lining and thins and changes cervical mucus.',
      hormones: [
        HormoneNote('Estrogen', 'Rising steadily', 'Climbs toward its mid-cycle peak.', 'about 50 to 200 pg/mL, rising'),
        HormoneNote('FSH', 'Moderate, then falling', 'Drops as the dominant follicle takes over.', 'about 3 to 10 mIU/mL'),
        HormoneNote('LH', 'Low, starting to rise', 'Begins to climb near the end of this phase.', 'about 2 to 12 mIU/mL'),
        HormoneNote('Progesterone', 'Low', 'Stays under 1 ng/mL until after ovulation.', 'under 1 ng/mL'),
        HormoneNote('Testosterone', 'Small rise', 'A modest increase can lift energy and libido.', 'very low, varies'),
      ],
      feel: [
        'Energy and motivation rising',
        'Brighter mood and clearer thinking',
        'More social, more creative, easier to start new things',
        'Libido gradually increasing',
      ],
      symptoms: [
        'Usually fewer symptoms',
        'Skin often looks clearer',
        'Discharge goes from dry or sticky to creamy',
        'Occasional mild pelvic twinges',
      ],
      selfCare: [
        'Good time for harder workouts and new projects if you feel up to it',
        'Plan social things while energy is up',
        'If your period was heavy, keep up iron and protein',
      ],
      whenToGetHelp:
          'Bleeding between periods that keeps happening, or ongoing pelvic pain, is worth checking with a doctor.',
    ),
    PhaseInfo(
      phase: CyclePhase.ovulatory,
      daysLabel: 'About days 13 to 15 (around ovulation)',
      tagline: 'Peak and release',
      whatsHappening:
          'High estrogen triggers a sudden surge of LH. About 24 to 36 hours after the surge starts, the egg is released (ovulation). '
          'The egg lives only about 12 to 24 hours, but sperm can survive up to 5 days, so the fertile window is roughly the 5 days before ovulation plus ovulation day.',
      hormones: [
        HormoneNote('Estrogen', 'Peak', 'Highest just before ovulation, then dips briefly.', 'about 150 to 400 pg/mL or more'),
        HormoneNote('LH', 'Sharp surge', 'The surge is what ovulation tests detect.', 'surge roughly 20 to 75+ mIU/mL'),
        HormoneNote('FSH', 'Small mid-cycle bump', 'A smaller rise at the same time as the LH surge.', 'about 6 to 17 mIU/mL'),
        HormoneNote('Progesterone', 'Just starting to rise', 'Climbs after the egg is released.', 'about 1 to 3 ng/mL'),
      ],
      feel: [
        'Many feel at their most energetic, confident and sociable',
        'Libido is often highest',
        'Some feel nothing special at all, and that is normal too',
      ],
      symptoms: [
        'Clear, stretchy "egg-white" discharge',
        'One-sided pelvic twinge (mittelschmerz) in some people',
        'Light spotting for a day in some',
        'Mild breast tenderness or bloating',
        'Resting body temperature rises slightly after ovulation (about 0.2 to 0.5 °C)',
      ],
      selfCare: [
        'Stay hydrated and keep moving if you feel good',
        'If you are trying to avoid pregnancy, use reliable contraception. Cycle predictions are not birth control',
        'If you are trying to conceive, this is the time to pay attention to',
      ],
      whenToGetHelp:
          'Sudden severe one-sided pain, especially with dizziness, fainting or a missed period, needs urgent medical care.',
    ),
    PhaseInfo(
      phase: CyclePhase.luteal,
      daysLabel: 'About days 16 to 28 (until your next period)',
      tagline: 'Slow down and settle',
      whatsHappening:
          'After ovulation the empty follicle becomes the corpus luteum, which makes progesterone (and some estrogen) to prepare the lining for a possible pregnancy. '
          'If there is no pregnancy it fades after about 10 to 14 days, hormone levels fall, and that drop triggers your period.',
      hormones: [
        HormoneNote('Progesterone', 'Rises, peaks, then falls', 'Peaks about 7 days after ovulation (around day 21 in a 28-day cycle), then drops if there is no pregnancy.', 'peak about 5 to 20 ng/mL'),
        HormoneNote('Estrogen', 'Second, smaller rise, then falls', 'Rises again mid-luteal, then falls sharply in the last days.', 'about 50 to 200 pg/mL'),
        HormoneNote('LH and FSH', 'Low', 'Both stay low until the next cycle begins.', 'about 1 to 10 mIU/mL'),
      ],
      feel: [
        'Early on: calm, even a bit sleepy (progesterone has a sedating effect)',
        'Mid: slower pace, bigger appetite, wanting comfort and routine',
        'Late (PMS days): irritable, anxious, tearful or low, easily overwhelmed',
        'The fall in estrogen and progesterone may affect mood chemicals such as serotonin',
      ],
      symptoms: [
        'Bloating and water retention',
        'Breast tenderness',
        'Cravings and bigger appetite',
        'Acne or oilier skin',
        'Headaches',
        'Trouble sleeping',
        'Fatigue and brain fog',
        'Cramps or spotting just before the period',
      ],
      selfCare: [
        'Regular sleep and steady meals with slow-release carbs and protein',
        'Less caffeine and alcohol if they make you anxious or bloated',
        'Gentle exercise such as walking, yoga or stretching',
        'Lighter plans where you can, and journaling what you feel',
      ],
      whenToGetHelp:
          'Many people notice PMS, and about 3 to 8 in 100 have a severe form called PMDD. If you feel hopeless, extremely angry or low in the week or two before '
          'your period and it eases soon after, please talk to a doctor. It is treatable. If you ever feel unsafe, call Tele-MANAS 14416 or emergency services on 112.',
    ),
  ];

  /// Typical 28-day cycle, ovulation around day 14.
  static const List<DayGuide> days = [
    DayGuide(1, CyclePhase.menstrual, 'Estrogen and progesterone at their lowest; prostaglandins high', 'Tired, tender, wanting quiet', 'Bleeding starts, cramps often strongest, backache, headache'),
    DayGuide(2, CyclePhase.menstrual, 'Still low; FSH starts creeping up', 'Low energy, sensitive mood', 'Often the heaviest flow, cramps, fatigue, loose stools'),
    DayGuide(3, CyclePhase.menstrual, 'Estrogen starts to inch up', 'Slowly feeling a little lighter', 'Flow easing, milder cramps, bloating going down'),
    DayGuide(4, CyclePhase.menstrual, 'FSH is recruiting follicles; estrogen low but rising', 'Energy trickling back', 'Light flow, mild backache'),
    DayGuide(5, CyclePhase.menstrual, 'Estrogen climbing', 'Calmer, clearer head', 'Flow light or ending, maybe brown spotting'),
    DayGuide(6, CyclePhase.follicular, 'Estrogen rising steadily; progesterone low', 'Fresher and more motivated', 'Dry or sticky discharge, few symptoms'),
    DayGuide(7, CyclePhase.follicular, 'A dominant follicle begins to emerge', 'Brighter mood, better focus', 'Few symptoms; skin may look clearer'),
    DayGuide(8, CyclePhase.follicular, 'Estrogen keeps rising', 'More energy for workouts and plans', 'Sticky or creamy discharge begins'),
    DayGuide(9, CyclePhase.follicular, 'Estrogen rising faster', 'Social, confident, creative', 'Creamy white discharge'),
    DayGuide(10, CyclePhase.follicular, 'Estrogen climbing toward its peak; lining thickening', 'Upbeat, good focus and memory', 'Increasing wetness; libido may rise'),
    DayGuide(11, CyclePhase.follicular, 'Estrogen high and rising; small testosterone bump', 'Strong energy, outgoing', 'Wetter, slippery discharge'),
    DayGuide(12, CyclePhase.follicular, 'Estrogen near its peak', 'Peak mood and energy for many', 'Clear, watery or stretchy discharge'),
    DayGuide(13, CyclePhase.ovulatory, 'Estrogen at its peak; LH surge may begin', 'Confident, higher libido', 'Egg-white discharge, possible mild pelvic twinge'),
    DayGuide(14, CyclePhase.ovulatory, 'LH peaks and the egg is released around now; progesterone starts to rise', 'Peak energy for many; some feel nothing special', 'Egg-white discharge; one-sided pain or light spotting in some'),
    DayGuide(15, CyclePhase.ovulatory, 'The egg survives only 12 to 24 hours; progesterone climbing; estrogen dips briefly', 'Energy steady or slightly lower', 'Discharge turns thicker or cloudy; slight temperature rise'),
    DayGuide(16, CyclePhase.luteal, 'Progesterone rising; estrogen starts a second, smaller rise', 'Calmer, a little sleepy', 'Sticky or creamy discharge, mild bloating'),
    DayGuide(17, CyclePhase.luteal, 'Progesterone climbing', 'Steady and more inward', 'Breast tenderness may begin, appetite up'),
    DayGuide(18, CyclePhase.luteal, 'Progesterone rising; lining thickening', 'Slower pace, likes routine', 'Bloating, cravings, mild fatigue'),
    DayGuide(19, CyclePhase.luteal, 'Progesterone high', 'Detail-focused, less social appetite', 'Sleepier, body feels warmer'),
    DayGuide(20, CyclePhase.luteal, 'Progesterone and estrogen both elevated', 'Can feel calm or restless', 'Tender breasts, bloating, cravings'),
    DayGuide(21, CyclePhase.luteal, 'Progesterone usually peaks (about 7 days after ovulation)', 'Cozy, tired, reflective', 'Fatigue, bloating, appetite up, skin changes'),
    DayGuide(22, CyclePhase.luteal, 'Progesterone high and plateauing', 'Mood still steady for many', 'Constipation, tender breasts'),
    DayGuide(23, CyclePhase.luteal, 'If there is no pregnancy, the corpus luteum starts to fade and hormones begin to fall', 'Early PMS: touchier, easily overwhelmed', 'Acne, headache, water retention'),
    DayGuide(24, CyclePhase.luteal, 'Progesterone falling', 'Irritability or anxiety may start', 'Cravings, poor sleep, bloating'),
    DayGuide(25, CyclePhase.luteal, 'Estrogen and progesterone dropping', 'Low mood, tearful or on edge', 'Headaches, sore breasts, backache'),
    DayGuide(26, CyclePhase.luteal, 'Both hormones falling toward their lowest', 'PMS often at its peak', 'Fatigue, brain fog, cramps may begin'),
    DayGuide(27, CyclePhase.luteal, 'Hormones low; prostaglandins rising in the lining', 'Sensitive, needing rest and quiet', 'Cramping, loose stools, spotting possible'),
    DayGuide(28, CyclePhase.luteal, 'Lowest levels; the next cycle is about to begin', 'Often ready to slow right down', 'Cramps, bloating, mood dips; period may start'),
  ];

  /// Maps the user's own cycle day onto the 28-day guide above, lining up
  /// ovulation so that shorter and longer cycles still match sensibly.
  static DayGuide guideFor(int cycleDay, int averageLength) {
    final day = cycleDay < 1 ? 1 : cycleDay;
    final ovulationDay = averageLength - 14 < 10 ? 10 : averageLength - 14;
    int template;
    if (day <= 5) {
      template = day;
    } else if (day <= ovulationDay) {
      template = (day * 14 / ovulationDay).round();
      if (template < 6) template = 6;
    } else {
      template = 14 + (day - ovulationDay);
    }
    if (template > 28) template = 28;
    return days[template - 1];
  }
}

enum DischargeStatus { normal, watch, seeDoctor }

class DischargeType {
  const DischargeType({
    required this.name,
    required this.looks,
    required this.when,
    required this.meaning,
    required this.status,
  });

  final String name;
  final String looks;
  final String when;
  final String meaning;
  final DischargeStatus status;
}

class DischargeContent {
  static const String intro =
      'Vaginal discharge is normal and healthy. It keeps the vagina clean and changes with your hormones. '
      'A teaspoon or so a day (a few millilitres) is typical, but amounts differ a lot. '
      'What matters most is a change from YOUR usual, especially with itching, pain or a strong smell.';

  static const String howToCheck =
      'Wash your hands, wipe with white toilet paper or look at your underwear, and notice the colour and texture. '
      'To check stretchiness, gently press a little between thumb and finger and see how far it stretches.';

  static const List<DischargeType> types = [
    DischargeType(
      name: 'Little or none (dry)',
      looks: 'You notice almost no discharge',
      when: 'Often right after your period, and when estrogen is low',
      meaning: 'Normal. Dry days are common between the end of a period and the start of the fertile days.',
      status: DischargeStatus.normal,
    ),
    DischargeType(
      name: 'Sticky or pasty',
      looks: 'White or off-white, tacky, crumbly or thick like paste, usually small amounts',
      when: 'A few days after your period and again after ovulation',
      meaning: 'Normal. Estrogen is still low or progesterone is taking over, so mucus is thick.',
      status: DischargeStatus.normal,
    ),
    DischargeType(
      name: 'Creamy',
      looks: 'White or pale, smooth like lotion',
      when: 'As estrogen rises before ovulation, and in much of the luteal phase',
      meaning: 'Normal. Also common in early pregnancy (thin milky white discharge).',
      status: DischargeStatus.normal,
    ),
    DischargeType(
      name: 'Watery',
      looks: 'Clear and thin, can be a lot, like water',
      when: 'In the days approaching ovulation, and sometimes after exercise',
      meaning: 'Normal. Rising estrogen makes mucus thinner and more plentiful.',
      status: DischargeStatus.normal,
    ),
    DischargeType(
      name: 'Egg-white',
      looks: 'Clear, slippery, very stretchy (can stretch a few centimetres between fingers)',
      when: 'The most fertile days, usually 1 to 3 days before ovulation and on ovulation day',
      meaning: 'Normal. This is peak-estrogen mucus that helps sperm travel, so pregnancy is most likely now.',
      status: DischargeStatus.normal,
    ),
    DischargeType(
      name: 'Brown',
      looks: 'Brown or dark red, sometimes with old-blood streaks',
      when: 'At the start or end of a period',
      meaning: 'Usually old blood leaving slowly, and normal. See a doctor if it is frequent, between periods for several cycles, or you are past menopause.',
      status: DischargeStatus.watch,
    ),
    DischargeType(
      name: 'Pink or light red spotting',
      looks: 'A few drops of pink or light red blood',
      when: 'Around ovulation, a week or so before a period (can be implantation), or when starting or changing hormonal birth control',
      meaning: 'Often harmless. If you could be pregnant, or spotting is heavy, keeps happening, or follows sex, check with a doctor.',
      status: DischargeStatus.watch,
    ),
    DischargeType(
      name: 'Thick, white and clumpy (like cottage cheese)',
      looks: 'White, lumpy, usually no smell, with itching, burning or redness',
      when: 'Any time, more likely after antibiotics, with high blood sugar, or in pregnancy',
      meaning: 'This pattern is typical of a yeast infection. A pharmacist or doctor can confirm and advise treatment.',
      status: DischargeStatus.seeDoctor,
    ),
    DischargeType(
      name: 'Grey or white, thin, fishy smell',
      looks: 'Thin and watery, grey-white, with a strong fishy smell, especially after sex',
      when: 'Any time',
      meaning: 'This pattern is typical of bacterial vaginosis (BV), which is common and treatable. See a doctor.',
      status: DischargeStatus.seeDoctor,
    ),
    DischargeType(
      name: 'Yellow, green or frothy',
      looks: 'Yellow or green, thick or frothy, often smelly, maybe with itching, pain when peeing or pelvic pain',
      when: 'Any time, especially after unprotected sex',
      meaning: 'Can signal an infection such as trichomoniasis, chlamydia or gonorrhoea. Please see a doctor and consider an STI test.',
      status: DischargeStatus.seeDoctor,
    ),
    DischargeType(
      name: 'Bright red bleeding between periods, or after sex',
      looks: 'Blood that is not part of your period',
      when: 'Any time',
      meaning: 'There are many possible causes, most of them treatable, but it should be checked, especially if it repeats.',
      status: DischargeStatus.seeDoctor,
    ),
  ];

  static const List<String> seeDoctorWhen = [
    'Itching, burning, soreness or swelling',
    'A strong or foul smell that is new for you',
    'Green, yellow, grey or frothy discharge',
    'Pain in your lower belly, during sex or when peeing',
    'Bleeding between periods, after sex, or after menopause',
    'Fever, or discharge after a recent pregnancy, birth, IUD insertion or procedure',
  ];

  static const List<String> tips = [
    'Do not douche, and avoid scented soaps, sprays and wipes inside the vagina. The vagina cleans itself.',
    'Wear breathable cotton underwear, and change out of damp clothes soon after swimming or exercise.',
    'Wipe front to back.',
    'Hormonal birth control can change your discharge pattern.',
  ];
}

class ContraceptionMethod {
  const ContraceptionMethod({
    required this.name,
    required this.category,
    required this.emoji,
    required this.typicalFailure,
    required this.how,
    required this.use,
    required this.pros,
    required this.cons,
    required this.protectsSti,
    this.note,
  });

  final String name;
  final String category;
  final String emoji;

  /// Approx. pregnancies per 100 people per year with typical use.
  final String typicalFailure;
  final String how;
  final String use;
  final List<String> pros;
  final List<String> cons;
  final bool protectsSti;
  final String? note;
}

class ContraceptionContent {
  static const String disclaimer =
      'Figures are approximate pregnancies per 100 people in one year of typical use (from CDC and WHO style summaries). '
      'The best method is the one that suits your body, health and life, so talk to a doctor, pharmacist or sexual health clinic before starting or changing.';

  static const List<String> categories = [
    'All',
    'Hormonal',
    'Long-acting',
    'Barrier',
    'Natural',
    'Permanent',
    'Emergency',
  ];

  static const List<String> facts = [
    'Only condoms protect against most STIs (including HIV). Pair them with another method for the best protection against both pregnancy and infection.',
    'You can get pregnant from sex during your period, especially with shorter cycles, because sperm can live up to 5 days.',
    'Tracking your cycle or an app prediction is NOT contraception. Ovulation can shift, even in regular cycles.',
    'Bleeding during the "pill-free" week of the combined pill is a withdrawal bleed caused by the break in hormones, not a natural period.',
    'Most hormonal methods do not cause lasting infertility. Fertility usually returns soon after stopping (the injection can take several months).',
    'Some medicines (for example certain epilepsy drugs, rifampicin and St John\'s wort) can make hormonal methods work less well. Tell your doctor or pharmacist what you take.',
    'Vomiting or severe diarrhoea soon after a pill can reduce how well it works. Check the leaflet or ask a pharmacist.',
    'Different methods suit different people. Health conditions, smoking, migraines with aura, and blood-clot history all affect which methods are safe.',
  ];

  static const List<ContraceptionMethod> methods = [
    ContraceptionMethod(
      name: 'Male (external) condom',
      category: 'Barrier',
      emoji: '🛡️',
      typicalFailure: 'About 13 (2 with perfect use)',
      how: 'A thin sheath that stops sperm from reaching the egg and blocks most STIs.',
      use: 'A new one for every act of sex, put on before any genital contact.',
      pros: ['Protects against most STIs including HIV', 'No hormones', 'Easy to buy; used only when needed'],
      cons: ['Can slip or break if used wrongly', 'Needs to be used correctly every time', 'Latex allergy (non-latex versions exist)'],
      protectsSti: true,
      note: 'Check the expiry date. Use water-based or silicone-based lube with latex, never oil-based.',
    ),
    ContraceptionMethod(
      name: 'Female (internal) condom',
      category: 'Barrier',
      emoji: '🛡️',
      typicalFailure: 'About 21 (5 with perfect use)',
      how: 'A soft pouch worn inside the vagina that blocks sperm and many STIs.',
      use: 'A new one each time; it can be inserted ahead of sex.',
      pros: ['Protects against many STIs', 'No hormones', 'Can be inserted in advance'],
      cons: ['Less widely available and a bit harder to use at first', 'Can slip', 'Do not use together with a male condom'],
      protectsSti: true,
    ),
    ContraceptionMethod(
      name: 'Combined pill',
      category: 'Hormonal',
      emoji: '💊',
      typicalFailure: 'About 7 (0.3 with perfect use)',
      how: 'Contains estrogen and progestin. Mainly stops ovulation and thickens cervical mucus.',
      use: 'One pill at the same time every day.',
      pros: ['Often lighter, more regular periods and less cramping', 'Can help with acne', 'Easily stopped if you want to conceive'],
      cons: ['Must be taken daily', 'Possible nausea, spotting, headaches, breast tenderness', 'Small risk of blood clots; not suitable for everyone (for example smokers over 35 or migraine with aura)'],
      protectsSti: false,
    ),
    ContraceptionMethod(
      name: 'Progestin-only pill (mini-pill)',
      category: 'Hormonal',
      emoji: '💊',
      typicalFailure: 'About 7 (0.3 with perfect use)',
      how: 'Contains only progestin. Thickens cervical mucus and may stop ovulation.',
      use: 'One pill every day at a similar time; some types have a stricter time window than others.',
      pros: ['No estrogen, so suitable for many who cannot use the combined pill', 'Safe while breastfeeding'],
      cons: ['Irregular bleeding is common', 'Timing is important', 'Possible mood changes, headaches or breast tenderness'],
      protectsSti: false,
    ),
    ContraceptionMethod(
      name: 'Contraceptive patch',
      category: 'Hormonal',
      emoji: '🩹',
      typicalFailure: 'About 7',
      how: 'A skin patch that releases estrogen and progestin.',
      use: 'A new patch each week for 3 weeks, then a patch-free week.',
      pros: ['No daily pill to remember', 'Periods often lighter and more regular'],
      cons: ['Skin irritation', 'Can be seen on the skin', 'Same cautions as the combined pill; may work less well at higher body weight'],
      protectsSti: false,
    ),
    ContraceptionMethod(
      name: 'Vaginal ring',
      category: 'Hormonal',
      emoji: '⭕',
      typicalFailure: 'About 7',
      how: 'A flexible ring placed in the vagina that releases estrogen and progestin.',
      use: 'Worn for 3 weeks, removed for 1 week, then a new ring.',
      pros: ['Only needs attention once a month', 'Periods often lighter and more regular'],
      cons: ['Some people dislike inserting it', 'Vaginal irritation or discharge changes', 'Same cautions as the combined pill'],
      protectsSti: false,
    ),
    ContraceptionMethod(
      name: 'Contraceptive injection',
      category: 'Hormonal',
      emoji: '💉',
      typicalFailure: 'About 4',
      how: 'A progestin injection that stops ovulation.',
      use: 'One injection about every 12 to 13 weeks, given by a health professional.',
      pros: ['Nothing to remember daily', 'Private', 'Good option when estrogen cannot be used'],
      cons: ['Irregular bleeding, and periods may stop', 'Possible weight gain', 'Fertility can take several months to return after stopping', 'Can reduce bone density a little (usually recovers)'],
      protectsSti: false,
    ),
    ContraceptionMethod(
      name: 'Implant',
      category: 'Long-acting',
      emoji: '📏',
      typicalFailure: 'Under 1 (about 0.1)',
      how: 'A small rod placed under the skin of the upper arm that releases progestin and stops ovulation.',
      use: 'Inserted and removed by a trained professional; lasts about 3 to 5 years depending on the product.',
      pros: ['One of the most effective methods', 'Nothing to remember', 'Fertility returns quickly after removal'],
      cons: ['Irregular bleeding is the most common side effect', 'Needs a small procedure to insert and remove', 'Possible mood changes, headaches or acne'],
      protectsSti: false,
    ),
    ContraceptionMethod(
      name: 'Hormonal IUD',
      category: 'Long-acting',
      emoji: '🧷',
      typicalFailure: 'Under 1 (about 0.1 to 0.4)',
      how: 'A small T-shaped device in the uterus releasing a low dose of progestin. It thickens mucus and thins the lining.',
      use: 'Fitted by a clinician; lasts about 3 to 8 years depending on the brand.',
      pros: ['Very effective, nothing to remember', 'Periods often become much lighter or stop (also used for heavy periods)', 'Fertility returns quickly after removal'],
      cons: ['Cramping or pain when fitted', 'Irregular spotting for the first months', 'Rare risks: the device moves out of place, or in very rare cases pierces the womb'],
      protectsSti: false,
    ),
    ContraceptionMethod(
      name: 'Copper IUD (non-hormonal)',
      category: 'Long-acting',
      emoji: '🧷',
      typicalFailure: 'Under 1 (about 0.8)',
      how: 'A copper device in the uterus that is toxic to sperm and eggs. No hormones.',
      use: 'Fitted by a clinician; works for about 10 years or more.',
      pros: ['Hormone-free', 'Very effective right after insertion', 'Also the most effective emergency contraception', 'Fertility returns quickly after removal'],
      cons: ['Periods can be heavier and more painful, especially at first', 'Cramping when fitted', 'Rare risks like expulsion or perforation'],
      protectsSti: false,
    ),
    ContraceptionMethod(
      name: 'Diaphragm or cervical cap (with spermicide)',
      category: 'Barrier',
      emoji: '🥣',
      typicalFailure: 'About 17',
      how: 'A soft cup placed over the cervix with spermicide to block and kill sperm.',
      use: 'Inserted before sex and left in for several hours afterwards; needs to be fitted to you.',
      pros: ['No hormones', 'Used only when needed'],
      cons: ['Less effective than many methods', 'Needs fitting and practice', 'Spermicide can irritate; slightly higher risk of urinary infections'],
      protectsSti: false,
    ),
    ContraceptionMethod(
      name: 'Spermicide alone',
      category: 'Barrier',
      emoji: '🧪',
      typicalFailure: 'About 21',
      how: 'A gel, foam or film placed in the vagina that kills sperm.',
      use: 'Inserted shortly before sex, each time.',
      pros: ['No prescription needed', 'No hormones'],
      cons: ['One of the least effective methods', 'Can irritate and may raise STI risk with frequent use'],
      protectsSti: false,
    ),
    ContraceptionMethod(
      name: 'Fertility awareness methods',
      category: 'Natural',
      emoji: '📅',
      typicalFailure: 'About 2 to 23 (depends heavily on the method)',
      how: 'Tracking signs such as cervical mucus, morning temperature and cycle dates to avoid sex or use protection on fertile days.',
      use: 'Daily tracking and good training; calendar-only methods are the least reliable.',
      pros: ['No hormones or devices', 'Helps you understand your body'],
      cons: ['Needs daily effort and discipline', 'Less reliable with irregular cycles, illness or stress', 'No STI protection'],
      protectsSti: false,
      note: "Tua's period and ovulation predictions are estimates for understanding your cycle. They are not a way to prevent pregnancy.",
    ),
    ContraceptionMethod(
      name: 'Withdrawal (pulling out)',
      category: 'Natural',
      emoji: '↩️',
      typicalFailure: 'About 20 (4 with perfect use)',
      how: 'The penis is withdrawn from the vagina before ejaculation.',
      use: 'Needs good control and timing every time.',
      pros: ['No cost, no hormones'],
      cons: ['Fails often in real life', 'Sperm can be present before ejaculation', 'No STI protection'],
      protectsSti: false,
    ),
    ContraceptionMethod(
      name: 'Sterilisation',
      category: 'Permanent',
      emoji: '✂️',
      typicalFailure: 'Under 1 (tubal ligation about 0.5; vasectomy about 0.15)',
      how: 'A surgical procedure that blocks the tubes that carry eggs (tubal ligation) or sperm (vasectomy).',
      use: 'One-time procedure done by a surgeon; considered permanent.',
      pros: ['Highly effective', 'Nothing to remember afterwards'],
      cons: ['Meant to be permanent; reversal is difficult and often unsuccessful', 'Surgical risks', 'No STI protection'],
      protectsSti: false,
    ),
    ContraceptionMethod(
      name: 'Emergency contraception',
      category: 'Emergency',
      emoji: '🚨',
      typicalFailure: 'Depends on type and timing',
      how: 'Used after unprotected sex or a contraception failure. Pills delay ovulation; a copper IUD can also be fitted.',
      use: 'Levonorgestrel pill: as soon as possible, within 3 days (72 hours). Ulipristal pill: within 5 days (prescription in many places). Copper IUD: within 5 days, and the most effective option.',
      pros: ['Can prevent pregnancy after unprotected sex', 'The sooner it is taken, the better it works', 'It is not an abortion pill and does not harm an existing pregnancy'],
      cons: ['Not meant for regular use', 'Pills may be less effective at higher body weight', 'May cause nausea, headache or a changed next period', 'No STI protection'],
      protectsSti: false,
      note: 'Ask a pharmacist or clinic right away. If your next period is more than a week late, take a pregnancy test.',
    ),
  ];
}
