import '../constants/numerology_interpretations.dart';
import '../models/numerology_models.dart';

class NumerologyCalculator {
  static const Map<String, int> _pythagoreanMap = {
    'A': 1,
    'J': 1,
    'S': 1,
    'B': 2,
    'K': 2,
    'T': 2,
    'C': 3,
    'L': 3,
    'U': 3,
    'D': 4,
    'M': 4,
    'V': 4,
    'E': 5,
    'N': 5,
    'W': 5,
    'F': 6,
    'O': 6,
    'X': 6,
    'G': 7,
    'P': 7,
    'Y': 7,
    'H': 8,
    'Q': 8,
    'Z': 8,
    'I': 9,
    'R': 9,
  };

  static const Set<String> _vowels = {'A', 'E', 'I', 'O', 'U', 'Y'};

  static final Map<String, String> _accentMap = {
    'À': 'A',
    'Á': 'A',
    'Â': 'A',
    'Ã': 'A',
    'Ä': 'A',
    'Å': 'A',
    'Ā': 'A',
    'Ă': 'A',
    'Ą': 'A',
    'È': 'E',
    'É': 'E',
    'Ê': 'E',
    'Ë': 'E',
    'Ē': 'E',
    'Ė': 'E',
    'Ę': 'E',
    'Ì': 'I',
    'Í': 'I',
    'Î': 'I',
    'Ï': 'I',
    'Ī': 'I',
    'Į': 'I',
    'Ò': 'O',
    'Ó': 'O',
    'Ô': 'O',
    'Õ': 'O',
    'Ö': 'O',
    'Ø': 'O',
    'Ō': 'O',
    'Ơ': 'O',
    'Ù': 'U',
    'Ú': 'U',
    'Û': 'U',
    'Ü': 'U',
    'Ū': 'U',
    'Ư': 'U',
    'Ý': 'Y',
    'Ÿ': 'Y',
    'Ñ': 'N',
    'Ç': 'C',
    'Ć': 'C',
    'Đ': 'D',
  };

  /// Normalizes string by removing accents/diacritics and converting to uppercase
  static String normalizeString(String input) {
    var result = input.toUpperCase().trim();
    _accentMap.forEach((accented, plain) {
      result = result.replaceAll(accented, plain);
    });
    // Remove all characters except A-Z
    return result.replaceAll(RegExp(r'[^A-Z]'), '');
  }

  /// Reduces a number by repeatedly summing its digits until it is a single digit
  /// or a Master Number (11, 22, 33) if preserveMasterNumbers is true.
  static int reduceNumber(int n, {bool preserveMasterNumbers = true}) {
    if (n <= 0) return 0;
    while (n > 9) {
      if (preserveMasterNumbers && (n == 11 || n == 22 || n == 33)) {
        return n;
      }
      int sum = 0;
      int temp = n;
      while (temp > 0) {
        sum += temp % 10;
        temp ~/= 10;
      }
      n = sum;
    }
    return n;
  }

  /// Sums digits of an integer once
  static int sumDigits(int n) {
    int sum = 0;
    int temp = n.abs();
    while (temp > 0) {
      sum += temp % 10;
      temp ~/= 10;
    }
    return sum;
  }

  /// Shows each digit addition while reducing [n], keeping 11, 22 and 33,
  /// e.g. 37 → "37 → 3+7 = 10 → 1+0 = 1".
  static String reduceTrail(int n) {
    final b = StringBuffer('$n');
    while (n > 9 && n != 11 && n != 22 && n != 33) {
      final digits = '$n'.split('').map(int.parse).toList();
      n = digits.fold(0, (a, d) => a + d);
      b.write(' → ${digits.join('+')} = $n');
    }
    return b.toString();
  }

  /// Calculates the Life Path Number by adding every digit of the birth
  /// date (DD MM YYYY), then reducing and keeping 11, 22 and 33.
  static LifePathResult calculateLifePath(DateTime birthDate) {
    final digits = [
      ...birthDate.day.toString().padLeft(2, '0').split(''),
      ...birthDate.month.toString().padLeft(2, '0').split(''),
      ...birthDate.year.toString().split(''),
    ].map(int.parse).toList();
    final total = digits.fold(0, (a, d) => a + d);

    return LifePathResult(
      number: reduceNumber(total, preserveMasterNumbers: true),
      calculationTrail: '${digits.join('+')} = ${reduceTrail(total)}',
      digitTotal: total,
    );
  }

  /// Calculates Expression / Destiny Number from full name
  static NameNumberResult calculateDestiny(String fullName) {
    final normalized = normalizeString(fullName);
    if (normalized.isEmpty) {
      return const NameNumberResult(
        number: 0,
        calculationTrail: 'No valid letters found',
        letterBreakdown: [],
      );
    }

    final breakdowns = <LetterBreakdown>[];
    int total = 0;
    final buffer = StringBuffer();

    for (int i = 0; i < normalized.length; i++) {
      final char = normalized[i];
      final val = _pythagoreanMap[char] ?? 0;
      final isVowel = _vowels.contains(char);
      breakdowns.add(
        LetterBreakdown(letter: char, value: val, isVowel: isVowel),
      );
      total += val;
      buffer.write('$char($val)');
      if (i < normalized.length - 1) buffer.write(' + ');
    }

    final reduced = reduceNumber(total, preserveMasterNumbers: true);
    final trail = '${buffer.toString()} = $total → $reduced';

    return NameNumberResult(
      number: reduced,
      calculationTrail: trail,
      letterBreakdown: breakdowns,
    );
  }

  static NameNumberResult calculateSoulUrge(String fullName) {
    final normalized = normalizeString(fullName);
    final breakdowns = <LetterBreakdown>[];
    int total = 0;
    final buffer = StringBuffer();

    for (int i = 0; i < normalized.length; i++) {
      final char = normalized[i];
      if (_vowels.contains(char)) {
        final val = _pythagoreanMap[char] ?? 0;
        breakdowns.add(
          LetterBreakdown(letter: char, value: val, isVowel: true),
        );
        total += val;
        if (buffer.isNotEmpty) buffer.write(' + ');
        buffer.write('$char($val)');
      }
    }

    if (breakdowns.isEmpty) {
      return const NameNumberResult(
        number: 0,
        calculationTrail: 'No vowels in name',
        letterBreakdown: [],
      );
    }

    final reduced = reduceNumber(total, preserveMasterNumbers: true);
    final trail = '${buffer.toString()} = $total → $reduced';

    return NameNumberResult(
      number: reduced,
      calculationTrail: trail,
      letterBreakdown: breakdowns,
    );
  }

  /// Calculates Personality Number (Consonants only)
  static NameNumberResult calculatePersonality(String fullName) {
    final normalized = normalizeString(fullName);
    final breakdowns = <LetterBreakdown>[];
    int total = 0;
    final buffer = StringBuffer();

    for (int i = 0; i < normalized.length; i++) {
      final char = normalized[i];
      if (!_vowels.contains(char)) {
        final val = _pythagoreanMap[char] ?? 0;
        breakdowns.add(
          LetterBreakdown(letter: char, value: val, isVowel: false),
        );
        total += val;
        if (buffer.isNotEmpty) buffer.write(' + ');
        buffer.write('$char($val)');
      }
    }

    if (breakdowns.isEmpty) {
      return const NameNumberResult(
        number: 0,
        calculationTrail: 'No consonants in name',
        letterBreakdown: [],
      );
    }

    final reduced = reduceNumber(total, preserveMasterNumbers: true);
    final trail = '${buffer.toString()} = $total → $reduced';

    return NameNumberResult(
      number: reduced,
      calculationTrail: trail,
      letterBreakdown: breakdowns,
    );
  }

  /// Calculates Birthday Number (1-31, preserved 11 & 22)
  static int calculateBirthdayNumber(int day) {
    if (day == 11 || day == 22) return day;
    return reduceNumber(day, preserveMasterNumbers: true);
  }

  /// Calculates Attitude / Sun Number (Month + Day)
  static int calculateAttitudeNumber(int day, int month) {
    return reduceNumber(day + month, preserveMasterNumbers: false);
  }

  /// Calculates Maturity / Realization Number (Life Path + Destiny)
  static int calculateMaturityNumber(int lifePath, int destiny) {
    return reduceNumber(lifePath + destiny, preserveMasterNumbers: true);
  }

  /// Calculates Personal Year for a specific target year
  static int calculatePersonalYear(int day, int month, int targetYear) {
    final reducedDay = reduceNumber(day, preserveMasterNumbers: false);
    final reducedMonth = reduceNumber(month, preserveMasterNumbers: false);
    final reducedYear = reduceNumber(targetYear, preserveMasterNumbers: false);
    return reduceNumber(
      reducedDay + reducedMonth + reducedYear,
      preserveMasterNumbers: false,
    );
  }

  /// Calculates Personal Month
  static int calculatePersonalMonth(int personalYear, int targetMonth) {
    return reduceNumber(
      personalYear + targetMonth,
      preserveMasterNumbers: false,
    );
  }

  /// Calculates Personal Day
  static int calculatePersonalDay(int personalMonth, int targetDay) {
    return reduceNumber(
      personalMonth + targetDay,
      preserveMasterNumbers: false,
    );
  }

  /// Generates the Pythagorean 3x3 Grid and tests for all Arrows of Individuality
  static PythagoreanGridData calculatePythagoreanGrid(DateTime birthDate) {
    final counts = <int, int>{for (int i = 1; i <= 9; i++) i: 0};

    void tally(int val) {
      final s = val.toString();
      for (int i = 0; i < s.length; i++) {
        final d = int.tryParse(s[i]);
        if (d != null && d >= 1 && d <= 9) {
          counts[d] = (counts[d] ?? 0) + 1;
        }
      }
    }

    tally(birthDate.day);
    tally(birthDate.month);
    tally(birthDate.year);

    final strengths = <ArrowOfIndividuality>[];
    final challenges = <ArrowOfIndividuality>[];

    void checkArrow(
      List<int> digits,
      String strengthName,
      String strengthDesc,
      String challengeName,
      String challengeDesc,
    ) {
      final allPresent = digits.every((d) => (counts[d] ?? 0) > 0);
      final allMissing = digits.every((d) => (counts[d] ?? 0) == 0);

      if (allPresent) {
        strengths.add(
          ArrowOfIndividuality(
            name: strengthName,
            description: strengthDesc,
            numbers: digits,
            isPresent: true,
            isStrength: true,
          ),
        );
      } else if (allMissing) {
        challenges.add(
          ArrowOfIndividuality(
            name: challengeName,
            description: challengeDesc,
            numbers: digits,
            isPresent: true,
            isStrength: false,
          ),
        );
      }
    }

    // Rows
    checkArrow(
      [1, 2, 3],
      'Arrow of Planning',
      'Orderly, analytical mindset, and strategic execution ability.',
      'Arrow of Disorder',
      'Prone to lack of organization or difficulty following through with long-term plans.',
    );
    checkArrow(
      [4, 5, 6],
      'Arrow of Willpower',
      'High inner persistence, emotional courage, and strong resolve.',
      'Arrow of Frustration',
      'Expects too much from others, leading to moments of discouragement or anger.',
    );
    checkArrow(
      [7, 8, 9],
      'Arrow of Activity',
      'Dynamic energy, physical expression, and eagerness to take direct action.',
      'Arrow of Hesitation',
      'Tends to overthink, doubt oneself, or hesitate before jumping into action.',
    );

    // Columns
    checkArrow(
      [1, 4, 7],
      'Arrow of Practicality',
      'Grounded, hands-on, realistic, and skilled with tangible matter.',
      'Arrow of Disorganization',
      'May drift in abstract ideas without grounding them in practical reality.',
    );
    checkArrow(
      [2, 5, 8],
      'Arrow of Emotional Balance',
      'Empathetic, deep emotional intelligence, and artistic sensitivity.',
      'Arrow of Hypersensitivity',
      'Vulnerable to emotional turbulence, mood shifts, and easily wounded feelings.',
    );
    checkArrow(
      [3, 6, 9],
      'Arrow of Intellect',
      'Sharp intellect, vivid imagination, and superior memory capacity.',
      'Arrow of Poor Memory',
      'Prone to mental fatigue, forgetfulness, or creative burnout.',
    );

    // Diagonals
    checkArrow(
      [1, 5, 9],
      'Arrow of Determination',
      'Unyielding perseverance, stubborn grit, and refusal to surrender.',
      'Arrow of Procrastination',
      'Struggles with inertia, indecision, or putting off crucial life steps.',
    );
    checkArrow(
      [3, 5, 7],
      'Arrow of Spirituality / Compassion',
      'Deep philosophical insight, mystical intuition, and profound serenity.',
      'Arrow of Skepticism',
      'Requires hard proof for everything, prone to cynicism or mistrust.',
    );

    return PythagoreanGridData(
      digitCounts: counts,
      strengthArrows: strengths,
      challengeArrows: challenges,
    );
  }

  static const _debtInfo = {
    13: (
      title: 'Karmic Debt 13/4: Discipline & Perseverance',
      lesson:
          'Calls for overcoming shortcuts and laziness. Success comes through consistent hard work, focused discipline, and building solid foundations.',
    ),
    14: (
      title: 'Karmic Debt 14/5: Freedom & Moderation',
      lesson:
          'Requires learning healthy boundaries, emotional moderation, and avoiding reckless sensory escapism or erratic changes.',
    ),
    16: (
      title: 'Karmic Debt 16/7: Spiritual Awakening & Ego Release',
      lesson:
          'Forces the dismantling of superficial ego and illusion, leading to profound spiritual rebirth, humility, and deeper truth.',
    ),
    19: (
      title: 'Karmic Debt 19/1: Independence & Compassion',
      lesson:
          'Teaches mutual interdependence and humility; learning to accept support from others rather than demanding solitary control.',
    ),
  };

  /// Every value passed through while reducing [total] to a single digit,
  /// e.g. 49 → [49, 13, 4].
  static List<int> reductionChain(int total) {
    final chain = <int>[total];
    var n = total;
    while (n > 9) {
      n = sumDigits(n);
      chain.add(n);
    }
    return chain;
  }

  /// The karmic debt number (13, 14, 16, 19) hidden in [total]'s reduction,
  /// or null.
  static int? debtIn(int total) {
    for (final n in reductionChain(total)) {
      if (_debtInfo.containsKey(n)) return n;
    }
    return null;
  }

  static int _nameTotal(NameNumberResult r) =>
      r.letterBreakdown.fold(0, (sum, l) => sum + l.value);

  static KarmicDebt? _debtFor(int total, String label) {
    final n = debtIn(total);
    if (n == null) return null;
    final info = _debtInfo[n]!;
    final reduced = reduceNumber(n, preserveMasterNumbers: false);
    final chain = reductionChain(total).join(' → ');
    return KarmicDebt(
      number: n,
      title: info.title,
      lesson: info.lesson,
      source: total == n ? '$label $n/$reduced' : '$label $chain',
    );
  }

  /// Karmic debts in the name numbers: Destiny (all letters), Soul Urge
  /// (vowels) and Personality (consonants).
  static List<KarmicDebt> detectNameKarmicDebts(String fullName) {
    return [
      _debtFor(_nameTotal(calculateDestiny(fullName)), 'Destiny'),
      _debtFor(_nameTotal(calculateSoulUrge(fullName)), 'Soul Urge'),
      _debtFor(_nameTotal(calculatePersonality(fullName)), 'Personality'),
    ].whereType<KarmicDebt>().toList();
  }

  /// Detects Karmic Debts in the birth day, Life Path and the name numbers.
  static List<KarmicDebt> detectKarmicDebts(
    DateTime birthDate,
    String fullName,
    LifePathResult lifePath,
  ) {
    final day = birthDate.day;
    final lpTotal = lifePath.digitTotal;
    return [
      if (_debtInfo.containsKey(day))
        KarmicDebt(
          number: day,
          title: _debtInfo[day]!.title,
          lesson: _debtInfo[day]!.lesson,
          source: 'Born on Day $day',
        ),
      ?_debtFor(lpTotal, 'Life Path'),
      ...detectNameKarmicDebts(fullName),
    ];
  }

  /// Finds missing numbers from 1 to 9 in the letters of the full name
  static List<int> detectKarmicLessons(String fullName) {
    final normalized = normalizeString(fullName);
    final presentNumbers = <int>{};

    for (int i = 0; i < normalized.length; i++) {
      final val = _pythagoreanMap[normalized[i]];
      if (val != null) {
        presentNumbers.add(val);
      }
    }

    final missing = <int>[];
    for (int i = 1; i <= 9; i++) {
      if (!presentNumbers.contains(i)) {
        missing.add(i);
      }
    }
    return missing;
  }

  /// Generates the complete numerology report for a person
  static FullNumerologyReport generateReport(
    NumerologyProfile profile, {
    DateTime? referenceDate,
  }) {
    final now = referenceDate ?? DateTime.now();

    final lifePath = calculateLifePath(profile.birthDate);
    final destiny = calculateDestiny(profile.fullName);
    final soulUrge = calculateSoulUrge(profile.fullName);
    final personality = calculatePersonality(profile.fullName);
    final birthdayNumber = calculateBirthdayNumber(profile.birthDate.day);
    final attitudeNumber = calculateAttitudeNumber(
      profile.birthDate.day,
      profile.birthDate.month,
    );
    final maturityNumber = calculateMaturityNumber(
      lifePath.number,
      destiny.number,
    );

    final personalYear = calculatePersonalYear(
      profile.birthDate.day,
      profile.birthDate.month,
      now.year,
    );
    final personalMonth = calculatePersonalMonth(personalYear, now.month);
    final personalDay = calculatePersonalDay(personalMonth, now.day);

    final gridData = calculatePythagoreanGrid(profile.birthDate);
    final karmicDebts = detectKarmicDebts(
      profile.birthDate,
      profile.fullName,
      lifePath,
    );
    final karmicLessons = detectKarmicLessons(profile.fullName);
    final businessSuggestions = suggestBusinessNumbers(
      lifePath: lifePath.number,
      destiny: destiny.number,
      soulUrge: soulUrge.number,
    );

    return FullNumerologyReport(
      profile: profile,
      lifePath: lifePath,
      destiny: destiny,
      soulUrge: soulUrge,
      personality: personality,
      birthdayNumber: birthdayNumber,
      attitudeNumber: attitudeNumber,
      maturityNumber: maturityNumber,
      personalYear: personalYear,
      personalMonth: personalMonth,
      personalDay: personalDay,
      businessSuggestions: businessSuggestions,
      gridData: gridData,
      karmicDebts: karmicDebts,
      karmicLessons: karmicLessons,
    );
  }

  // Compatibility matrix based on Pythagorean natural harmony triplicities:
  // Mind/Intellect: 1, 5, 7
  // Creation/Diplomacy: 2, 4, 8
  // Creative/Spiritual: 3, 6, 9
  static final Map<String, (CompatibilityLevel, int, String, String, String)>
  _harmonyMatrix = {
    '1-1': (
      CompatibilityLevel.harmonious,
      88,
      'Strong, driven, and ambitious connection.',
      'Both share fierce independence. Watch out for clashes of ego or competitive rivalry.',
      'Practice active listening and celebrate each other’s victories.',
    ),
    '1-2': (
      CompatibilityLevel.soulmate,
      94,
      'Classic leader and diplomat union.',
      '1 brings boldness and drive; 2 brings empathy, intuition, and warmth.',
      '1 must be gentle and respectful of 2’s emotional feelings.',
    ),
    '1-3': (
      CompatibilityLevel.harmonious,
      86,
      'Exciting, vibrant spark of initiative and creativity.',
      '1 turns 3’s brilliant ideas into concrete achievements.',
      'Ensure practical daily chores do not get ignored.',
    ),
    '1-4': (
      CompatibilityLevel.challenging,
      62,
      'Dynamic between swift action and cautious structure.',
      '1 likes to rush forward; 4 prefers careful planning and steady rules.',
      'Patience is needed: value 4’s stability and 1’s pioneering vision.',
    ),
    '1-5': (
      CompatibilityLevel.soulmate,
      92,
      'Magnetic synergy of adventure, freedom, and bold courage.',
      'Both love breakthroughs, travel, and personal growth.',
      'Ensure mutual commitment remains anchor during turbulent times.',
    ),
    '1-6': (
      CompatibilityLevel.complementary,
      76,
      'Protective and supportive partnership.',
      '6 nurtures and creates a cozy haven; 1 provides strength and direction.',
      '6 must avoid hovering or controlling 1’s independent pursuits.',
    ),
    '1-7': (
      CompatibilityLevel.harmonious,
      84,
      'Fascinating blend of action and deep contemplation.',
      '1 is worldly and proactive; 7 is introspective and philosophical.',
      'Respect each other’s need for solitary focus and different speeds.',
    ),
    '1-8': (
      CompatibilityLevel.challenging,
      65,
      'Powerhouse union of titans.',
      'Both are ambitious powerhouses with immense executive capabilities.',
      'Avoid power struggles. Clear division of responsibilities is vital.',
    ),
    '1-9': (
      CompatibilityLevel.complementary,
      78,
      'Pioneer meets Universal Visionary.',
      '1 brings individual focus; 9 brings global compassion.',
      'Bridge the gap between personal ambition and altruistic giving.',
    ),

    '2-2': (
      CompatibilityLevel.soulmate,
      91,
      'Deeply tender, empathetic, and telepathic bond.',
      'Intuitive understanding, gentle care, and romantic sweetness.',
      'Guard against over-sensitivity or bottling up unexpressed resentment.',
    ),
    '2-3': (
      CompatibilityLevel.harmonious,
      87,
      'Delightful chemistry of playfulness and affection.',
      '3 brings humor and cheer; 2 brings understanding and grounding.',
      'Keep financial and logistical realities in check.',
    ),
    '2-4': (
      CompatibilityLevel.soulmate,
      95,
      'Rock-solid foundation of security and devotion.',
      '4 provides unwavering loyalty and security; 2 fills the home with warmth.',
      'A deeply reliable, long-lasting, and serene union.',
    ),
    '2-5': (
      CompatibilityLevel.challenging,
      58,
      'Sensitive peace-seeker meets restless thrill-seeker.',
      '2 craves closeness and steady roots; 5 craves wild unpredictability.',
      'Requires conscious compromises on stability versus spontaneous freedom.',
    ),
    '2-6': (
      CompatibilityLevel.soulmate,
      98,
      'One of the most loving and domestic pairings in numerology.',
      'Shared reverence for family, home, devotion, and compassion.',
      'Watch for co-dependency; nurture individual hobbies.',
    ),
    '2-7': (
      CompatibilityLevel.complementary,
      74,
      'Intuition meets mystical intellect.',
      '2 understands the heart; 7 analyzes the spirit and mysteries.',
      '7 must remember to express verbal affection to reassure 2.',
    ),
    '2-8': (
      CompatibilityLevel.soulmate,
      96,
      'Ideal balance of heart and worldly success.',
      '8 is the master builder and provider; 2 is the diplomat and heart.',
      'Outstanding synergy in family, business, and life partnerships.',
    ),
    '2-9': (
      CompatibilityLevel.harmonious,
      82,
      'Compassionate and humanitarian harmony.',
      'Both possess gentle spirits and deep concern for welfare of others.',
      'Stay grounded in practical finances and everyday logistics.',
    ),

    '3-3': (
      CompatibilityLevel.harmonious,
      85,
      'Constant festival of laughter, storytelling, and creativity.',
      'Endless fun, artistic passion, and social vibrancy.',
      'Cultivate financial discipline and follow through with obligations.',
    ),
    '3-4': (
      CompatibilityLevel.challenging,
      60,
      'Free-spirited artist meets meticulous architect.',
      '3 thrives in spontaneous expression; 4 demands structure and routine.',
      'Combine 3’s imagination with 4’s ability to build lasting form.',
    ),
    '3-5': (
      CompatibilityLevel.soulmate,
      94,
      'Electric, charismatic, and endlessly entertaining duo.',
      'Both celebrate life, adventure, humor, and personal growth.',
      'Create steady financial safeguards so excitement stays joyful.',
    ),
    '3-6': (
      CompatibilityLevel.soulmate,
      93,
      'Harmonious fusion of creativity and warm nurturing.',
      '6 provides the comfortable stage; 3 shines brightly upon it.',
      'Outstanding match for raising a happy family and creative endeavors.',
    ),
    '3-7': (
      CompatibilityLevel.complementary,
      72,
      'The Extroverted Spark meets the Mystical Hermit.',
      '3 expresses openly; 7 dives into silent contemplation.',
      'Learn to appreciate each other’s differing communication rhythms.',
    ),
    '3-8': (
      CompatibilityLevel.harmonious,
      80,
      'Creative ingenuity backed by executive power.',
      '3 provides inspiration and publicity; 8 delivers execution and capital.',
      'Keep mutual appreciation high; don’t let 8 become overly critical.',
    ),
    '3-9': (
      CompatibilityLevel.soulmate,
      95,
      'Profound artistic and philosophical resonance.',
      'Both are expressive, generous, and dreamers of better worlds.',
      'Stay anchored in daily reality while dreaming big dreams.',
    ),

    '4-4': (
      CompatibilityLevel.harmonious,
      89,
      'Unshakeable fortress of reliability and dedication.',
      'Both are industrious, principled, and utterly trustworthy.',
      'Inject deliberate play, travel, and lightness into the routine.',
    ),
    '4-5': (
      CompatibilityLevel.challenging,
      55,
      'Anchor meets Whirlwind.',
      '4 values tradition and predictability; 5 craves total change.',
      'Celebrate differences: 4 grounds 5, while 5 helps 4 spread their wings.',
    ),
    '4-6': (
      CompatibilityLevel.soulmate,
      94,
      'Steadfast, affectionate, and family-centered bliss.',
      'Shared desire for security, comfortable home, and loyalty.',
      'Very high longevity and deep mutual respect.',
    ),
    '4-7': (
      CompatibilityLevel.harmonious,
      86,
      'Practical builder meets thorough researcher.',
      'Both respect facts, analytical rigor, and intellectual honesty.',
      'Take time to cultivate romance and express feelings outwardly.',
    ),
    '4-8': (
      CompatibilityLevel.soulmate,
      95,
      'Power couple built for monumental achievements.',
      '4 manages operations and structure; 8 leads vision and expansion.',
      'Remember to step away from work to enjoy intimacy and play.',
    ),
    '4-9': (
      CompatibilityLevel.challenging,
      63,
      'Pragmatic realist meets universal idealist.',
      '4 focuses on the immediate concrete facts; 9 focuses on cosmic ideals.',
      'Find shared projects where 9 conceives and 4 executes.',
    ),

    '5-5': (
      CompatibilityLevel.harmonious,
      87,
      'Whirlwind of adventures, discovery, and spontaneity.',
      'Endless curiosity, freedom, and sensory joy.',
      'Establish at least one shared anchor or financial rule.',
    ),
    '5-6': (
      CompatibilityLevel.challenging,
      64,
      'Free nomad meets devoted homebody.',
      '6 wants commitment and home base; 5 wants the open horizon.',
      'Allow 5 freedom while 5 reassures 6 of genuine loyalty.',
    ),
    '5-7': (
      CompatibilityLevel.soulmate,
      90,
      'Intellectual adventures and spiritual freedom.',
      '5 explores the physical world; 7 explores spiritual realms.',
      'Rich, captivating conversations that never grow boring.',
    ),
    '5-8': (
      CompatibilityLevel.harmonious,
      81,
      'Bold ambition paired with fearless adaptability.',
      '8 provides financial prowess; 5 provides versatility and flair.',
      'Be mindful of financial risks and overextension.',
    ),
    '5-9': (
      CompatibilityLevel.harmonious,
      86,
      'Progressive champions of human freedom.',
      'Both despise limitations and love broad intercultural horizons.',
      'Keep practical domestic details from slipping.',
    ),

    '6-6': (
      CompatibilityLevel.soulmate,
      92,
      'Enormous warmth, hospitality, and unconditional love.',
      'Devoted partners and parents, creating a peaceful sanctuary.',
      'Avoid mutual hovering or martyr complexes.',
    ),
    '6-7': (
      CompatibilityLevel.challenging,
      66,
      'Nurturing heart meets solitary seeker.',
      '6 seeks closeness; 7 requires quiet solitary space.',
      'Give 7 solitude without taking it as personal rejection.',
    ),
    '6-8': (
      CompatibilityLevel.soulmate,
      93,
      'Flourishing harmony of prosperity and home life.',
      '8 provides abundant security; 6 infuses comfort, style, and care.',
      'One of the most prosperous and joyful combinations.',
    ),
    '6-9': (
      CompatibilityLevel.soulmate,
      97,
      'Supreme union of love, empathy, and universal goodwill.',
      '6 loves the immediate circle; 9 loves humanity at large.',
      'Inspires everyone around them with kindness and generosity.',
    ),

    '7-7': (
      CompatibilityLevel.soulmate,
      91,
      'Sacred temple of quiet wisdom and intellectual intimacy.',
      'Deep respect for silence, study, nature, and spirituality.',
      'Ensure you step outside your inner sanctuary into the world.',
    ),
    '7-8': (
      CompatibilityLevel.challenging,
      67,
      'Mystic meets Mogul.',
      '7 pursues inner truth; 8 pursues outer mastery and wealth.',
      'Great when combined properly: inner insight guiding material power.',
    ),
    '7-9': (
      CompatibilityLevel.harmonious,
      88,
      'Philosophers walking the spiritual path together.',
      'Deep spiritual alignment, intuitive understanding, and depth.',
      'Ground ideas into tangible everyday reality.',
    ),

    '8-8': (
      CompatibilityLevel.harmonious,
      84,
      'Electrifying synergy of high power and grand ambitions.',
      'Mutual admiration of strength, prestige, and competence.',
      'Keep ego checks and resolve disagreements behind closed doors.',
    ),
    '8-9': (
      CompatibilityLevel.challenging,
      68,
      'Master of Material meets Master of Detachment.',
      '8 builds wealth; 9 shares it with the universe.',
      'Great potential when combined for philanthropy and legacy.',
    ),

    '9-9': (
      CompatibilityLevel.soulmate,
      93,
      'Universal visionaries walking in deep spiritual fellowship.',
      'Boundless generosity, artistic refinement, and compassion.',
      'Stay grounded in personal boundaries and daily routines.',
    ),
  };

  /// Default harmony used when a pair is somehow absent from the matrix.
  static const int _fallbackHarmony = 78;

  /// Normalizes Master Numbers onto the single-digit pairing grid: 11->2, 22->4, 33->6.
  static int toSingleDigitBase(int n) {
    if (n == 11) return 2;
    if (n == 22) return 4;
    if (n == 33) return 6;
    return n;
  }

  /// Harmony (0..100) between two single-digit numbers, from the Pythagorean grid.
  static int harmonyBetween(int a, int b) {
    final x = toSingleDigitBase(a);
    final y = toSingleDigitBase(b);
    final match = _harmonyMatrix['$x-$y'] ?? _harmonyMatrix['$y-$x'];
    return match?.$2 ?? _fallbackHarmony;
  }

  static BusinessFit _fitForScore(int score) {
    if (score >= 90) return BusinessFit.excellent;
    if (score >= 82) return BusinessFit.favorable;
    if (score >= 72) return BusinessFit.neutral;
    return BusinessFit.strained;
  }

  /// Ranks every candidate business number 1..9 by how well it supports this
  /// person, highest affinity first.
  ///
  /// The score blends the harmony between the candidate number and the
  /// person's Life Path (50%), Destiny (30%), and Soul Urge (20%) — the Life
  /// Path dominates because it governs how they actually operate day to day.
  /// Numbers that cannot be computed (e.g. a letterless name yields Destiny 0)
  /// are dropped and the remaining weights are renormalized.
  static List<BusinessNumberSuggestion> suggestBusinessNumbers({
    required int lifePath,
    required int destiny,
    required int soulUrge,
  }) {
    final inputs = <({String label, int number, double weight})>[
      (label: 'Life Path', number: toSingleDigitBase(lifePath), weight: 0.5),
      (label: 'Destiny', number: toSingleDigitBase(destiny), weight: 0.3),
      (label: 'Soul Urge', number: toSingleDigitBase(soulUrge), weight: 0.2),
    ];

    final usable = inputs.where((i) => i.number >= 1 && i.number <= 9).toList();
    final totalWeight = usable.fold<double>(0, (sum, i) => sum + i.weight);

    final suggestions = <BusinessNumberSuggestion>[];
    for (int candidate = 1; candidate <= 9; candidate++) {
      final factors = <BusinessAffinityFactor>[];
      double weightedScore = 0;

      for (final input in usable) {
        final harmony = harmonyBetween(input.number, candidate);
        final normalizedWeight = input.weight / totalWeight;
        weightedScore += harmony * normalizedWeight;
        factors.add(
          BusinessAffinityFactor(
            label: input.label,
            personalNumber: input.number,
            harmony: harmony,
            weight: normalizedWeight,
          ),
        );
      }

      final score = usable.isEmpty ? _fallbackHarmony : weightedScore.round();
      suggestions.add(
        BusinessNumberSuggestion(
          number: candidate,
          affinityScore: score,
          fit: _fitForScore(score),
          ventureStyle:
              NumerologyInterpretations.businessVentureStyles[candidate] ?? '',
          factors: factors,
        ),
      );
    }

    // Highest affinity first; ties fall back to the lower number for stability.
    suggestions.sort((a, b) {
      final byScore = b.affinityScore.compareTo(a.affinityScore);
      return byScore != 0 ? byScore : a.number.compareTo(b.number);
    });
    return suggestions;
  }

  /// Evaluates compatibility between two profiles based on their Life Path numbers
  static CompatibilityAnalysis evaluateCompatibility(
    NumerologyProfile p1,
    NumerologyProfile p2,
  ) {
    final lp1 = calculateLifePath(p1.birthDate).number;
    final lp2 = calculateLifePath(p2.birthDate).number;

    // Normalizing master numbers for pairing grid: 11->2, 22->4, 33->6
    final base1 = toSingleDigitBase(lp1);
    final base2 = toSingleDigitBase(lp2);

    final key1 = '$base1-$base2';
    final key2 = '$base2-$base1';
    final match =
        _harmonyMatrix[key1] ??
        _harmonyMatrix[key2] ??
        (
          CompatibilityLevel.harmonious,
          78,
          'Harmonious relationship with shared interests.',
          'Both bring unique strengths to the partnership.',
          'Communicate openly and support each other’s dreams.',
        );

    return CompatibilityAnalysis(
      person1: p1,
      person2: p2,
      lifePath1: lp1,
      lifePath2: lp2,
      level: match.$1,
      harmonyScore: match.$2,
      summary: match.$3,
      relationshipDynamics: match.$4,
      advice: match.$5,
    );
  }
}
