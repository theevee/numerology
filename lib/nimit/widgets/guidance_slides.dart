import 'package:flutter/material.dart' hide Text;
import 'package:intl/intl.dart';
import '../../constants/numerology_interpretations.dart';
import '../../services/numerology_calculator.dart';
import '../l10n/l10n.dart';
import '../screens/astro_detail_screen.dart';
import '../screens/bazi_pillar_screen.dart';
import '../screens/cycle_detail_screen.dart';
import '../screens/daily_guidance_screen.dart';
import '../screens/numerology_screen.dart'
    show personalMonthThemes, stripYearPrefix;
import '../services/astro_calendar_service.dart';
import '../services/astrology_service.dart';
import '../services/bazi_reading.dart';
import '../services/bazi_service.dart';
import '../services/cycle_insights.dart';
import '../services/guidance_service.dart';
import '../services/khmer_day_omen_service.dart';
import '../services/khmer_year_service.dart';
import '../theme.dart';
import 'bazi_views.dart' show baziSolarYear;
import 'guidance_carousel.dart';

// Day, month and year guidance from each system, as carousel slides. The
// calendars show them for the selected day; the Guidance tab for today.

void _push(BuildContext context, Widget screen) =>
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

String _dayCaption(DateTime d) {
  final now = DateTime.now();
  return DateUtils.isSameDay(d, now)
      ? 'Today'
      : DateFormat('EEEE d MMMM').format(d);
}

// ------------------------------------------------------------- Numerology

List<GuidanceSlide> numerologySlides(
  BuildContext context,
  DateTime birth,
  DateTime day,
) {
  final py = NumerologyCalculator.calculatePersonalYear(
    birth.day,
    birth.month,
    day.year,
  );
  final pm = NumerologyCalculator.calculatePersonalMonth(py, day.month);
  final pd = NumerologyCalculator.calculatePersonalDay(pm, day.day);
  final guide = GuidanceService.forPersonalDay(pd);
  return [
    GuidanceSlide(
      label: 'Personal Day',
      badge: L10n.digits(pd),
      caption: _dayCaption(day),
      theme: guide.theme,
      body: guide.message,
      color: NimitColors.teal,
      onTap: () => _push(context, DailyGuidanceScreen(initialDate: day)),
    ),
    GuidanceSlide(
      label: 'Personal Month',
      badge: L10n.digits(pm),
      caption: DateFormat('MMMM').format(day),
      body: personalMonthThemes[pm] ?? '',
      color: NimitColors.violet,
      onTap: () => _push(
        context,
        CycleDetailScreen(
          title: 'Personal Month',
          number: pm,
          insight: CycleInsights.of(
            CycleKind.month,
            NumerologyCalculator.toSingleDigitBase(pm),
          ),
          caption: DateFormat('MMMM yyyy').format(day),
          guidance: personalMonthThemes[pm] ?? '',
          color: NimitColors.violet,
        ),
      ),
    ),
    GuidanceSlide(
      label: 'Personal Year',
      badge: L10n.digits(py),
      caption: '${day.year}',
      body: stripYearPrefix(
        NumerologyInterpretations.personalYearGuidance[py] ?? '',
      ),
      color: NimitColors.amber,
      onTap: () => _push(
        context,
        CycleDetailScreen(
          title: 'Personal Year',
          number: py,
          insight: CycleInsights.of(
            CycleKind.year,
            NumerologyCalculator.toSingleDigitBase(py),
          ),
          caption: '${day.year}',
          guidance: NumerologyInterpretations.personalYearGuidance[py] ?? '',
          color: NimitColors.amber,
        ),
      ),
    ),
  ];
}

// -------------------------------------------------------------- Astrology

const _astroVerbs = {
  'Sun': 'puts the spotlight on',
  'Jupiter': 'expands opportunities in',
};

String _houseNote(ZodiacSign sun, PlanetPosition p) {
  final h = AstrologyService.solarHouse(sun, p.longitude);
  return '${p.name} ${_astroVerbs[p.name]} '
      '${AstrologyService.houseThemes[h - 1]} '
      '(your ${AstrologyService.ordinal(h)} house).';
}

List<GuidanceSlide> astrologySlides(
  BuildContext context,
  ZodiacSign sunSign,
  DateTime day,
) {
  final sky = AstroCalendarService.dayOf(day);
  final moon = sky.moon;
  final tone = sky.toneFor(sunSign);
  final mid = AstrologyService.positionsAt(
    DateTime(day.year, day.month, 15, 12),
  );
  final sun = mid[0];
  final jupiter = AstrologyService.positionsAt(
    DateTime(day.year, day.month, day.day, 12),
  )[5];
  void open(PlanetPosition p, String? note) => _push(
    context,
    AstroPlacementScreen(
      placement: p.name,
      sign: p.sign,
      caption: 'In the sky now',
      degree: p.degreeInSign,
      note: note,
    ),
  );
  return [
    GuidanceSlide(
      label: 'Moon in ${moon.sign.name}',
      badge: moon.sign.symbol,
      caption: _dayCaption(day),
      theme: tone.label,
      body: tone.about,
      color: NimitColors.water,
      onTap: () => open(moon, tone.about),
    ),
    GuidanceSlide(
      label: 'Sun in ${sun.sign.name}',
      badge: sun.sign.symbol,
      caption: DateFormat('MMMM').format(day),
      body: _houseNote(sunSign, sun),
      color: NimitColors.amber,
      onTap: () => open(sun, _houseNote(sunSign, sun)),
    ),
    GuidanceSlide(
      label: 'Jupiter in ${jupiter.sign.name}',
      badge: jupiter.sign.symbol,
      caption: '${day.year}',
      body: _houseNote(sunSign, jupiter),
      color: NimitColors.violet,
      onTap: () => open(jupiter, _houseNote(sunSign, jupiter)),
    ),
  ];
}

// ------------------------------------------------------------------- BaZi

/// How a day or month pillar sits with the chart, in plain words.
String _pillarBody(PillarReading r, {required bool month}) {
  final line = switch ((r.favourableCount, month)) {
    (2, false) =>
      'Today brings elements your chart needs. A good day to move forward.',
    (2, true) =>
      'This month brings elements your chart needs. A good month to move forward.',
    (1, false) =>
      'A mixed day: one element supports you while the other asks for balance.',
    (1, true) =>
      'A mixed month: one element supports you while the other asks for balance.',
    (_, false) =>
      'Today brings elements your chart does not need. Go steadily and keep things simple.',
    (_, true) =>
      'This month brings elements your chart does not need. Go steadily and lean on your favourable elements.',
  };
  return '$line ${r.stemGod.label}: ${r.stemGod.theme}.';
}

List<GuidanceSlide> baziSlides(
  BuildContext context,
  BaziChart chart,
  DateTime birth,
  DateTime day,
) {
  final dayPillar = BaziService.chartFor(day).day;
  final monthPillar = BaziService.chartFor(day).month;
  final year = baziSolarYear(day);
  final yearPillar = BaziService.yearPillar(year);
  final dayReading = PillarReading(dayPillar, chart, annual: false);
  final monthReading = PillarReading(monthPillar, chart, annual: false);
  final yearReading = PillarReading(yearPillar, chart, annual: true);
  final noble = BaziService.isNoblemanDay(day, chart.dayMaster);
  return [
    GuidanceSlide(
      label: 'Day Pillar',
      badge: dayPillar.chars,
      badgeSize: 28,
      caption: _dayCaption(day),
      theme: noble ? '${dayReading.tone} · Nobleman day' : dayReading.tone,
      body: _pillarBody(dayReading, month: false),
      color: NimitColors.jade,
      onTap: () => BaziPillarScreen.open(
        context,
        reading: dayReading,
        title: 'Day Pillar',
        period: DateFormat('EEEE, d MMMM yyyy').format(day),
      ),
    ),
    GuidanceSlide(
      label: 'Month Pillar',
      badge: monthPillar.chars,
      badgeSize: 28,
      caption: DateFormat('MMMM').format(day),
      theme: monthReading.tone,
      body: _pillarBody(monthReading, month: true),
      color: NimitColors.violet,
      onTap: () => BaziPillarScreen.open(
        context,
        reading: monthReading,
        title: 'Month Pillar',
        period: DateFormat('MMMM yyyy').format(day),
      ),
    ),
    GuidanceSlide(
      label: 'Year Pillar',
      badge: yearPillar.chars,
      badgeSize: 28,
      caption: '$year',
      theme: yearReading.tone,
      body: yearReading.summary,
      color: NimitColors.amber,
      onTap: () => BaziPillarScreen.open(
        context,
        reading: yearReading,
        title: '$year Annual Pillar',
        period: 'Age ${year - birth.year} · from Li Chun, 4 Feb $year',
      ),
    ),
  ];
}

// ------------------------------------------------------- Khmer Metaphysics

/// How the year's animal sits with the birth animal (same, clash, harmony).
String _yearRelation(
  int yearAnimal,
  int birthAnimal,
) => switch ((yearAnimal - birthAnimal) % 12) {
  0 =>
    'Your own animal year. Move carefully, protect your health and money, and avoid big risks.',
  6 =>
    'The year animal opposes yours. Expect change; stay flexible and do not force things.',
  4 || 8 =>
    'The year animal is in harmony with yours. Support comes easily, so build on it.',
  _ => 'A steady year for your animal. Keep working towards your goals.',
};

List<GuidanceSlide> khmerSlides(
  BuildContext context,
  int animal,
  DateTime day, {
  VoidCallback? onOpenCalendar,
}) {
  final omen = KhmerDayOmenService.omenOn(day, animal);
  final days = DateUtils.getDaysInMonth(day.year, day.month);
  final good = [
    for (var d = 1; d <= days; d++)
      if (KhmerDayOmenService.omenOn(
        DateTime(day.year, day.month, d),
        animal,
      ).good)
        d,
  ];
  final year = KhmerYearService.khmerYearOf(day);
  return [
    GuidanceSlide(
      label: L10n.isKhmer ? omen.khmer : omen.english,
      badge: omen.good ? '☀' : '☁',
      caption: _dayCaption(day),
      theme: omen.good ? 'A good day' : 'A day to be careful',
      body: omen.about,
      color: omen.good ? NimitColors.jade : NimitColors.fire,
      onTap: onOpenCalendar,
    ),
    GuidanceSlide(
      label: 'Good days this month',
      badge: L10n.digits(good.length),
      caption: DateFormat('MMMM').format(day),
      body: good.isEmpty
          ? 'No good days for your animal this month.'
          : good.map(L10n.digits).join(', '),
      color: NimitColors.gold,
      onTap: onOpenCalendar,
    ),
    GuidanceSlide(
      label: L10n.isKhmer ? year.khmerName : year.displayName,
      badge: year.emoji,
      badgeSize: 32,
      caption: '${year.startYear}',
      body: _yearRelation(year.animalIndex, animal),
      color: NimitColors.amber,
    ),
  ];
}
