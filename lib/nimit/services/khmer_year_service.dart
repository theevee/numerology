/// Khmer traditional age and year names.
///
/// The Khmer year (animal and Sak) turns at Khmer New Year, usually
/// 13–14 April. Traditional age counts the birth year as age 1 and adds a
/// year at every Khmer New Year.
class KhmerYear {
  /// Gregorian year in which this Khmer year began (at Khmer New Year).
  final int startYear;
  const KhmerYear(this.startYear);

  static const animals = [
    ('Rat', 'ជូត'),
    ('Ox', 'ឆ្លូវ'),
    ('Tiger', 'ខាល'),
    ('Rabbit', 'ថោះ'),
    ('Dragon', 'រោង'),
    ('Snake', 'ម្សាញ់'),
    ('Horse', 'មមី'),
    ('Goat', 'មមែ'),
    ('Monkey', 'វក'),
    ('Rooster', 'រកា'),
    ('Dog', 'ច'),
    ('Pig', 'កុរ'),
  ];

  static const _saks = [
    'ឯកស័ក',
    'ទោស័ក',
    'ត្រីស័ក',
    'ចត្វាស័ក',
    'បញ្ចស័ក',
    'ឆស័ក',
    'សប្តស័ក',
    'អដ្ឋស័ក',
    'នព្វស័ក',
    'សំរឹទ្ធិស័ក',
  ];

  /// Emoji for each animal, in the same order as [animals].
  static const animalEmoji = [
    '🐀',
    '🐂',
    '🐅',
    '🐇',
    '🐉',
    '🐍',
    '🐎',
    '🐐',
    '🐒',
    '🐓',
    '🐕',
    '🐖',
  ];

  String get emoji => animalEmoji[animalIndex];

  int get animalIndex => (startYear - 4) % 12;
  String get animal => animals[animalIndex].$1;
  String get animalKhmer => animals[animalIndex].$2;

  /// Chula Sakarat (ចុល្លសករាជ) year number.
  int get chulaSakarat => startYear - 638;

  /// Sak number 1..10, the last digit of the Chula Sakarat (0 → 10).
  int get sak => chulaSakarat % 10 == 0 ? 10 : chulaSakarat % 10;
  String get sakKhmer => _saks[sak - 1];

  static const _sakNames = [
    'Ekasak',
    'Tosak',
    'Treisak',
    'Chattvasak',
    'Panchasak',
    'Chhasak',
    'Saptasak',
    'Atthasak',
    'Noppasak',
    'Samrithisak',
  ];

  /// Romanised Sak name, e.g. "Tosak".
  String get sakName => _sakNames[sak - 1];

  /// English display name, e.g. "Horse year, Tosak (Sak 2)".
  String get displayName => '$animal year, $sakName (Sak $sak)';

  /// Khmer-script name, e.g. "ឆ្នាំមមី ទោស័ក" (for the future Khmer locale).
  String get khmerName => 'ឆ្នាំ$animalKhmer $sakKhmer';
}

class KhmerAgeResult {
  final DateTime birthDate;
  final DateTime asOf;
  final KhmerYear birthYear;
  final KhmerYear currentYear;
  final int khmerAge;
  final int internationalAge;
  final DateTime nextNewYear;
  final bool nearNewYearBoundary;

  const KhmerAgeResult({
    required this.birthDate,
    required this.asOf,
    required this.birthYear,
    required this.currentYear,
    required this.khmerAge,
    required this.internationalAge,
    required this.nextNewYear,
    required this.nearNewYearBoundary,
  });

  int get daysToNextNewYear => DateTime(
    nextNewYear.year,
    nextNewYear.month,
    nextNewYear.day,
  ).difference(DateTime(asOf.year, asOf.month, asOf.day)).inDays;

  /// Buddhist Era year in Cambodia: CE + 544 after Visak Bochea (around May),
  /// CE + 543 before it.
  int buddhistEraFor(DateTime d) => d.month >= 6 ? d.year + 544 : d.year + 543;
}

class KhmerYearService {
  /// Khmer New Year is usually 13 or 14 April; the 14th is used here.
  static DateTime newYearOf(int year) => DateTime(year, 4, 14);

  static KhmerYear khmerYearOf(DateTime d) {
    final day = DateTime(d.year, d.month, d.day);
    return KhmerYear(day.isBefore(newYearOf(d.year)) ? d.year - 1 : d.year);
  }

  static KhmerAgeResult calculate(DateTime birth, {DateTime? asOf}) {
    final now = asOf ?? DateTime.now();
    final by = khmerYearOf(birth);
    final cy = khmerYearOf(now);

    var intl = now.year - birth.year;
    if (now.month < birth.month ||
        (now.month == birth.month && now.day < birth.day)) {
      intl--;
    }

    final today = DateTime(now.year, now.month, now.day);
    final thisNewYear = newYearOf(now.year);
    final next = today.isBefore(thisNewYear)
        ? thisNewYear
        : newYearOf(now.year + 1);

    final boundary = birth.month == 4 && birth.day >= 12 && birth.day <= 16;

    return KhmerAgeResult(
      birthDate: birth,
      asOf: now,
      birthYear: by,
      currentYear: cy,
      khmerAge: cy.startYear - by.startYear + 1,
      internationalAge: intl < 0 ? 0 : intl,
      nextNewYear: next,
      nearNewYearBoundary: boundary,
    );
  }

  static String khmerDigits(Object n) {
    const digits = '០១២៣៤៥៦៧៨៩';
    return n.toString().split('').map((c) {
      final i = int.tryParse(c);
      return i == null ? c : digits[i];
    }).join();
  }
}
