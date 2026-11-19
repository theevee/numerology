/// "Napoleon" life graph: (day & month as one number) × birth year. Each digit
/// of the product is the energy level (0–9) of one 12-year period of life,
/// starting at birth. 0 marks a low point or crisis period.
class LifePeriod {
  final int index;
  final int level;
  final int startAge;
  final int startYear;

  const LifePeriod(this.index, this.level, this.startAge, this.startYear);

  int get endAge => startAge + LifeGraphService.periodYears - 1;
  int get endYear => startYear + LifeGraphService.periodYears - 1;

  bool containsYear(int year) => year >= startYear && year <= endYear;
}

enum Trend { up, down, flat, start }

class LifeGraph {
  final DateTime birthDate;
  final int dayMonth; // e.g. 25 Aug → 2508
  final int product;
  final List<LifePeriod> periods;

  const LifeGraph(this.birthDate, this.dayMonth, this.product, this.periods);

  String get formula => '$dayMonth × ${birthDate.year} = $product';

  Trend trendAt(int i) {
    if (i == 0) return Trend.start;
    final d = periods[i].level - periods[i - 1].level;
    return d > 0 ? Trend.up : (d < 0 ? Trend.down : Trend.flat);
  }

  LifePeriod? periodForYear(int year) {
    for (final p in periods) {
      if (p.containsYear(year)) return p;
    }
    return null;
  }

  List<LifePeriod> get zeroPeriods => [
    for (final p in periods)
      if (p.level == 0) p,
  ];

  LifePeriod get peak => periods.reduce((a, b) => b.level > a.level ? b : a);
}

class LifeGraphService {
  static const periodYears = 12;

  static LifeGraph graphFor(DateTime birth) {
    final dayMonth = int.parse(
      '${birth.day.toString().padLeft(2, '0')}${birth.month.toString().padLeft(2, '0')}',
    );
    final product = dayMonth * birth.year;
    final digits = product.toString().split('').map(int.parse).toList();
    final periods = [
      for (int i = 0; i < digits.length; i++)
        LifePeriod(i, digits[i], i * periodYears, birth.year + i * periodYears),
    ];
    return LifeGraph(birth, dayMonth, product, periods);
  }

  static String levelLabel(int level) => switch (level) {
    0 => 'Crisis point',
    1 || 2 => 'Low energy',
    3 || 4 => 'Building',
    5 || 6 => 'Steady',
    7 || 8 => 'Strong',
    _ => 'Peak',
  };

  static String levelMeaning(int level) => switch (level) {
    0 =>
      'A testing period. Plans may stall, and health, money or relationships need extra care. Go slowly, avoid big risks, and lean on the people you trust.',
    1 || 2 =>
      'Energy is low. Focus on learning, rest and small steady steps rather than big launches.',
    3 || 4 =>
      'Things are picking up. Good for laying foundations and building skills and relationships.',
    5 || 6 =>
      'A balanced, stable period. Effort brings fair results; a good time to consolidate.',
    7 || 8 =>
      'A strong, favourable period. Opportunities come more easily; take initiative and grow.',
    _ =>
      'A peak period. Energy and luck are high. Make the most of it, and save for quieter times ahead.',
  };
}
