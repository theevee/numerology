import 'khmer_year_service.dart';

/// Khmer lunar calendar (ចន្ទគតិ) following the traditional Chhankitek
/// rules: Bodithey and Avoman decide which years add a leap month
/// (two Asath) or a leap day (30-day Jesth).
///
/// Months alternate 29 and 30 days, counted as 1–15 Kert (waxing) then
/// 1–14 or 1–15 Roch (waning). The reference point is 1 January 1900,
/// which was 1 Kert of Bos.
class KhmerLunarDate {
  final DateTime date;

  /// Month index, see [KhmerCalendarService.monthNames].
  final int month;

  /// Day in the month, 0-based: 0–14 are 1–15 Kert, 15+ are 1–15 Roch.
  final int day;
  final int monthLength;

  const KhmerLunarDate({
    required this.date,
    required this.month,
    required this.day,
    required this.monthLength,
  });

  bool get waxing => day < 15;

  /// 1–15, counted within the waxing or waning half.
  int get phaseDay => waxing ? day + 1 : day - 14;

  bool get isFullMoon => day == 14;
  bool get isNewMoon => day == monthLength - 1;
  bool get isHalfMoon => day == 7 || day == 22;

  /// Buddhist holy day (ថ្ងៃសីល): 8 and 15 Kert, 8 Roch and the last day.
  bool get isSilDay => isHalfMoon || isFullMoon || isNewMoon;

  String get monthName => KhmerCalendarService.monthNames[month].$1;
  String get monthKhmer => KhmerCalendarService.monthNames[month].$2;

  /// e.g. "8 Kert, Pisak".
  String get label => '$phaseDay ${waxing ? 'Kert' : 'Roch'}, $monthName';

  /// e.g. "៨កើត ខែពិសាខ".
  String get khmerLabel =>
      '${KhmerYearService.khmerDigits(phaseDay)}${waxing ? 'កើត' : 'រោច'} ខែ$monthKhmer';

  /// Short cell label, e.g. "8K" style in Khmer: "៨កើត".
  String get shortKhmer =>
      '${KhmerYearService.khmerDigits(phaseDay)}${waxing ? 'កើត' : 'រោច'}';

  String? get moonName {
    if (isFullMoon) return 'Full moon';
    if (isNewMoon) return 'New moon';
    if (day == 7) return 'Waxing half moon';
    if (day == 22) return 'Waning half moon';
    return null;
  }
}

enum KhmerEventKind { holiday, buddhist, sil }

class KhmerEvent {
  final String name;
  final String khmer;
  final KhmerEventKind kind;
  final String about;

  const KhmerEvent(this.name, this.khmer, this.kind, this.about);

  bool get isHoliday => kind == KhmerEventKind.holiday;
}

class KhmerCalendarService {
  static const monthNames = [
    ('Migasir', 'មិគសិរ'),
    ('Bos', 'បុស្ស'),
    ('Meak', 'មាឃ'),
    ('Phalkun', 'ផល្គុន'),
    ('Chet', 'ចេត្រ'),
    ('Pisak', 'ពិសាខ'),
    ('Jesth', 'ជេស្ឋ'),
    ('Asath', 'អាសាឍ'),
    ('Srap', 'ស្រាពណ៍'),
    ('Phatrabot', 'ភទ្របទ'),
    ('Assoch', 'អស្សុជ'),
    ('Kadeuk', 'កត្ដិក'),
    ('First Asath', 'បឋមាសាឍ'),
    ('Second Asath', 'ទុតិយាសាឍ'),
  ];

  static const _jesth = 6, _kadeuk = 11, _asath1 = 12, _asath2 = 13;

  // ---------------------------------------------------------- Chhankitek

  static int _aharkun(int be) => (be * 292207 + 499) ~/ 800 + 4;
  static int _aharkunMod(int be) => (be * 292207 + 499) % 800;
  static int _avoman(int be) => (11 * _aharkun(be) + 25) % 692;
  static int _bodithey(int be) {
    final ahk = _aharkun(be);
    return ((11 * ahk + 25) ~/ 692 + ahk + 29) % 30;
  }

  static bool _solarLeap(int be) => 800 - _aharkunMod(be) <= 207;

  /// 0 regular, 1 leap month, 2 leap day, 3 both (before adjustment).
  static int _boditheyLeap(int be) {
    final avoman = _avoman(be);
    final bodithey = _bodithey(be);
    var monthLeap = bodithey >= 25 || bodithey <= 5;
    var dayLeap = false;
    if (_solarLeap(be)) {
      dayLeap = avoman <= 126;
    } else if (avoman <= 137) {
      // 137 followed by 0 stays a normal year.
      dayLeap = _avoman(be + 1) != 0;
    }
    // 25 then 5: only the 5 year takes the leap month.
    if (bodithey == 25 && _bodithey(be + 1) == 5) monthLeap = false;
    // 24 then 6: the 24 year takes it.
    if (bodithey == 24 && _bodithey(be + 1) == 6) monthLeap = true;
    if (monthLeap && dayLeap) return 3;
    if (monthLeap) return 1;
    if (dayLeap) return 2;
    return 0;
  }

  static final _leapCache = <int, int>{};

  /// 0 regular, 1 leap month, 2 leap day (a "both" year defers its leap
  /// day to the next year).
  static int _leap(int be) => _leapCache.putIfAbsent(be, () {
    final b = _boditheyLeap(be);
    if (b == 3) return 1;
    if (b == 1 || b == 2) return b;
    return _boditheyLeap(be - 1) == 3 ? 2 : 0;
  });

  static bool isLeapMonthYear(int be) => _leap(be) == 1;
  static bool isLeapDayYear(int be) => _leap(be) == 2;

  static int _daysInYear(int be) =>
      isLeapMonthYear(be) ? 384 : (isLeapDayYear(be) ? 355 : 354);

  static int daysInMonth(int month, int be) {
    if (month == _jesth && isLeapDayYear(be)) return 30;
    if (month == _asath1 || month == _asath2) return 30;
    return month.isEven ? 29 : 30;
  }

  static int _nextMonth(int month, int be) {
    if (month == _jesth && isLeapMonthYear(be)) return _asath1;
    if (month == _kadeuk) return 0;
    if (month == _asath1) return _asath2;
    if (month == _asath2) return 8;
    return month + 1;
  }

  /// The BE year used for the leap rules around a Gregorian date.
  static int _maybeBe(DateTime d) => d.month <= 4 ? d.year + 543 : d.year + 544;

  static DateTime _utc(DateTime d) => DateTime.utc(d.year, d.month, d.day);

  static final _epoch = DateTime.utc(1900, 1, 1);

  static int _days(DateTime a, DateTime b) => b.difference(a).inDays;

  static DateTime _addYear(DateTime d) =>
      DateTime.utc(d.year + 1, d.month, d.day);

  /// Lunar date of a Gregorian day (1900 onwards).
  static KhmerLunarDate lunarOf(DateTime date) {
    final target = _utc(date);
    var epoch = _epoch;
    var month = 1; // Bos
    while (_days(epoch, target) > _daysInYear(_maybeBe(_addYear(epoch)))) {
      epoch = epoch.add(Duration(days: _daysInYear(_maybeBe(_addYear(epoch)))));
    }
    while (_days(epoch, target) > daysInMonth(month, _maybeBe(epoch))) {
      epoch = epoch.add(Duration(days: daysInMonth(month, _maybeBe(epoch))));
      month = _nextMonth(month, _maybeBe(epoch));
    }
    var day = _days(epoch, target);
    final length = daysInMonth(month, _maybeBe(target));
    if (day >= length) {
      day %= length;
      month = _nextMonth(month, _maybeBe(epoch));
    }
    return KhmerLunarDate(
      date: DateTime(date.year, date.month, date.day),
      month: month,
      day: day,
      monthLength: daysInMonth(month, _maybeBe(target)),
    );
  }

  /// Buddhist Era year: it turns the day after Visak Bochea.
  static int buddhistEra(DateTime date) {
    final d = DateTime(date.year, date.month, date.day);
    final visak = visakBochea(d.year);
    return d.isAfter(visak) ? d.year + 544 : d.year + 543;
  }

  /// Full moon of Pisak in a Gregorian year.
  static DateTime visakBochea(int year) {
    for (var d = DateTime(year, 4, 1); d.month < 7; d = _next(d)) {
      final l = lunarOf(d);
      if (l.month == 5 && l.day == 14) return d;
    }
    return DateTime(year, 5, 15);
  }

  static DateTime _next(DateTime d) => DateTime(d.year, d.month, d.day + 1);

  // -------------------------------------------------------------- events

  static const _fixed = <(int, int), KhmerEvent>{
    (1, 1): KhmerEvent(
      'International New Year',
      'ទិវាចូលឆ្នាំសកល',
      KhmerEventKind.holiday,
      'The first day of the Gregorian year.',
    ),
    (1, 7): KhmerEvent(
      'Victory over Genocide Day',
      'ទិវាជ័យជម្នះលើរបបប្រល័យពូជសាសន៍',
      KhmerEventKind.holiday,
      'Marks the end of the Khmer Rouge regime on 7 January 1979.',
    ),
    (3, 8): KhmerEvent(
      'International Women\'s Day',
      'ទិវានារីអន្តរជាតិ',
      KhmerEventKind.holiday,
      'Honours women and their rights.',
    ),
    (4, 14): KhmerEvent(
      'Khmer New Year · Moha Sangkran',
      'មហាសង្ក្រាន្ត',
      KhmerEventKind.holiday,
      'The new year angel (Tevoda) arrives. Clean the house, prepare an offering table and visit the pagoda.',
    ),
    (4, 15): KhmerEvent(
      'Khmer New Year · Virak Vanabat',
      'វារៈវ័នបត',
      KhmerEventKind.holiday,
      'A day of giving: offer food to monks, give gifts to elders and help the poor.',
    ),
    (4, 16): KhmerEvent(
      'Khmer New Year · Vearak Loeng Sak',
      'វារៈឡើងស័ក',
      KhmerEventKind.holiday,
      'The year count turns. Bathe Buddha statues and pour scented water over elders to ask for blessings.',
    ),
    (5, 1): KhmerEvent(
      'International Labour Day',
      'ទិវាពលកម្មអន្តរជាតិ',
      KhmerEventKind.holiday,
      'Honours workers.',
    ),
    (5, 14): KhmerEvent(
      'King Norodom Sihamoni\'s Birthday',
      'ព្រះរាជពិធីបុណ្យចម្រើនព្រះជន្ម',
      KhmerEventKind.holiday,
      'Birthday of His Majesty the King.',
    ),
    (6, 18): KhmerEvent(
      'Queen Mother\'s Birthday',
      'ព្រះរាជពិធីបុណ្យចម្រើនព្រះជន្ម ព្រះវររាជមាតា',
      KhmerEventKind.holiday,
      'Birthday of Queen Mother Norodom Monineath Sihanouk.',
    ),
    (9, 24): KhmerEvent(
      'Constitution Day',
      'ទិវាប្រកាសរដ្ឋធម្មនុញ្ញ',
      KhmerEventKind.holiday,
      'Marks the 1993 constitution and the restoration of the monarchy.',
    ),
    (10, 15): KhmerEvent(
      'King Father Commemoration Day',
      'ទិវាប្រារព្ធពិធីគោរពព្រះវិញ្ញាណក្ខន្ធ ព្រះបរមរតនកោដ្ឋ',
      KhmerEventKind.holiday,
      'Remembers King Father Norodom Sihanouk.',
    ),
    (10, 29): KhmerEvent(
      'King\'s Coronation Day',
      'ព្រះរាជពិធីគ្រងព្រះបរមរាជសម្បត្តិ',
      KhmerEventKind.holiday,
      'Anniversary of King Norodom Sihamoni\'s coronation in 2004.',
    ),
    (11, 9): KhmerEvent(
      'Independence Day',
      'ពិធីបុណ្យឯករាជ្យជាតិ',
      KhmerEventKind.holiday,
      'Independence from France in 1953.',
    ),
    (12, 29): KhmerEvent(
      'Peace Day',
      'ទិវាសន្តិភាពនៅកម្ពុជា',
      KhmerEventKind.holiday,
      'Marks the end of civil war in 1998.',
    ),
  };

  static const _meak = KhmerEvent(
    'Meak Bochea',
    'មាឃបូជា',
    KhmerEventKind.buddhist,
    'Full moon of Meak, when 1,250 monks gathered before the Buddha. Make merit and keep the precepts.',
  );
  static const _visak = KhmerEvent(
    'Visak Bochea',
    'វិសាខបូជា',
    KhmerEventKind.holiday,
    'The Buddha\'s birth, enlightenment and passing. The holiest day of the year: visit the pagoda and light candles in the evening.',
  );
  static const _ploughing = KhmerEvent(
    'Royal Ploughing Ceremony',
    'ព្រះរាជពិធីច្រត់ព្រះនង្គ័ល',
    KhmerEventKind.holiday,
    'Opens the rice-planting season. The royal oxen\'s choice of food foretells the harvest.',
  );
  static const _asalha = KhmerEvent(
    'Asalha Bochea',
    'អាសាឡ្ហបូជា',
    KhmerEventKind.buddhist,
    'The Buddha\'s first sermon. Eve of the rains retreat.',
  );
  static const _cholVassa = KhmerEvent(
    'Chol Vassa · rains retreat begins',
    'បុណ្យចូលព្រះវស្សា',
    KhmerEventKind.buddhist,
    'Monks stay in their pagodas for three months. A good time to offer candles and robes and to start a good habit.',
  );
  static const _kanBen = KhmerEvent(
    'Kan Ben begins',
    'កាន់បិណ្ឌទី១',
    KhmerEventKind.buddhist,
    'Fifteen days of offerings to ancestors at the pagoda, before dawn.',
  );
  static const _pchumEve = KhmerEvent(
    'Pchum Ben holiday',
    'ពិធីបុណ្យភ្ជុំបិណ្ឌ',
    KhmerEventKind.holiday,
    'Families travel home and gather at the pagoda for ancestors.',
  );
  static const _pchum = KhmerEvent(
    'Pchum Ben',
    'ភ្ជុំបិណ្ឌ',
    KhmerEventKind.holiday,
    'The day of ancestors. Offer food to monks and bay ben rice balls for the spirits of the departed.',
  );
  static const _pchumAfter = KhmerEvent(
    'Pchum Ben holiday',
    'ពិធីបុណ្យភ្ជុំបិណ្ឌ',
    KhmerEventKind.holiday,
    'Last day of the Pchum Ben holiday.',
  );
  static const _chenhVassa = KhmerEvent(
    'Chenh Vassa · rains retreat ends',
    'បុណ្យចេញព្រះវស្សា',
    KhmerEventKind.buddhist,
    'Monks may travel again. Kathin robe offerings run until the full moon of Kadeuk.',
  );
  static const _waterEve = KhmerEvent(
    'Water Festival · Bon Om Touk',
    'ព្រះរាជពិធីបុណ្យអុំទូក',
    KhmerEventKind.holiday,
    'Boat races begin on the river as the Tonle Sap reverses its flow.',
  );
  static const _waterMoon = KhmerEvent(
    'Water Festival · Ak Ambok',
    'អកអំបុក និងសំពះព្រះខែ',
    KhmerEventKind.holiday,
    'Salute the moon at midnight and eat ak ambok, pounded flattened rice.',
  );
  static const _waterLast = KhmerEvent(
    'Water Festival · last day',
    'ព្រះរាជពិធីបុណ្យអុំទូក',
    KhmerEventKind.holiday,
    'Final boat races and the floating illuminated boats.',
  );

  static KhmerEvent _sil(KhmerLunarDate l) => KhmerEvent(
    'Sacred day · ${l.moonName}',
    'ថ្ងៃសីល',
    KhmerEventKind.sil,
    l.isFullMoon || l.isNewMoon
        ? 'A major holy day. Keep the five or eight precepts, offer food to monks and avoid starting risky ventures.'
        : 'A holy day. Keep the precepts, give alms and spend time in quiet reflection.',
  );

  /// Holidays, Buddhist festivals and the holy day, if any, on [date].
  static List<KhmerEvent> eventsOn(DateTime date, [KhmerLunarDate? lunar]) {
    final l = lunar ?? lunarOf(date);
    final out = <KhmerEvent>[];
    final fixed = _fixed[(date.month, date.day)];
    if (fixed != null) out.add(fixed);
    final m = l.month, d = l.day;
    final asath = m == 7 || m == _asath2;
    if (m == 2 && d == 14) out.add(_meak);
    if (m == 5 && d == 14) out.add(_visak);
    if (m == 5 && d == 18) out.add(_ploughing);
    if (asath && d == 14) out.add(_asalha);
    if (asath && d == 15) out.add(_cholVassa);
    if (m == 9 && d == 15) out.add(_kanBen);
    if (m == 9 && d == l.monthLength - 2) out.add(_pchumEve);
    if (m == 9 && d == l.monthLength - 1) out.add(_pchum);
    if (m == 10 && d == 0) out.add(_pchumAfter);
    if (m == 10 && d == 14) out.add(_chenhVassa);
    if (m == _kadeuk && d == 13) out.add(_waterEve);
    if (m == _kadeuk && d == 14) out.add(_waterMoon);
    if (m == _kadeuk && d == 15) out.add(_waterLast);
    if (l.isSilDay) out.add(_sil(l));
    return out;
  }

  static bool isHoliday(DateTime date) =>
      eventsOn(date).any((e) => e.isHoliday);
}
