import 'dart:math' as math;

/// BaZi (Four Pillars of Destiny) from a birth date.
///
/// Solar-term boundaries use their usual calendar dates (±1 day), so a birth
/// within a day of a boundary may land in the neighbouring month.
enum WuXing { wood, fire, earth, metal, water }

extension ElementInfo on WuXing {
  String get label => switch (this) {
    WuXing.wood => 'Wood',
    WuXing.fire => 'Fire',
    WuXing.earth => 'Earth',
    WuXing.metal => 'Metal',
    WuXing.water => 'Water',
  };

  String get hanzi => switch (this) {
    WuXing.wood => '木',
    WuXing.fire => '火',
    WuXing.earth => '土',
    WuXing.metal => '金',
    WuXing.water => '水',
  };

  /// The element this one feeds in the generating cycle.
  WuXing get produces => WuXing.values[(index + 1) % 5];

  /// The element that feeds this one.
  WuXing get producedBy => WuXing.values[(index + 4) % 5];

  /// The element this one restrains in the controlling cycle.
  WuXing get controls => WuXing.values[(index + 2) % 5];

  WuXing get controlledBy => WuXing.values[(index + 3) % 5];

  String get nature => switch (this) {
    WuXing.wood =>
      'Growth, kindness and vision. Wood people are idealistic planners who keep reaching upward.',
    WuXing.fire =>
      'Passion, warmth and expression. Fire people inspire others and bring energy to any room.',
    WuXing.earth =>
      'Stability, trust and care. Earth people are dependable centres others gather around.',
    WuXing.metal =>
      'Clarity, discipline and integrity. Metal people are decisive and hold high standards.',
    WuXing.water =>
      'Wisdom, adaptability and depth. Water people are perceptive and flow around obstacles.',
  };

  String get colors => switch (this) {
    WuXing.wood => 'Green, teal',
    WuXing.fire => 'Red, orange, purple',
    WuXing.earth => 'Yellow, beige, brown',
    WuXing.metal => 'White, gold, silver',
    WuXing.water => 'Black, navy, blue',
  };

  String get direction => switch (this) {
    WuXing.wood => 'East',
    WuXing.fire => 'South',
    WuXing.earth => 'Centre',
    WuXing.metal => 'West',
    WuXing.water => 'North',
  };

  String get season => switch (this) {
    WuXing.wood => 'Spring',
    WuXing.fire => 'Summer',
    WuXing.earth => 'Late summer',
    WuXing.metal => 'Autumn',
    WuXing.water => 'Winter',
  };
}

/// How an element relates to the Day Master's element.
String relationTo(WuXing e, WuXing dayMaster) {
  if (e == dayMaster) return 'Companion';
  if (e == dayMaster.producedBy) return 'Resource';
  if (e == dayMaster.produces) return 'Output';
  if (e == dayMaster.controls) return 'Wealth';
  return 'Power';
}

String relationMeaning(String relation) => switch (relation) {
  'Companion' => 'friends, peers and self-reliance',
  'Resource' => 'learning, support and mentors',
  'Output' => 'creativity, expression and children',
  'Wealth' => 'money, effort and opportunities',
  _ => 'career, status and discipline',
};

class Stem {
  final int index;
  const Stem(this.index);
  static const _chars = '甲乙丙丁戊己庚辛壬癸';
  static const _pinyin = [
    'Jia',
    'Yi',
    'Bing',
    'Ding',
    'Wu',
    'Ji',
    'Geng',
    'Xin',
    'Ren',
    'Gui',
  ];
  String get char => _chars[index];
  String get pinyin => _pinyin[index];
  WuXing get element => WuXing.values[index ~/ 2];
  bool get isYang => index.isEven;
  String get polarity => isYang ? 'Yang' : 'Yin';
}

class Branch {
  final int index;
  const Branch(this.index);
  static const _chars = '子丑寅卯辰巳午未申酉戌亥';
  static const _animals = [
    'Rat',
    'Ox',
    'Tiger',
    'Rabbit',
    'Dragon',
    'Snake',
    'Horse',
    'Goat',
    'Monkey',
    'Rooster',
    'Dog',
    'Pig',
  ];
  static const _elements = [
    WuXing.water,
    WuXing.earth,
    WuXing.wood,
    WuXing.wood,
    WuXing.earth,
    WuXing.fire,
    WuXing.fire,
    WuXing.earth,
    WuXing.metal,
    WuXing.metal,
    WuXing.earth,
    WuXing.water,
  ];
  String get char => _chars[index];
  String get animal => _animals[index];
  WuXing get element => _elements[index];

  /// Hidden stems (藏干) with their share of the branch.
  List<(Stem, double)> get hiddenStems => const <List<(int, double)>>[
    [(9, 1.0)], // 子 癸
    [(5, 0.6), (9, 0.3), (7, 0.1)], // 丑 己癸辛
    [(0, 0.6), (2, 0.3), (4, 0.1)], // 寅 甲丙戊
    [(1, 1.0)], // 卯 乙
    [(4, 0.6), (1, 0.3), (9, 0.1)], // 辰 戊乙癸
    [(2, 0.6), (6, 0.3), (4, 0.1)], // 巳 丙庚戊
    [(3, 0.7), (5, 0.3)], // 午 丁己
    [(5, 0.6), (3, 0.3), (1, 0.1)], // 未 己丁乙
    [(6, 0.6), (8, 0.3), (4, 0.1)], // 申 庚壬戊
    [(7, 1.0)], // 酉 辛
    [(4, 0.6), (7, 0.3), (3, 0.1)], // 戌 戊辛丁
    [(8, 0.7), (0, 0.3)], // 亥 壬甲
  ][index].map((h) => (Stem(h.$1), h.$2)).toList();

  /// The season this month branch belongs to; 辰戌丑未 are Earth months.
  WuXing get seasonElement => element;
}

/// Seasonal strength of an element in the birth month (旺相休囚死).
enum SeasonState {
  prosperous('旺', 'Prosperous', 'in season, at full strength'),
  growing('相', 'Growing', 'fed by the season, gaining strength'),
  resting('休', 'Resting', 'feeding the season, resting'),
  trapped('囚', 'Trapped', 'held back by the season'),
  dead('死', 'Dead', 'restrained by the season, at its lowest');

  final String hanzi;
  final String label;
  final String meaning;
  const SeasonState(this.hanzi, this.label, this.meaning);

  static SeasonState of(WuXing e, WuXing season) {
    if (e == season) return prosperous;
    if (e == season.produces) return growing;
    if (e == season.producedBy) return resting;
    if (e == season.controlledBy) return trapped;
    return dead;
  }

  bool get supports => this == prosperous || this == growing;
}

class Pillar {
  final String label;
  final Stem stem;
  final Branch branch;
  const Pillar(this.label, this.stem, this.branch);

  /// Position in the sexagenary cycle, 0 = 甲子 … 59 = 癸亥.
  int get cycleIndex => (6 * stem.index - 5 * branch.index) % 60;

  String get chars => '${stem.char}${branch.char}';

  static Pillar fromCycle(int cycle, String label) {
    final c = cycle % 60;
    return Pillar(label, Stem(c % 10), Branch(c % 12));
  }
}

/// One ten-year luck pillar (大运).
class LuckPillar {
  final Pillar pillar;
  final int startAge;
  final int startYear;
  const LuckPillar(this.pillar, this.startAge, this.startYear);

  int get endAge => startAge + 9;
  int get endYear => startYear + 9;
}

class LuckCycles {
  /// True when the pillars step forward from the month pillar.
  final bool forward;

  /// Days between birth and the solar term that sets the start age.
  final int daysToTerm;
  final List<LuckPillar> pillars;
  const LuckCycles(this.forward, this.daysToTerm, this.pillars);

  int get startAge => pillars.first.startAge;

  LuckPillar? at(int year) {
    for (final p in pillars) {
      if (year >= p.startYear && year <= p.endYear) return p;
    }
    return null;
  }
}

class BaziChart {
  final Pillar? hour; // unknown without birth time
  final Pillar day;
  final Pillar month;
  final Pillar year;

  const BaziChart({
    required this.hour,
    required this.day,
    required this.month,
    required this.year,
  });

  List<Pillar> get knownPillars => [?hour, day, month, year];

  Stem get dayMaster => day.stem;

  Map<WuXing, int> get elementCounts {
    final counts = {for (final e in WuXing.values) e: 0};
    for (final p in knownPillars) {
      counts[p.stem.element] = counts[p.stem.element]! + 1;
      counts[p.branch.element] = counts[p.branch.element]! + 1;
    }
    return counts;
  }

  /// The season set by the month branch (月令).
  WuXing get seasonElement => month.branch.seasonElement;

  /// Seasonal state of [e] in the birth month.
  SeasonState seasonState(WuXing e) => SeasonState.of(e, seasonElement);

  /// Points per position in the classic 100-point method. The month branch
  /// (月令, the season) carries 40 because the season decides most of an
  /// element's strength. The Day Master's own stem is not scored.
  static const stemPoints = {'Year': 8, 'Month': 12, 'Day': 0, 'Hour': 12};
  static const branchPoints = {'Year': 4, 'Month': 40, 'Day': 12, 'Hour': 12};

  /// Points for each element; branch points are split over hidden stems.
  Map<WuXing, double> elementPoints({bool includeDayMaster = false}) {
    final pts = {for (final e in WuXing.values) e: 0.0};
    void add(WuXing e, double w) => pts[e] = pts[e]! + w;
    for (final p in knownPillars) {
      final stem = p == day && includeDayMaster ? 8 : stemPoints[p.label]!;
      add(p.stem.element, stem.toDouble());
      for (final (h, share) in p.branch.hiddenStems) {
        add(h.element, branchPoints[p.label]! * share);
      }
    }
    return pts;
  }

  /// Element strengths for the balance bars, Day Master stem included.
  Map<WuXing, double> get elementScores =>
      elementPoints(includeDayMaster: true);

  /// Points that support the Day Master (its element and the one feeding it).
  double get supportPoints {
    final p = elementPoints();
    final dm = dayMaster.element;
    return p[dm]! + p[dm.producedBy]!;
  }

  /// All points scored: 100 with an Hour pillar, 76 without.
  double get totalPoints =>
      elementPoints().values.fold<double>(0, (a, b) => a + b);

  /// Points the month branch alone gives the Day Master.
  double get seasonSupportPoints {
    final dm = dayMaster.element;
    var pts = 0.0;
    for (final (h, share) in month.branch.hiddenStems) {
      if (h.element == dm || h.element == dm.producedBy) {
        pts += branchPoints['Month']! * share;
      }
    }
    return pts;
  }

  Map<WuXing, int> get elementPercents {
    final scores = elementScores;
    final total = scores.values.fold<double>(0, (a, b) => a + b);
    final raw = {for (final e in WuXing.values) e: scores[e]! * 100 / total};
    // Largest-remainder rounding so the bars add up to exactly 100.
    final result = {for (final e in WuXing.values) e: raw[e]!.floor()};
    var remaining = 100 - result.values.fold<int>(0, (a, b) => a + b);
    final byRemainder = WuXing.values.toList()
      ..sort(
        (a, b) =>
            (raw[b]! - raw[b]!.floor()).compareTo(raw[a]! - raw[a]!.floor()),
      );
    for (final e in byRemainder) {
      if (remaining-- <= 0) break;
      result[e] = result[e]! + 1;
    }
    return result;
  }

  /// Share (0..1) of the scored points that support the Day Master.
  double get supportRatio => supportPoints / totalPoints;

  /// Whether the month supports the Day Master (得令): it is in season or
  /// fed by the season.
  bool get dayMasterInSeason => seasonState(dayMaster.element).supports;

  int get totalCharacters => knownPillars.length * 2;

  /// The Day or Hour branch whose hidden stems hold the Day Master's own
  /// element (得地, rooted), or null when it has no root there.
  Pillar? get dayMasterRoot {
    final dm = dayMaster.element;
    for (final p in [day, ?hour]) {
      if (p.branch.hiddenStems.any((h) => h.$1.element == dm)) return p;
    }
    return null;
  }

  /// Strong when supporters hold half the points (得势), or when the Day
  /// Master is in season (得令) and rooted (得地) with at least 40% support.
  /// A Day Master that has both the season and a root is classically strong
  /// even when the other characters slightly outnumber its supporters.
  bool get isStrong =>
      supportRatio >= 0.5 ||
      (dayMasterInSeason && dayMasterRoot != null && supportRatio >= 0.4);

  /// Elements that bring the chart toward balance.
  List<WuXing> get favourableElements {
    final dm = dayMaster.element;
    return isStrong
        ? [dm.produces, dm.controls, dm.controlledBy]
        : [dm.producedBy, dm];
  }

  /// Elements absent from every stem and hidden stem.
  List<WuXing> get missingElements {
    final s = elementScores;
    return [
      for (final e in WuXing.values)
        if (s[e]! == 0) e,
    ];
  }
}

class BaziService {
  /// Approximate start (month, day) of each solar month, from 寅 (Tiger).
  static const _termStarts = [
    (2, 4),
    (3, 6),
    (4, 5),
    (5, 6),
    (6, 6),
    (7, 7),
    (8, 8),
    (9, 8),
    (10, 8),
    (11, 7),
    (12, 7),
    (1, 6),
  ];

  /// Four Pillars for [birth]. [hour] (0..23) adds the Hour pillar.
  static BaziChart chartFor(DateTime birth, {int? hour}) {
    final date = DateTime.utc(birth.year, birth.month, birth.day);

    // Year changes at Li Chun (~Feb 4).
    var year = birth.year;
    if (date.isBefore(DateTime.utc(birth.year, 2, 4))) year -= 1;
    final yearStem = Stem((year - 4) % 10);
    final yearBranch = Branch((year - 4) % 12);

    // Solar month ordinal: 0 = 寅 ... 10 = 子, 11 = 丑.
    int ordinal = 10; // Dec 7 – Jan 5 of the previous solar year
    for (int i = 0; i < 12; i++) {
      final (m, d) = _termStarts[i];
      final startYear = i == 11 ? year + 1 : year;
      final start = DateTime.utc(startYear, m, d);
      if (!date.isBefore(start)) ordinal = i;
    }
    final firstMonthStem = ((yearStem.index % 5) * 2 + 2) % 10;
    final monthStem = Stem((firstMonthStem + ordinal) % 10);
    final monthBranch = Branch((ordinal + 2) % 12);

    final dayPillar = BaziService.dayPillar(date);

    return BaziChart(
      hour: hour == null ? null : hourPillar(hour, dayPillar.stem),
      day: dayPillar,
      month: Pillar('Month', monthStem, monthBranch),
      year: Pillar('Year', yearStem, yearBranch),
    );
  }

  /// Day pillar for any date: (JDN - 11) mod 60, 0 = 甲子.
  static Pillar dayPillar(DateTime d) {
    final date = DateTime.utc(d.year, d.month, d.day);
    final jdn = date.difference(DateTime.utc(2000, 1, 1)).inDays + 2451545;
    return Pillar.fromCycle(jdn - 11, 'Day');
  }

  /// Year pillar for the solar year that starts at Li Chun of [year].
  static Pillar yearPillar(int year) =>
      Pillar('Year', Stem((year - 4) % 10), Branch((year - 4) % 12));

  /// Ten-year luck pillars. They run forward for a Yang year and a male, or
  /// a Yin year and a female; otherwise backward. Every 3 days between birth
  /// and the nearest solar term (in that direction) count as one year.
  static LuckCycles luckCycles(
    DateTime birth,
    BaziChart chart, {
    required bool male,
    int count = 8,
  }) {
    final forward = chart.year.stem.isYang == male;
    final date = DateTime.utc(birth.year, birth.month, birth.day);
    final terms = <DateTime>[
      for (var y = birth.year - 1; y <= birth.year + 1; y++)
        for (final (m, d) in _termStarts) DateTime.utc(y, m, d),
    ]..sort();
    final term = forward
        ? terms.firstWhere((t) => t.isAfter(date))
        : terms.lastWhere((t) => !t.isAfter(date));
    final days = (term.difference(date).inDays).abs();
    final startAge = math.max(1, (days / 3).round());
    final base = chart.month.cycleIndex;
    return LuckCycles(forward, days, [
      for (var i = 1; i <= count; i++)
        LuckPillar(
          Pillar.fromCycle(base + (forward ? i : -i), 'Luck'),
          startAge + (i - 1) * 10,
          birth.year + startAge + (i - 1) * 10,
        ),
    ]);
  }

  /// Nobleman (天乙贵人) branches for a stem:
  /// 甲戊庚 → 丑未, 乙己 → 子申, 丙丁 → 亥酉, 壬癸 → 卯巳, 辛 → 寅午.
  static List<Branch> noblemanBranches(Stem stem) => const <List<int>>[
    [1, 7], // 甲
    [0, 8], // 乙
    [11, 9], // 丙
    [11, 9], // 丁
    [1, 7], // 戊
    [0, 8], // 己
    [1, 7], // 庚
    [2, 6], // 辛
    [3, 5], // 壬
    [3, 5], // 癸
  ][stem.index].map(Branch.new).toList();

  static bool isNoblemanDay(DateTime d, Stem dayMaster) {
    final b = dayPillar(d).branch.index;
    return noblemanBranches(dayMaster).any((n) => n.index == b);
  }

  /// Hour pillar from a known birth hour (0..23) and the day stem.
  static Pillar hourPillar(int hour, Stem dayStem) {
    final branch = ((hour + 1) ~/ 2) % 12;
    final firstStem = (dayStem.index % 5) * 2;
    return Pillar('Hour', Stem((firstStem + branch) % 10), Branch(branch));
  }
}
