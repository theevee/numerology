import 'khmer_year_service.dart';

/// The seven day omens of the traditional Khmer table that pairs a
/// person's birth-year animal with a weekday.
enum DayOmen {
  sok(
    'Happiness',
    'សុខ',
    true,
    'A peaceful, happy day. Good for family matters, moving house, weddings and meeting people.',
  ),
  antarai(
    'Danger',
    'អន្តរាយ',
    false,
    'A day of hazards. Avoid travel, risky work and big decisions; take extra care.',
  ),
  leab(
    'Fortune',
    'លាភ',
    true,
    'A day of gain. Good for business, trading, asking for money or a raise, and opening a shop.',
  ),
  sith(
    'Authority',
    'សិទ្ធិ',
    true,
    'A day of power and success. Good for starting work, signing papers, exams and asking favours of superiors.',
  ),
  kam(
    'Misfortune',
    'កម្ម',
    false,
    'A day of setbacks and quarrels. Avoid starting anything important and keep a low profile.',
  ),
  morana(
    'Death',
    'មរណៈ',
    false,
    'The worst day. Avoid travel, ceremonies, surgery and new ventures; rest and make merit instead.',
  ),
  chey(
    'Victory',
    'ជ័យ',
    true,
    'A day of triumph. Good for competitions, negotiations, court matters and launching plans.',
  );

  final String english;
  final String khmer;
  final bool good;
  final String about;

  const DayOmen(this.english, this.khmer, this.good, this.about);
}

class KhmerDayOmenService {
  /// The Rat row of the table, Monday to Sunday. Each later animal shifts
  /// it one weekday to the right, and the pattern repeats every 7 animals.
  static const _sequence = [
    DayOmen.sok,
    DayOmen.antarai,
    DayOmen.leab,
    DayOmen.sith,
    DayOmen.kam,
    DayOmen.morana,
    DayOmen.chey,
  ];

  /// Omen of [weekday] (DateTime.monday..sunday) for a birth-year animal
  /// (0 Rat .. 11 Pig, see [KhmerYear.animals]).
  static DayOmen omenOf(int animalIndex, int weekday) =>
      _sequence[((weekday - 1) - animalIndex % 7) % 7];

  static DayOmen omenOn(DateTime date, int animalIndex) =>
      omenOf(animalIndex, date.weekday);

  /// Animal index of someone born on [birth] (the year turns at Khmer New Year).
  static int animalOfBirth(DateTime birth) =>
      KhmerYearService.khmerYearOf(birth).animalIndex;
}
