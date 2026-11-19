/// Data models for Numerology calculations and profiles
library;

class LifePathResult {
  final int number;
  final String calculationTrail;

  /// Sum of every digit of the birth date, before reducing.
  final int digitTotal;

  const LifePathResult({
    required this.number,
    required this.calculationTrail,
    required this.digitTotal,
  });

  bool get isMasterNumber => number == 11 || number == 22 || number == 33;
}

class NameNumberResult {
  final int number;
  final String calculationTrail;
  final List<LetterBreakdown> letterBreakdown;

  const NameNumberResult({
    required this.number,
    required this.calculationTrail,
    required this.letterBreakdown,
  });

  bool get isMasterNumber => number == 11 || number == 22 || number == 33;
}

class LetterBreakdown {
  final String letter;
  final int value;
  final bool isVowel;

  const LetterBreakdown({
    required this.letter,
    required this.value,
    required this.isVowel,
  });
}

class ArrowOfIndividuality {
  final String name;
  final String description;
  final List<int> numbers;
  final bool isPresent;
  final bool
  isStrength; // true = strength (has all numbers), false = empty arrow / challenge

  const ArrowOfIndividuality({
    required this.name,
    required this.description,
    required this.numbers,
    required this.isPresent,
    required this.isStrength,
  });
}

class PythagoreanGridData {
  /// Map of digit 1..9 to frequency count
  final Map<int, int> digitCounts;
  final List<ArrowOfIndividuality> strengthArrows;
  final List<ArrowOfIndividuality> challengeArrows;

  const PythagoreanGridData({
    required this.digitCounts,
    required this.strengthArrows,
    required this.challengeArrows,
  });

  int countFor(int digit) => digitCounts[digit] ?? 0;
}

class KarmicDebt {
  final int number; // 13, 14, 16, or 19
  final String title;
  final String lesson;
  final String source; // e.g., "Day of Birth (14)" or "Life Path Subtotal"

  const KarmicDebt({
    required this.number,
    required this.title,
    required this.lesson,
    required this.source,
  });
}

class NumerologyProfile {
  final String id;
  final String fullName;
  final DateTime birthDate;
  final DateTime createdAt;

  /// Time of birth as minutes after midnight (0..1439), or null if unknown.
  final int? birthMinutes;

  /// True for male, false for female, null if not given. BaZi luck pillars
  /// run forward or backward depending on it.
  final bool? isMale;

  /// Birth place time zone as minutes east of UTC (e.g. 420 for UTC+7), or
  /// null if not given. Astrology converts the birth time to UTC with it.
  final int? utcOffsetMinutes;

  /// Offset used when none is stored: Cambodia (UTC+7).
  static const defaultUtcOffset = 420;

  const NumerologyProfile({
    required this.id,
    required this.fullName,
    required this.birthDate,
    required this.createdAt,
    this.birthMinutes,
    this.isMale,
    this.utcOffsetMinutes,
  });

  int get utcOffset => utcOffsetMinutes ?? defaultUtcOffset;

  /// Time zone as "UTC+7" or "UTC+5:30".
  String get utcOffsetLabel => formatUtcOffset(utcOffset);

  static String formatUtcOffset(int minutes) {
    final sign = minutes < 0 ? '−' : '+';
    final a = minutes.abs();
    final m = a % 60;
    return 'UTC$sign${a ~/ 60}${m == 0 ? '' : ':${m.toString().padLeft(2, '0')}'}';
  }

  String? get genderLabel =>
      isMale == null ? null : (isMale! ? 'Male' : 'Female');

  NumerologyProfile withGender(bool male) => NumerologyProfile(
    id: id,
    fullName: fullName,
    birthDate: birthDate,
    createdAt: createdAt,
    birthMinutes: birthMinutes,
    isMale: male,
    utcOffsetMinutes: utcOffsetMinutes,
  );

  int? get birthHour => birthMinutes == null ? null : birthMinutes! ~/ 60;

  /// Birth time as HH:mm, or null if unknown.
  String? get birthTimeLabel => birthMinutes == null
      ? null
      : '${(birthMinutes! ~/ 60).toString().padLeft(2, '0')}:'
            '${(birthMinutes! % 60).toString().padLeft(2, '0')}';

  Map<String, dynamic> toJson() => {
    'id': id,
    'fullName': fullName,
    'birthDate': birthDate.toIso8601String(),
    'createdAt': createdAt.toIso8601String(),
    if (birthMinutes != null) 'birthMinutes': birthMinutes,
    if (isMale != null) 'isMale': isMale,
    if (utcOffsetMinutes != null) 'utcOffsetMinutes': utcOffsetMinutes,
  };

  factory NumerologyProfile.fromJson(Map<String, dynamic> json) =>
      NumerologyProfile(
        id: json['id'] as String,
        fullName: json['fullName'] as String,
        birthDate: DateTime.parse(json['birthDate'] as String),
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : DateTime.now(),
        birthMinutes: json['birthMinutes'] as int?,
        isMale: json['isMale'] as bool?,
        utcOffsetMinutes: json['utcOffsetMinutes'] as int?,
      );
}

/// How well a candidate business number (1..9) sits with a person's own numbers.
enum BusinessFit { excellent, favorable, neutral, strained }

extension BusinessFitLabel on BusinessFit {
  String get label => switch (this) {
    BusinessFit.excellent => 'Excellent Fit',
    BusinessFit.favorable => 'Favorable',
    BusinessFit.neutral => 'Workable',
    BusinessFit.strained => 'Handle With Care',
  };
}

/// A recommended (or cautioned) business number for a specific person, scored
/// against their Life Path, Destiny, and Soul Urge.
class BusinessNumberSuggestion {
  /// The candidate business number, always a single digit 1..9.
  final int number;

  /// Weighted affinity with the person's own numbers, 0..100.
  final int affinityScore;

  final BusinessFit fit;

  /// What kind of enterprise this number runs best.
  final String ventureStyle;

  /// Per-number harmony that produced [affinityScore], shown as the math trail.
  final List<BusinessAffinityFactor> factors;

  const BusinessNumberSuggestion({
    required this.number,
    required this.affinityScore,
    required this.fit,
    required this.ventureStyle,
    required this.factors,
  });

  bool get isRecommended =>
      fit == BusinessFit.excellent || fit == BusinessFit.favorable;

  /// Human-readable arithmetic behind the score, for the breakdown sheet.
  String get calculationTrail {
    final lines = factors.map(
      (f) =>
          '${f.label} ${f.personalNumber} \u00d7 Business $number = ${f.harmony} '
          '(weight ${(f.weight * 100).round()}%)',
    );
    return '${lines.join('\n')}\n\u2192 Affinity $affinityScore%';
  }
}

/// One weighted ingredient of a business number's affinity score.
class BusinessAffinityFactor {
  final String label; // e.g. 'Life Path'
  final int personalNumber;
  final int harmony; // 0..100 harmony between personalNumber and the candidate
  final double weight;

  const BusinessAffinityFactor({
    required this.label,
    required this.personalNumber,
    required this.harmony,
    required this.weight,
  });
}

class FullNumerologyReport {
  final NumerologyProfile profile;
  final LifePathResult lifePath;
  final NameNumberResult destiny;
  final NameNumberResult soulUrge;
  final NameNumberResult personality;
  final int birthdayNumber;
  final int attitudeNumber;
  final int maturityNumber;
  final int personalYear;
  final int personalMonth;
  final int personalDay;
  final List<BusinessNumberSuggestion> businessSuggestions;
  final PythagoreanGridData gridData;
  final List<KarmicDebt> karmicDebts;
  final List<int> karmicLessons; // missing numbers 1..9 in name

  const FullNumerologyReport({
    required this.profile,
    required this.lifePath,
    required this.destiny,
    required this.soulUrge,
    required this.personality,
    required this.birthdayNumber,
    required this.attitudeNumber,
    required this.maturityNumber,
    required this.personalYear,
    required this.personalMonth,
    required this.personalDay,
    required this.businessSuggestions,
    required this.gridData,
    required this.karmicDebts,
    required this.karmicLessons,
  });
}

enum CompatibilityLevel { soulmate, harmonious, complementary, challenging }

class CompatibilityAnalysis {
  final NumerologyProfile person1;
  final NumerologyProfile person2;
  final int lifePath1;
  final int lifePath2;
  final CompatibilityLevel level;
  final int harmonyScore; // 0 to 100
  final String summary;
  final String relationshipDynamics;
  final String advice;

  const CompatibilityAnalysis({
    required this.person1,
    required this.person2,
    required this.lifePath1,
    required this.lifePath2,
    required this.level,
    required this.harmonyScore,
    required this.summary,
    required this.relationshipDynamics,
    required this.advice,
  });
}
