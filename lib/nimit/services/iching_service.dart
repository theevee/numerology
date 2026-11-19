import 'dart:math' as math;

/// I Ching divination with the three-coin method.
class Trigram {
  final String name;
  final String image;
  final String symbol;
  const Trigram(this.name, this.image, this.symbol);
}

class Hexagram {
  final int number;
  final String pinyin;
  final String name;
  final String keywords;
  final String message;

  const Hexagram(
    this.number,
    this.pinyin,
    this.name,
    this.keywords,
    this.message,
  );
}

class IChingCast {
  /// Line values bottom→top: 6 old yin, 7 young yang, 8 young yin, 9 old yang.
  final List<int> lines;
  final String? question;
  final DateTime castAt;

  const IChingCast(this.lines, this.castAt, {this.question});

  List<bool> get primaryYang => [for (final v in lines) v == 7 || v == 9];
  List<bool> get relatingYang => [for (final v in lines) v == 7 || v == 6];
  List<int> get changingLines => [
    for (int i = 0; i < 6; i++)
      if (lines[i] == 6 || lines[i] == 9) i + 1,
  ];
  bool get hasChanges => changingLines.isNotEmpty;

  Hexagram get primary => IChingService.hexagramFor(primaryYang);
  Hexagram? get relating =>
      hasChanges ? IChingService.hexagramFor(relatingYang) : null;
  Trigram get lower => IChingService.trigramFor(primaryYang.sublist(0, 3));
  Trigram get upper => IChingService.trigramFor(primaryYang.sublist(3, 6));

  String encode() => lines.join();

  static IChingCast decode(String s, DateTime at, {String? question}) =>
      IChingCast(
        [for (final c in s.split('')) int.parse(c)],
        at,
        question: question,
      );
}

class IChingService {
  // Trigrams keyed by bottom→top yang bits.
  static const _trigrams = {
    '111': Trigram('Qian', 'Heaven', '☰'),
    '110': Trigram('Dui', 'Lake', '☱'),
    '101': Trigram('Li', 'Fire', '☲'),
    '100': Trigram('Zhen', 'Thunder', '☳'),
    '011': Trigram('Xun', 'Wind', '☴'),
    '010': Trigram('Kan', 'Water', '☵'),
    '001': Trigram('Gen', 'Mountain', '☶'),
    '000': Trigram('Kun', 'Earth', '☷'),
  };

  // King Wen numbers: [upper][lower] in the order below.
  static const _order = [
    '111',
    '100',
    '010',
    '001',
    '000',
    '011',
    '101',
    '110',
  ];
  static const _kingWen = [
    [1, 25, 6, 33, 12, 44, 13, 10],
    [34, 51, 40, 62, 16, 32, 55, 54],
    [5, 3, 29, 39, 8, 48, 63, 60],
    [26, 27, 4, 52, 23, 18, 22, 41],
    [11, 24, 7, 15, 2, 46, 36, 19],
    [9, 42, 59, 53, 20, 57, 37, 61],
    [14, 21, 64, 56, 35, 50, 30, 38],
    [43, 17, 47, 31, 45, 28, 49, 58],
  ];

  static String _bits(List<bool> l) => l.map((y) => y ? '1' : '0').join();

  static Trigram trigramFor(List<bool> lines) => _trigrams[_bits(lines)]!;

  static Hexagram hexagramFor(List<bool> lines) {
    final lower = _order.indexOf(_bits(lines.sublist(0, 3)));
    final upper = _order.indexOf(_bits(lines.sublist(3, 6)));
    return hexagrams[_kingWen[upper][lower] - 1];
  }

  static IChingCast cast({String? question, math.Random? random}) {
    final rnd = random ?? math.Random.secure();
    final lines = List.generate(6, (_) {
      var sum = 0;
      for (int c = 0; c < 3; c++) {
        sum += rnd.nextBool() ? 3 : 2;
      }
      return sum;
    });
    return IChingCast(lines, DateTime.now(), question: question);
  }

  static const hexagrams = <Hexagram>[
    Hexagram(
      1,
      'Qián',
      'The Creative',
      'Strength, Initiative, Leadership',
      'Pure creative force is with you. Act with persistence and integrity, and what you begin now can grow into something lasting.',
    ),
    Hexagram(
      2,
      'Kūn',
      'The Receptive',
      'Devotion, Support, Patience',
      'Success comes through receptivity, not force. Follow good guidance, nurture what is already growing, and let things ripen.',
    ),
    Hexagram(
      3,
      'Zhūn',
      'Difficulty at the Beginning',
      'Birth, Chaos, Perseverance',
      'New beginnings are messy. Do not rush ahead; gather helpers, put things in order, and keep going.',
    ),
    Hexagram(
      4,
      'Méng',
      'Youthful Folly',
      'Learning, Humility, Guidance',
      'You do not yet have all the answers. Approach a good teacher with sincerity and be willing to learn.',
    ),
    Hexagram(
      5,
      'Xū',
      'Waiting',
      'Patience, Nourishment, Timing',
      'The rain will come. Wait with calm confidence, look after yourself, and act when the moment is clearly right.',
    ),
    Hexagram(
      6,
      'Sòng',
      'Conflict',
      'Dispute, Caution, Compromise',
      'Opposition is present. Seek a fair middle way; pushing a quarrel to the end brings misfortune.',
    ),
    Hexagram(
      7,
      'Shī',
      'The Army',
      'Discipline, Organisation, Leadership',
      'Collective effort needs order and a trustworthy leader. Be disciplined and clear about your purpose.',
    ),
    Hexagram(
      8,
      'Bǐ',
      'Holding Together',
      'Union, Alliance, Belonging',
      'Unite with people who share your values. Join wholeheartedly, and do not wait too long to commit.',
    ),
    Hexagram(
      9,
      'Xiǎo Chù',
      'Small Taming',
      'Restraint, Gentle Influence, Detail',
      'Big moves are blocked for now. Use gentle persuasion and attend to small things; the clouds gather before rain.',
    ),
    Hexagram(
      10,
      'Lǚ',
      'Treading',
      'Conduct, Care, Courtesy',
      'You are walking near something powerful. Good manners and careful steps keep you safe and earn respect.',
    ),
    Hexagram(
      11,
      'Tài',
      'Peace',
      'Harmony, Flow, Prosperity',
      'Heaven and earth are in communion. This is a time of flourishing; share your good fortune and keep it balanced.',
    ),
    Hexagram(
      12,
      'Pǐ',
      'Standstill',
      'Stagnation, Withdrawal, Integrity',
      'Communication has stalled. Stay true to your principles, keep a low profile, and wait for the season to turn.',
    ),
    Hexagram(
      13,
      'Tóng Rén',
      'Fellowship',
      'Community, Shared Goals, Openness',
      'Join with others openly and for the common good. Shared vision carries you across great waters.',
    ),
    Hexagram(
      14,
      'Dà Yǒu',
      'Great Possession',
      'Abundance, Generosity, Clarity',
      'Great abundance is yours. Hold it with humility and use it to bring out the good in others.',
    ),
    Hexagram(
      15,
      'Qiān',
      'Modesty',
      'Humility, Balance, Quiet Strength',
      'Modesty brings success. Level out excess, give where it is lacking, and let your actions speak.',
    ),
    Hexagram(
      16,
      'Yù',
      'Enthusiasm',
      'Inspiration, Joy, Momentum',
      'Enthusiasm moves people. Rally support with music, vision and joy, and prepare well for what follows.',
    ),
    Hexagram(
      17,
      'Suí',
      'Following',
      'Adaptation, Trust, Flow',
      'To lead well, first learn to follow. Adapt to the time and rest when the day is done.',
    ),
    Hexagram(
      18,
      'Gǔ',
      'Work on the Decayed',
      'Repair, Renewal, Responsibility',
      'Something has been neglected. Look at its causes, then put in steady effort to restore it.',
    ),
    Hexagram(
      19,
      'Lín',
      'Approach',
      'Growth, Opportunity, Care',
      'Good energy is approaching. Make the most of this rising time, but remember that every season changes.',
    ),
    Hexagram(
      20,
      'Guān',
      'Contemplation',
      'Observation, Perspective, Example',
      'Step back and observe. A wide view reveals what matters, and your sincerity quietly influences others.',
    ),
    Hexagram(
      21,
      'Shì Hé',
      'Biting Through',
      'Decision, Justice, Clarity',
      'An obstacle stands between you and harmony. Bite through it with clear, fair and decisive action.',
    ),
    Hexagram(
      22,
      'Bì',
      'Grace',
      'Beauty, Form, Elegance',
      'Beauty and form add grace to life. Enjoy them, but let substance guide the important decisions.',
    ),
    Hexagram(
      23,
      'Bō',
      'Splitting Apart',
      'Decline, Letting Go, Patience',
      'Structures are crumbling. Do not resist; stay grounded, protect what is essential, and wait.',
    ),
    Hexagram(
      24,
      'Fù',
      'Return',
      'Renewal, Turning Point, Recovery',
      'After darkness, the light returns. Let new energy grow naturally; rest and rebuild step by step.',
    ),
    Hexagram(
      25,
      'Wú Wàng',
      'Innocence',
      'Sincerity, Spontaneity, Truth',
      'Act from a clear heart without hidden motives. Natural and honest action meets with success.',
    ),
    Hexagram(
      26,
      'Dà Chù',
      'Great Taming',
      'Restraint, Accumulation, Strength',
      'Hold your power and gather your strength. Learning from the past prepares you for a great undertaking.',
    ),
    Hexagram(
      27,
      'Yí',
      'Nourishment',
      'Care, Health, Mindful Words',
      'Pay attention to what you feed your body, mind and others. Be careful with words and moderate with food.',
    ),
    Hexagram(
      28,
      'Dà Guò',
      'Great Exceeding',
      'Pressure, Crisis, Bold Action',
      'The load is too heavy for the beam. Act decisively but gently, and do not be afraid to stand alone.',
    ),
    Hexagram(
      29,
      'Kǎn',
      'The Abysmal Water',
      'Danger, Flow, Sincerity',
      'Danger repeats itself. Like water, keep flowing and stay true to your heart; this carries you through.',
    ),
    Hexagram(
      30,
      'Lí',
      'The Clinging Fire',
      'Clarity, Illumination, Dependence',
      'Fire needs something to cling to. Attach yourself to what is right, and your light will shine far.',
    ),
    Hexagram(
      31,
      'Xián',
      'Influence',
      'Attraction, Courtship, Receptivity',
      'Mutual attraction is at work. Stay open and humble and let influence move freely both ways.',
    ),
    Hexagram(
      32,
      'Héng',
      'Duration',
      'Commitment, Consistency, Endurance',
      'Lasting success comes from staying constant in your direction while adapting to the times.',
    ),
    Hexagram(
      33,
      'Dùn',
      'Retreat',
      'Withdrawal, Timing, Self-Preservation',
      'Pulling back is wise now. Retreat with dignity, conserve your strength and keep your distance from pettiness.',
    ),
    Hexagram(
      34,
      'Dà Zhuàng',
      'Great Power',
      'Strength, Momentum, Restraint',
      'Your power is great. Use it only for what is right; real strength does not need to show off.',
    ),
    Hexagram(
      35,
      'Jìn',
      'Progress',
      'Advancement, Recognition, Light',
      'Like the sun rising, you advance easily. Let your good qualities shine and progress will follow.',
    ),
    Hexagram(
      36,
      'Míng Yí',
      'Darkening of the Light',
      'Adversity, Discretion, Inner Light',
      'Hard times call for a low profile. Keep your inner light burning while being outwardly cautious.',
    ),
    Hexagram(
      37,
      'Jiā Rén',
      'The Family',
      'Home, Roles, Loyalty',
      'Strength begins at home. Clear roles, kind words and consistent actions keep the household in harmony.',
    ),
    Hexagram(
      38,
      'Kuí',
      'Opposition',
      'Difference, Perspective, Small Steps',
      'Opposites pull apart. Small matters can still succeed; look for common ground amid differences.',
    ),
    Hexagram(
      39,
      'Jiǎn',
      'Obstruction',
      'Obstacle, Reflection, Help',
      'An obstacle blocks the way. Turn inward, seek helpers, and find the path around rather than through.',
    ),
    Hexagram(
      40,
      'Xiè',
      'Deliverance',
      'Release, Relief, Forgiveness',
      'Tension is releasing. Forgive, clear up what remains quickly, and return to normal life.',
    ),
    Hexagram(
      41,
      'Sǔn',
      'Decrease',
      'Simplicity, Sacrifice, Sincerity',
      'Less can be more. Simplify, cut excess and give sincerely; what decreases now builds future gain.',
    ),
    Hexagram(
      42,
      'Yì',
      'Increase',
      'Benefit, Growth, Generosity',
      'A time of increase. Use it to help others and make bold improvements while the wind is favourable.',
    ),
    Hexagram(
      43,
      'Guài',
      'Breakthrough',
      'Resolution, Truth, Determination',
      'A breakthrough is near. Speak the truth openly and resolve the matter firmly but without violence.',
    ),
    Hexagram(
      44,
      'Gòu',
      'Coming to Meet',
      'Encounter, Temptation, Awareness',
      'An unexpected influence appears. Welcome contact, but be aware of what you allow to take root.',
    ),
    Hexagram(
      45,
      'Cuì',
      'Gathering Together',
      'Community, Celebration, Purpose',
      'People are gathering. A shared purpose and good leadership turn a crowd into a community.',
    ),
    Hexagram(
      46,
      'Shēng',
      'Pushing Upward',
      'Progress, Growth, Positive Change',
      'This is a time of growth and steady progress. Your efforts are aligning with the right energy. Stay consistent and keep moving forward.',
    ),
    Hexagram(
      47,
      'Kùn',
      'Oppression',
      'Exhaustion, Constraint, Resilience',
      'Resources feel drained. Keep your spirit and trust yourself even when words are not believed.',
    ),
    Hexagram(
      48,
      'Jǐng',
      'The Well',
      'Source, Nourishment, Depth',
      'The well serves everyone. Return to your deep source, keep it clean, and draw from it for others.',
    ),
    Hexagram(
      49,
      'Gé',
      'Revolution',
      'Change, Transformation, Timing',
      'Fundamental change is due. Prepare well, act at the right moment, and people will follow.',
    ),
    Hexagram(
      50,
      'Dǐng',
      'The Cauldron',
      'Transformation, Culture, Nourishment',
      'The cauldron transforms raw ingredients into nourishment. Refine your talents and offer them to others.',
    ),
    Hexagram(
      51,
      'Zhèn',
      'The Arousing Thunder',
      'Shock, Awakening, Composure',
      'A sudden shock awakens you. Stay composed and it becomes a source of growth rather than fear.',
    ),
    Hexagram(
      52,
      'Gèn',
      'Keeping Still',
      'Stillness, Meditation, Boundaries',
      'Be still like a mountain. Quiet your thoughts, rest where you are, and act only when it is time.',
    ),
    Hexagram(
      53,
      'Jiàn',
      'Development',
      'Gradual Progress, Patience, Steadiness',
      'Like a tree on a mountain, growth is slow but sure. Proceed step by step; there are no shortcuts.',
    ),
    Hexagram(
      54,
      'Guī Mèi',
      'The Marrying Maiden',
      'Roles, Propriety, Long View',
      'You may be in a subordinate position. Act with tact and keep your eye on the lasting outcome.',
    ),
    Hexagram(
      55,
      'Fēng',
      'Abundance',
      'Fullness, Peak, Generosity',
      'You are at a peak of abundance. Shine like the midday sun and enjoy it without fearing the decline.',
    ),
    Hexagram(
      56,
      'Lǚ',
      'The Wanderer',
      'Travel, Transition, Discretion',
      'You are a traveller in unfamiliar territory. Be modest, careful and courteous, and do not linger.',
    ),
    Hexagram(
      57,
      'Xùn',
      'The Gentle Wind',
      'Gentleness, Penetration, Persistence',
      'Like the wind, gentle and persistent influence reaches everywhere. Have a clear goal and keep at it.',
    ),
    Hexagram(
      58,
      'Duì',
      'The Joyous Lake',
      'Joy, Sharing, Openness',
      'True joy is shared. Conversation, friendship and learning together bring lasting happiness.',
    ),
    Hexagram(
      59,
      'Huàn',
      'Dispersion',
      'Dissolving, Release, Reunion',
      'Rigid barriers are dissolving. Let go of selfishness and reunite around something greater.',
    ),
    Hexagram(
      60,
      'Jié',
      'Limitation',
      'Boundaries, Moderation, Structure',
      'Healthy limits give life shape. Set clear boundaries, but do not make them so strict they become bitter.',
    ),
    Hexagram(
      61,
      'Zhōng Fú',
      'Inner Truth',
      'Sincerity, Trust, Understanding',
      'Sincerity reaches even the hardest hearts. Understand others from the inside, without prejudice.',
    ),
    Hexagram(
      62,
      'Xiǎo Guò',
      'Small Exceeding',
      'Detail, Modesty, Caution',
      'Small things succeed now; big ventures do not. Be careful, modest and attentive to detail.',
    ),
    Hexagram(
      63,
      'Jì Jì',
      'After Completion',
      'Completion, Order, Vigilance',
      'Everything is in place. Stay alert, because order tends to drift back toward disorder.',
    ),
    Hexagram(
      64,
      'Wèi Jì',
      'Before Completion',
      'Transition, Hope, Care',
      'You are close to the goal but not there yet. Proceed carefully and the crossing will succeed.',
    ),
  ];
}
