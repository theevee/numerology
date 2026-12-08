import 'iching_service.dart';

/// Reading guidance built from the structure of a cast: each line's place in
/// the hexagram, whether it is changing, and how it relates to the others.
/// All text is fixed English so it can be translated as whole sentences.
class LinePlace {
  final String title;
  final String meaning;
  const LinePlace(this.title, this.meaning);
}

class LineReading {
  /// 1-based, counted from the bottom.
  final int position;
  final int value;
  const LineReading(this.position, this.value);

  bool get isYang => value == 7 || value == 9;
  bool get isChanging => value == 6 || value == 9;

  LinePlace get place => IChingReading.places[position - 1];

  String get kind => switch (value) {
    9 => 'Old yang · changing to yin',
    6 => 'Old yin · changing to yang',
    7 => 'Young yang · stable',
    _ => 'Young yin · stable',
  };

  /// What the change itself asks of you.
  String get change => value == 9
      ? 'Strong yang has reached its peak and is turning to yin. '
            'Ease off here: soften, listen and let go of force.'
      : 'Yielding yin has reached its limit and is turning to yang. '
            'The waiting here is over: it is time to act.';

  /// Odd places suit yang, even places suit yin.
  bool get inPlace => isYang == position.isOdd;

  String get placeNote => inPlace
      ? 'The line sits in its proper place, so this change comes naturally.'
      : 'The line is out of its proper place, so this part of the situation '
            'feels strained until it shifts.';
}

class IChingReading {
  final IChingCast cast;
  const IChingReading(this.cast);

  static const places = [
    LinePlace(
      'Beginning',
      'The first stirrings. The matter is just starting, and small, careful '
          'steps count the most.',
    ),
    LinePlace(
      'Inner Centre',
      'Your inner position. Things go well when you stay modest, steady and '
          'true to yourself.',
    ),
    LinePlace(
      'Threshold',
      'The edge between inner and outer. A time of risk and choices, so '
          'avoid overreaching.',
    ),
    LinePlace(
      'Approach',
      'Close to the centre of influence. Move carefully and work with those '
          'in charge.',
    ),
    LinePlace(
      'Ruling Place',
      'The place of leadership. Act with fairness, and your influence is at '
          'its strongest.',
    ),
    LinePlace(
      'Culmination',
      'The end of the matter. Do not push further; know when to stop or '
          'step back.',
    ),
  ];

  List<LineReading> get lines => [
    for (int i = 0; i < 6; i++) LineReading(i + 1, cast.lines[i]),
  ];

  List<LineReading> get changing => [
    for (final l in lines)
      if (l.isChanging) l,
  ];

  /// Whether the partner line (1↔4, 2↔5, 3↔6) answers this one.
  bool answered(LineReading l) {
    final partner = l.position > 3 ? l.position - 3 : l.position + 3;
    return lines[partner - 1].isYang != l.isYang;
  }

  String partnerNote(LineReading l) => answered(l)
      ? 'Its partner line answers it, so you will find support here.'
      : 'Its partner line does not answer it, so rely on your own '
            'steadiness here.';

  /// The changing line to read first, if the traditional rules name one:
  /// the only changing line, or the upper of two.
  LineReading? get mainLine {
    final c = changing;
    if (c.length == 1 || c.length == 2) return c.last;
    return null;
  }

  /// Which text carries the answer, by the number of changing lines.
  String get focus => switch (changing.length) {
    0 =>
      'No lines are changing, so the answer lies in the hexagram\'s main '
          'message.',
    1 =>
      'One line is changing. It is the heart of the answer, so read it first.',
    2 =>
      'Two lines are changing. Tradition reads the upper one as the main '
          'answer, with the lower as background.',
    3 =>
      'Three lines are changing. The present and the outcome carry equal '
          'weight, so read both hexagrams together.',
    4 =>
      'Four lines are changing. The answer leans toward where things are '
          'heading, so read the outcome first.',
    5 =>
      'Five lines are changing. Almost everything is in motion, so the '
          'outcome hexagram is the main answer.',
    _ =>
      'All six lines are changing. The situation is turning into its '
          'opposite, so the outcome hexagram is the answer.',
  };

  /// True when the outcome hexagram, not the present one, leads the answer.
  bool get outcomeLeads => changing.length >= 4;

  /// The hexagram formed by lines 2–4 (lower) and 3–5 (upper).
  Hexagram get nuclear {
    final y = cast.primaryYang;
    return IChingService.hexagramFor([y[1], y[2], y[3], y[2], y[3], y[4]]);
  }

  static const _trigramNature = {
    'Heaven': 'Strength · Metal',
    'Lake': 'Joy · Metal',
    'Fire': 'Clarity · Fire',
    'Thunder': 'Movement · Wood',
    'Wind': 'Gentle influence · Wood',
    'Water': 'Danger and depth · Water',
    'Mountain': 'Stillness · Earth',
    'Earth': 'Yielding · Earth',
  };

  static String natureOf(Trigram t) => _trigramNature[t.image] ?? '';
}
