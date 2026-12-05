import 'bazi_service.dart';

/// The Ten Gods (十神): how a stem relates to the Day Master, by element and
/// polarity.
enum TenGod {
  friend(
    '比肩',
    'Friend',
    'peers, independence and self-belief',
    'Your own energy is doubled. Confidence rises, and you prefer to act on your own terms.',
    'Competition and stubbornness. Money can slip away through sharing or rivals.',
    'Team up with equals, but keep your finances and agreements clear.',
  ),
  robWealth(
    '劫财',
    'Rob Wealth',
    'bold moves, rivals and risk',
    'Courage, drive and quick action. You can win people over and push through obstacles.',
    'Impulsive spending, gambling and people who take more than they give.',
    'Avoid risky investments and lending money. Channel the drive into a clear goal.',
  ),
  eatingGod(
    '食神',
    'Eating God',
    'creativity, enjoyment and talent',
    'Ideas flow, and so do food, comfort and good humour. Talent is noticed naturally.',
    'Too much comfort can turn into laziness or overindulgence.',
    'Create, teach, cook, perform. Share your skills and let them earn for you.',
  ),
  hurtingOfficer(
    '伤官',
    'Hurting Officer',
    'brilliance, rebellion and self-expression',
    'Sharp, original and persuasive. A strong time for innovation and standing out.',
    'Clashing with authority, harsh words and legal or reputation trouble.',
    'Express yourself through work, not arguments. Choose your words with bosses and partners.',
  ),
  indirectWealth(
    '偏财',
    'Indirect Wealth',
    'windfalls, business and generosity',
    'Opportunities from trade, side income and networking. Social and generous energy.',
    'Easy come, easy go. Speculation and overspending.',
    'Pursue business openings and new clients, but keep a savings plan.',
  ),
  directWealth(
    '正财',
    'Direct Wealth',
    'steady income, effort and responsibility',
    'Hard work pays. Salary, savings and practical results grow steadily.',
    'Being too careful or tight can make you miss bigger chances.',
    'Budget, save and build. Reliable effort is rewarded this time.',
  ),
  sevenKillings(
    '七杀',
    'Seven Killings',
    'pressure, challenge and authority',
    'Pressure forges strength. Leadership, courage and fast promotion are possible.',
    'Stress, conflict, accidents and powerful opponents.',
    'Take on a challenge with discipline. Look after your health and avoid confrontation.',
  ),
  directOfficer(
    '正官',
    'Direct Officer',
    'career, recognition and order',
    'Status, promotion and respect. A good time for structure, rules and commitment.',
    'Feeling restricted or under scrutiny.',
    'Follow the proper process, take responsibility and aim for recognition.',
  ),
  indirectResource(
    '偏印',
    'Indirect Resource',
    'intuition, unusual study and solitude',
    'Insight, spirituality and unconventional skills. Good for research and inner work.',
    'Isolation, suspicion and plans that never start.',
    'Study something deep or unusual, but turn insight into action.',
  ),
  directResource(
    '正印',
    'Direct Resource',
    'support, learning and protection',
    'Mentors, qualifications and help arrive. Calm, protected energy.',
    'Relying on others too much, or slow to act.',
    'Study, get certified and accept help from elders and mentors.',
  );

  final String hanzi;
  final String label;
  final String theme;
  final String strength;
  final String caution;
  final String advice;
  const TenGod(
    this.hanzi,
    this.label,
    this.theme,
    this.strength,
    this.caution,
    this.advice,
  );

  static TenGod of(Stem s, Stem dayMaster) {
    final same = s.isYang == dayMaster.isYang;
    final e = s.element, dm = dayMaster.element;
    if (e == dm) return same ? friend : robWealth;
    if (e == dm.produces) return same ? eatingGod : hurtingOfficer;
    if (e == dm.controls) return same ? indirectWealth : directWealth;
    if (e == dm.controlledBy) return same ? sevenKillings : directOfficer;
    return same ? indirectResource : directResource;
  }
}

/// A symbolic star (神煞) or interaction a pillar brings into the chart.
class BaziStar {
  final String hanzi;
  final String name;
  final String meaning;
  final String advice;

  /// False for stars that call for care rather than bring luck.
  final bool lucky;
  const BaziStar(this.hanzi, this.name, this.meaning, this.advice, this.lucky);
}

/// Interpretation of a luck or annual pillar against a natal chart.
class PillarReading {
  final Pillar pillar;
  final BaziChart chart;

  /// True for an annual pillar (Tai Sui applies), false for a luck pillar.
  final bool annual;

  PillarReading(this.pillar, this.chart, {required this.annual});

  Stem get dayMaster => chart.dayMaster;
  TenGod get stemGod => TenGod.of(pillar.stem, dayMaster);

  /// The branch's Ten God, from its main hidden stem.
  TenGod get branchGod =>
      TenGod.of(pillar.branch.hiddenStems.first.$1, dayMaster);

  bool isFavourable(WuXing e) => chart.favourableElements.contains(e);

  int get favourableCount =>
      [pillar.stem.element, pillar.branch.element].where(isFavourable).length;

  String get tone => switch (favourableCount) {
    2 => 'Favourable',
    1 => 'Mixed',
    _ => 'Challenging',
  };

  String get summary {
    final s = pillar.stem.element, b = pillar.branch.element;
    final period = annual ? 'This year' : 'This decade';
    final open = switch (favourableCount) {
      2 =>
        '$period brings ${s == b ? s.label : '${s.label} and ${b.label}'}, '
            'which your chart needs. Energy works with you, so it is a time to move forward.',
      1 =>
        '$period mixes help and challenge: ${isFavourable(s) ? s.label : b.label} supports you, '
            'while ${isFavourable(s) ? b.label : s.label} asks for balance.',
      _ =>
        '$period brings ${s == b ? s.label : '${s.label} and ${b.label}'}, which your chart already has '
            'enough of or finds draining. Go steadily and lean on your favourable elements.',
    };
    return '$open The ${stemGod.label} on top points to ${stemGod.theme}; '
        'the ${branchGod.label} below points to ${branchGod.theme}.';
  }

  /// Symbolic stars and interactions this pillar's branch triggers.
  List<BaziStar> get stars {
    final b = pillar.branch.index;
    final dm = dayMaster.index;
    final out = <BaziStar>[];
    final natal = [chart.year.branch.index, chart.day.branch.index];

    if ([
      dayMaster,
      chart.year.stem,
    ].any((s) => BaziService.noblemanBranches(s).any((n) => n.index == b))) {
      out.add(
        const BaziStar(
          '天乙贵人',
          'Nobleman',
          'Helpful, influential people appear and problems find solutions.',
          'Ask for help, meet mentors and network. Doors open through others.',
          true,
        ),
      );
    }
    if (const [5, 6, 8, 9, 8, 9, 11, 0, 2, 3][dm] == b) {
      out.add(
        const BaziStar(
          '文昌',
          'Academic Star',
          'Clear thinking, study and writing are favoured.',
          'Take a course, sit an exam or write. Learning sticks now.',
          true,
        ),
      );
    }
    if (const [2, 3, 5, 6, 5, 6, 8, 9, 11, 0][dm] == b) {
      out.add(
        const BaziStar(
          '禄',
          'Prosperity Star',
          'Steady income and resources flow to you.',
          'Build your career and income; your efforts are well supported.',
          true,
        ),
      );
    }
    if (dayMaster.isYang &&
        const [3, -1, 6, -1, 6, -1, 9, -1, 0, -1][dm] == b) {
      out.add(
        const BaziStar(
          '羊刃',
          'Goat Blade',
          'Intense, forceful energy: great drive, but sharp edges.',
          'Use the drive for hard goals. Avoid rash decisions, injury and quarrels.',
          false,
        ),
      );
    }

    // Stars from the San He triads of the year and day branches.
    final seen = <String>{};
    for (final n in natal) {
      final g = n % 4; // 申子辰=0, 巳酉丑=1, 寅午戌=2, 亥卯未=3
      void add(List<int> table, BaziStar star) {
        if (table[g] == b && seen.add(star.name)) out.add(star);
      }

      add(
        const [9, 6, 3, 0],
        const BaziStar(
          '桃花',
          'Peach Blossom',
          'Charm, attraction and popularity rise. Romance and social life are active.',
          'Good for dating, marketing and being seen. Stay clear of love triangles.',
          true,
        ),
      );
      add(
        const [2, 11, 8, 5],
        const BaziStar(
          '驿马',
          'Travelling Horse',
          'Movement, travel and change: a new home, job or country.',
          'Say yes to travel and relocation. Expect a busier, more mobile pace.',
          true,
        ),
      );
      add(
        const [4, 1, 10, 7],
        const BaziStar(
          '华盖',
          'Canopy',
          'Spiritual, artistic and solitary interests deepen.',
          'Meditate, study philosophy or the arts. Make time for quiet.',
          true,
        ),
      );
      add(
        const [0, 9, 6, 3],
        const BaziStar(
          '将星',
          'General Star',
          'Leadership and authority: people look to you to lead.',
          'Step up to lead a team or project.',
          true,
        ),
      );
    }

    // Clashes (六冲) and harmonies (六合) with the natal year and day branch.
    for (final (n, palace) in [
      (chart.day.branch.index, 'Day branch (spouse and home)'),
      (chart.year.branch.index, 'Year branch (family and roots)'),
    ]) {
      if ((b - n) % 12 == 6) {
        out.add(
          BaziStar(
            '冲',
            'Clash with your $palace',
            'Change and disruption in this area of life.',
            'Expect movement here. Stay flexible and avoid forcing decisions.',
            false,
          ),
        );
      } else if ((b + n) % 12 == 1) {
        out.add(
          BaziStar(
            '合',
            'Harmony with your $palace',
            'Agreement, partnership and smooth cooperation in this area.',
            'A good time for commitments, partnerships and agreements.',
            true,
          ),
        );
      }
    }

    if (annual) {
      final y = chart.year.branch.index;
      if (b == y) {
        out.add(
          BaziStar(
            '本命年',
            'Your Animal Year',
            'The year of your own ${pillar.branch.animal}, traditionally an unsettled year (犯太岁).',
            // Red (Fire) is the traditional charm, but only when Fire helps
            // this chart; otherwise the favourable colours in the
            // suggestions do that job.
            isFavourable(WuXing.fire)
                ? 'Keep a low profile, avoid big gambles and wear red for protection.'
                : 'Keep a low profile and avoid big gambles.',
            false,
          ),
        );
      }
    }
    return out;
  }

  /// Practical suggestions from the elements, Ten Gods and stars.
  List<String> get suggestions {
    final fav = chart.favourableElements;
    final out = <String>[stemGod.advice];
    if (branchGod != stemGod) out.add(branchGod.advice);
    final present = {pillar.stem.element, pillar.branch.element};
    for (final e in present.where(isFavourable)) {
      out.add(
        'Lean into ${e.label}: ${elementActivity(e)} '
        'Colours: ${e.colors.toLowerCase()}; direction: ${e.direction.toLowerCase()}.',
      );
    }
    final helpers = fav.where((e) => !present.contains(e));
    if (helpers.isNotEmpty) {
      final h = helpers.first;
      out.add(
        'Balance with ${h.label}: wear ${h.colors.toLowerCase()}, '
        'face ${h.direction.toLowerCase()} when you work, and ${elementActivity(h)}',
      );
    }
    for (final s in stars.where((s) => !s.lucky)) {
      out.add(s.advice);
    }
    return out;
  }
}

String elementActivity(WuXing e) => switch (e) {
  WuXing.wood =>
    'learn, plan and grow something new; time with plants and nature helps.',
  WuXing.fire =>
    'be visible, network, present and share your ideas; seek warmth and light.',
  WuXing.earth =>
    'build routines, invest in property or savings, and keep commitments.',
  WuXing.metal =>
    'organise, refine your skills, set clear rules and finish what you start.',
  WuXing.water =>
    'travel, research and communicate; rest well and stay flexible.',
};

/// Meaning of an element arriving in a period for this chart.
String elementEffect(WuXing e, BaziChart chart) {
  final fav = chart.favourableElements.contains(e);
  final relation = relationTo(e, chart.dayMaster.element);
  return fav
      ? '${e.label} ($relation: ${relationMeaning(relation)}) is favourable for you. It ${chart.isStrong ? 'channels your strong Day Master usefully' : 'strengthens your Day Master'}.'
      : '${e.label} ($relation: ${relationMeaning(relation)}) is not one your chart needs. It ${chart.isStrong ? 'adds to an already strong Day Master' : 'draws on your Day Master\'s energy'}, so pace yourself.';
}
