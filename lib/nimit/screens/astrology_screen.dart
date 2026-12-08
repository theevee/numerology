import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import 'package:intl/intl.dart';
import '../app_state.dart';
import '../l10n/l10n.dart';
import '../services/astro_calendar_service.dart';
import 'astro_detail_screen.dart';
import '../services/astrology_service.dart';
import '../theme.dart';
import '../widgets/chart_wheel.dart';
import '../widgets/guidance_carousel.dart';
import '../widgets/guidance_slides.dart';
import '../widgets/common.dart';

const _goodTone = NimitColors.jade;
const _hardTone = NimitColors.fire;
const _eventColor = NimitColors.violet;

Color? _toneColor(DayTone t) => switch (t) {
  DayTone.good => _goodTone,
  DayTone.challenging => _hardTone,
  DayTone.neutral => null,
};

const _symbolStyle = TextStyle(
  color: NimitColors.goldDeep,
  fontFamilyFallback: ['Apple Symbols'],
);

class AstrologyScreen extends StatefulWidget {
  const AstrologyScreen({super.key});

  @override
  State<AstrologyScreen> createState() => _AstrologyScreenState();
}

class _AstrologyScreenState extends State<AstrologyScreen> {
  int _tab = 0;
  final DateTime _now = DateTime.now();
  late final DateTime _today = DateTime(_now.year, _now.month, _now.day);
  late DateTime _month = DateTime(_now.year, _now.month);
  late DateTime _selected = _today;
  late final List<PlanetPosition> _sky = AstrologyService.positionsAt(
    DateTime.utc(_now.year, _now.month, _now.day, 12),
  );

  void _shift(int months) => setState(() {
    _month = DateTime(_month.year, _month.month + months);
    _selected = _month.year == _today.year && _month.month == _today.month
        ? _today
        : _month;
  });

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final chart = state.chart!;
    final sun = chart.sun.sign;

    return DetailScaffold(
      title: 'Astrology',
      tabs: const ['Overview', 'Calendar', 'Advanced'],
      selectedTab: _tab,
      onTabChanged: (i) => setState(() => _tab = i),
      body: ListView(
        key: PageStorageKey(_tab),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: switch (_tab) {
          0 => _overview(chart),
          1 => _calendar(sun),
          _ => _advanced(chart),
        },
      ),
    );
  }

  // ------------------------------------------------------------ Overview

  List<Widget> _overview(BirthChart chart) {
    final sun = chart.sun.sign;
    return [
      NimitCard(
        onTap: () => _openPlacement('Sun', sun, 'Your Sun Sign'),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: NimitColors.goldWash,
                borderRadius: BorderRadius.circular(14),
              ),
              alignment: Alignment.center,
              child: Text(
                sun.symbol,
                style: const TextStyle(
                  fontSize: 28,
                  color: NimitColors.goldDeep,
                  fontFamilyFallback: ['Apple Symbols'],
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Your Sun Sign', style: NimitText.caption),
                  Text(sun.name, style: NimitText.title.copyWith(fontSize: 20)),
                  Text(sun.dates, style: NimitText.caption),
                  const SizedBox(height: 8),
                  Text(sun.summary, style: NimitText.body),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      TagChip(sun.element, color: elementColor(sun.element)),
                      TagChip(sun.modality, color: NimitColors.teal),
                      TagChip(
                        'Ruled by ${sun.ruler}',
                        color: NimitColors.amber,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: NimitColors.inkMuted),
          ],
        ),
      ),
      const SizedBox(height: 12),
      _MoonSignCard(
        moon: chart.moon,
        onTap: () => _openPlacement(
          'Moon',
          chart.moon.sign,
          'Your Moon Sign',
          degree: chart.moon.degreeInSign,
        ),
      ),
      const SizedBox(height: 12),
      _RisingSignCard(
        rising: chart.rising,
        onTap: chart.rising == null
            ? null
            : () => _openPlacement(
                'Rising',
                chart.rising!,
                'Your Rising Sign',
                degree: chart.ascendant! % 30,
              ),
      ),
      const SectionTitle('This Season'),
      for (final p in _sky.where((p) => p.name != 'Moon'))
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: NimitCard(
            onTap: () => _openPlacement(
              p.name,
              p.sign,
              'In the sky now',
              degree: p.degreeInSign,
              note: _seasonNote(sun, p),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TintCircle(text: p.symbol, color: elementColor(p.sign.element)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${p.name} in ${p.sign.name}',
                        style: NimitText.section,
                      ),
                      const SizedBox(height: 4),
                      Text(_seasonNote(sun, p), style: NimitText.body),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
    ];
  }

  /// One calendar year: Jupiter's sign at mid-year and the house it lights
  /// up for [sun]. Tapping opens the full Jupiter placement reading.
  Widget _jupiterYearRow(ZodiacSign sun, int year, {required bool current}) {
    final jupiter = AstrologyService.positionsAt(DateTime(year, 7, 1, 12))[5];
    final h = AstrologyService.solarHouse(sun, jupiter.longitude);
    final note = _seasonNote(sun, jupiter);
    return InkWell(
      onTap: () => _openPlacement(
        'Jupiter',
        jupiter.sign,
        '$year',
        degree: jupiter.degreeInSign,
        note: note,
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: current
            ? BoxDecoration(
                color: NimitColors.goldWash,
                borderRadius: BorderRadius.circular(10),
              )
            : null,
        child: Row(
          children: [
            SizedBox(
              width: 44,
              child: Text(
                L10n.digits(year),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: current ? FontWeight.w700 : FontWeight.w600,
                  color: current ? NimitColors.goldDeep : NimitColors.inkSoft,
                ),
              ),
            ),
            TintCircle(
              text: jupiter.sign.symbol,
              color: NimitColors.violet,
              size: 32,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (current)
                    const Text('This year', style: NimitText.caption),
                  Text(
                    'Jupiter in ${jupiter.sign.name}',
                    style: NimitText.body.copyWith(
                      fontWeight: FontWeight.w600,
                      color: NimitColors.ink,
                    ),
                  ),
                  Text(
                    AstrologyService.houseThemes[h - 1],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: NimitText.caption,
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: NimitColors.inkMuted),
          ],
        ),
      ),
    );
  }

  void _openPlacement(
    String placement,
    ZodiacSign sign,
    String caption, {
    double? degree,
    String? note,
  }) => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => AstroPlacementScreen(
        placement: placement,
        sign: sign,
        caption: caption,
        degree: degree,
        note: note,
      ),
    ),
  );

  String _seasonNote(ZodiacSign sun, PlanetPosition p) {
    final h = AstrologyService.solarHouse(sun, p.longitude);
    return '${p.name} ${_verbs[p.name]} '
        '${AstrologyService.houseThemes[h - 1]} '
        '(your ${AstrologyService.ordinal(h)} house).';
  }

  static const _verbs = {
    'Sun': 'puts the spotlight on',
    'Moon': 'stirs your feelings around',
    'Mercury': 'brings conversations and ideas about',
    'Venus': 'brings warmth and ease to',
    'Mars': 'fires up your drive for',
    'Jupiter': 'expands opportunities in',
    'Saturn': 'asks for patience and structure in',
  };

  // ------------------------------------------------------------ Calendar

  List<Widget> _calendar(ZodiacSign sun) {
    final days = [
      for (
        var i = 1;
        i <= DateUtils.getDaysInMonth(_month.year, _month.month);
        i++
      )
        DateTime(_month.year, _month.month, i),
    ];
    final sky = {for (final d in days) d: AstroCalendarService.dayOf(d)};
    final lead = (_month.weekday - 1) % 7;
    final monthEvents = [
      for (final d in days)
        for (final e in sky[d]!.events) (d, e),
    ];
    return [
      GuidanceCarousel(
        day: _selected,
        slides: astrologySlides(context, sun, _selected),
        dayCard: _AstroDayCard(
          day: AstroCalendarService.dayOf(_selected),
          sunSign: sun,
        ),
      ),
      const SizedBox(height: 12),
      NimitCard(
        padding: const EdgeInsets.fromLTRB(8, 6, 8, 12),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: tr('Previous month'),
                  onPressed: () => _shift(-1),
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Text(
                    DateFormat('MMMM yyyy').format(_month),
                    textAlign: TextAlign.center,
                    style: NimitText.section,
                  ),
                ),
                IconButton(
                  tooltip: tr('Next month'),
                  onPressed: () => _shift(1),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            Row(
              children: [
                for (final d in L10n.weekdayInitials)
                  Expanded(
                    child: Text(
                      d,
                      textAlign: TextAlign.center,
                      style: NimitText.caption,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            GridView.count(
              crossAxisCount: 7,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 0.72,
              children: [
                for (var i = 0; i < lead; i++) const SizedBox(),
                for (final d in days)
                  _AstroDayCell(
                    day: sky[d]!,
                    tone: sky[d]!.toneFor(sun),
                    today: d == _today,
                    selected: d == _selected,
                    onTap: () => setState(() => _selected = d),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            const Wrap(
              alignment: WrapAlignment.center,
              spacing: 14,
              runSpacing: 6,
              children: [
                _Legend(color: _goodTone, label: 'Supportive day'),
                _Legend(color: _hardTone, label: 'Testing day', hollow: true),
                _Legend(color: NimitColors.violet, label: 'Sky event'),
              ],
            ),
          ],
        ),
      ),
      if (monthEvents.isNotEmpty) ...[
        SectionTitle('In ${DateFormat('MMMM').format(_month)}'),
        NimitCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Column(
            children: [
              for (final (i, (d, e)) in monthEvents.indexed) ...[
                if (i > 0) const Divider(height: 1),
                _EventRow(
                  date: d,
                  event: e,
                  onTap: () => setState(() => _selected = d),
                ),
              ],
            ],
          ),
        ),
      ],
      const SectionTitle('Your years'),
      const Text(
        'Jupiter spends about a year in each sign and shows where life opens up for you. Five years back and five ahead, so you can plan what comes next.',
        style: NimitText.caption,
      ),
      const SizedBox(height: 8),
      NimitCard(
        padding: const EdgeInsets.all(6),
        child: Column(
          children: [
            for (var y = _today.year - 5; y <= _today.year + 5; y++)
              _jupiterYearRow(sun, y, current: y == _today.year),
          ],
        ),
      ),
      const SizedBox(height: 14),
      const Text(
        'The day tone compares the Moon\'s sign at noon with your Sun sign. '
        'Positions are approximate, so a phase or sign change may fall a day either side.',
        style: NimitText.caption,
      ),
    ];
  }

  // ------------------------------------------------------------ Advanced

  List<Widget> _advanced(BirthChart chart) {
    final sunSign = chart.sun.sign;
    return [
      const SectionTitle(
        'Birth Chart',
        padding: EdgeInsets.only(top: 4, bottom: 8),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: ChartWheel(planets: chart.planets, aspects: chart.aspects),
      ),
      const SectionTitle('Key Planetary Influences'),
      NimitCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: Column(
          children: [
            for (final (i, p) in chart.planets.indexed) ...[
              if (i > 0) const Divider(height: 1),
              _PlanetRow(
                p,
                onTap: () => _openPlacement(
                  p.name,
                  p.sign,
                  'Birth chart',
                  degree: p.degreeInSign,
                ),
              ),
            ],
          ],
        ),
      ),
      if (chart.aspects.isNotEmpty) ...[
        const SectionTitle('Aspects'),
        NimitCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Column(
            children: [
              for (final (i, a) in chart.aspects.indexed) ...[
                if (i > 0) const Divider(height: 1),
                InkWell(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => AspectDetailScreen(aspect: a),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: a.harmonious
                                ? NimitColors.water
                                : NimitColors.fire,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            '${a.a.name} ${a.name.toLowerCase()} ${a.b.name}',
                            style: const TextStyle(
                              fontSize: 13,
                              color: NimitColors.ink,
                            ),
                          ),
                        ),
                        Text(
                          a.harmonious ? 'Flowing' : 'Dynamic',
                          style: NimitText.caption,
                        ),
                        const Icon(
                          Icons.chevron_right,
                          size: 18,
                          color: NimitColors.inkMuted,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
      const SizedBox(height: 14),
      Builder(
        builder: (context) {
          final p = AppScope.of(context).active;
          final zone = p?.utcOffsetLabel ?? 'UTC+7';
          return Text(
            p?.birthTimeLabel == null
                ? 'Positions are calculated for noon ($zone) on your birth date. Add your birth time in your profile for a more exact Moon.'
                : 'Positions are calculated for ${p!.birthTimeLabel} ($zone) on your birth date.',
            style: NimitText.caption,
            textAlign: TextAlign.center,
          );
        },
      ),
      SectionTitle('Sky for ${DateFormat('EEEE, MMM d').format(_now)}'),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: ChartWheel(
          planets: _sky,
          aspects: AstrologyService.aspectsBetween(_sky),
        ),
      ),
      const SectionTitle('Current Planet Positions'),
      NimitCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: Column(
          children: [
            for (final (i, p) in _sky.indexed) ...[
              if (i > 0) const Divider(height: 1),
              _PlanetRow(
                p,
                onTap: () => _openPlacement(
                  p.name,
                  p.sign,
                  'In the sky now',
                  degree: p.degreeInSign,
                  note: p.name == 'Moon' ? null : _seasonNote(sunSign, p),
                ),
                trailing:
                    '${AstrologyService.ordinal(AstrologyService.solarHouse(sunSign, p.longitude))} house',
              ),
            ],
          ],
        ),
      ),
      const SizedBox(height: 12),
      Text(
        'Houses are counted from your Sun sign (${sunSign.name} = 1st house).',
        style: NimitText.caption,
        textAlign: TextAlign.center,
      ),
    ];
  }
}

class _PlanetRow extends StatelessWidget {
  final PlanetPosition p;
  final String? trailing;
  final VoidCallback? onTap;
  const _PlanetRow(this.p, {this.trailing, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            SizedBox(
              width: 26,
              child: Text(
                p.symbol,
                style: const TextStyle(
                  fontSize: 18,
                  color: NimitColors.goldDeep,
                  fontFamilyFallback: ['Apple Symbols'],
                ),
              ),
            ),
            SizedBox(
              width: 70,
              child: Text(
                p.name,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: NimitColors.ink,
                ),
              ),
            ),
            SizedBox(
              width: 100,
              child: Text(
                '${p.sign.name} ${p.degreeInSign.floor()}°',
                style: NimitText.body.copyWith(fontSize: 13),
              ),
            ),
            Expanded(
              child: Text(
                trailing ?? p.theme,
                textAlign: TextAlign.right,
                style: NimitText.caption,
              ),
            ),
            if (onTap != null)
              const Icon(
                Icons.chevron_right,
                size: 18,
                color: NimitColors.inkMuted,
              ),
          ],
        ),
      ),
    );
  }
}

class _ToneBox extends StatelessWidget {
  final DayTone tone;
  final String detail;
  const _ToneBox({required this.tone, required this.detail});

  @override
  Widget build(BuildContext context) {
    final c = _toneColor(tone) ?? NimitColors.goldDeep;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(_toneIcon(tone), size: 20, color: c),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${tone.label} · $detail',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: c,
                  ),
                ),
                const SizedBox(height: 2),
                Text(tone.about, style: NimitText.body),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MoonSignCard extends StatelessWidget {
  final PlanetPosition moon;
  final VoidCallback? onTap;
  const _MoonSignCard({required this.moon, this.onTap});

  @override
  Widget build(BuildContext context) {
    final sign = moon.sign;
    return NimitCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: NimitColors.water.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: Text(
              moon.symbol,
              style: _symbolStyle.copyWith(
                fontSize: 26,
                color: NimitColors.water,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Your Moon Sign', style: NimitText.caption),
                Text(sign.name, style: NimitText.title.copyWith(fontSize: 20)),
                const SizedBox(height: 6),
                const Text(
                  'Your Moon shows your emotional needs and what makes you feel at home.',
                  style: NimitText.body,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final k in sign.keywords.take(3))
                      TagChip(k, color: elementColor(sign.element)),
                  ],
                ),
              ],
            ),
          ),
          if (onTap != null)
            const Icon(Icons.chevron_right, color: NimitColors.inkMuted),
        ],
      ),
    );
  }
}

class _RisingSignCard extends StatelessWidget {
  final ZodiacSign? rising;
  final VoidCallback? onTap;
  const _RisingSignCard({required this.rising, this.onTap});

  @override
  Widget build(BuildContext context) {
    final sign = rising;
    return NimitCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: NimitColors.teal.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.north_east_rounded,
              size: 26,
              color: NimitColors.teal,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Your Rising Sign', style: NimitText.caption),
                if (sign == null) ...[
                  Text(
                    'Unknown',
                    style: NimitText.title.copyWith(fontSize: 20),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Add your birth time to your profile to reveal your Rising sign.',
                    style: NimitText.body,
                  ),
                ] else ...[
                  Text(
                    sign.name,
                    style: NimitText.title.copyWith(fontSize: 20),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Your Rising sign is the face you show the world and the first impression you make.',
                    style: NimitText.body,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final k in sign.keywords.take(3))
                        TagChip(k, color: elementColor(sign.element)),
                    ],
                  ),
                ],
              ],
            ),
          ),
          if (onTap != null)
            const Icon(Icons.chevron_right, color: NimitColors.inkMuted),
        ],
      ),
    );
  }
}

class _EventRow extends StatelessWidget {
  final DateTime date;
  final AstroEvent event;
  final VoidCallback onTap;
  const _EventRow({
    required this.date,
    required this.event,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            SizedBox(
              width: 40,
              child: Column(
                children: [
                  Text(
                    '${date.day}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: _eventColor,
                    ),
                  ),
                  Text(
                    DateFormat('EEE').format(date),
                    style: NimitText.caption,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: NimitColors.ink,
                    ),
                  ),
                  Text(
                    DateFormat('MMMM d').format(date),
                    style: NimitText.caption,
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 24,
              child: Text(
                event.glyph,
                textAlign: TextAlign.center,
                style: _symbolStyle.copyWith(fontSize: 16, color: _eventColor),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What the calendar says about one day, worked out once for the compact
/// carousel card and its detail screen.
class _AstroDayInfo {
  final AstroDay day;
  final ZodiacSign sunSign;
  late final PlanetPosition moon = day.moon;
  late final int distance = (moon.sign.index - sunSign.index) % 12;
  late final List<PlanetPosition> retro = AstroCalendarService.retrogradeOn(
    day.date,
  );
  late final bool season = day.planets.first.sign.index == sunSign.index;
  late final DayTone tone = day.toneFor(sunSign);
  late final bool isToday = () {
    final now = DateTime.now();
    return DateUtils.isSameDay(
      day.date,
      DateTime(now.year, now.month, now.day),
    );
  }();

  _AstroDayInfo(this.day, this.sunSign);

  String get dateLabel => isToday
      ? 'Today · ${DateFormat('EEEE d MMMM').format(day.date)}'
      : DateFormat('EEEE, d MMMM yyyy').format(day.date);

  String get headline {
    final house = AstrologyService.solarHouse(sunSign, moon.longitude);
    final houseText =
        'your ${AstrologyService.ordinal(house)} house of '
        '${AstrologyService.houseThemes[house - 1]}.';
    return isToday
        ? 'Today the Moon is in ${moon.sign.name}, $houseText'
        : 'The Moon is in ${moon.sign.name}, $houseText';
  }

  String get phaseLabel =>
      '${day.phaseName} · ${(day.illumination * 100).round()}% lit';
}

IconData _toneIcon(DayTone t) => switch (t) {
  DayTone.good => Icons.thumb_up_alt_outlined,
  DayTone.challenging => Icons.warning_amber_rounded,
  DayTone.neutral => Icons.remove_circle_outline,
};

/// The calendar carousel's day card: the headline with small icons for the
/// day's tone, events, solar season and retrogrades. Tap for the details.
class _AstroDayCard extends StatelessWidget {
  final AstroDay day;
  final ZodiacSign sunSign;
  const _AstroDayCard({required this.day, required this.sunSign});

  @override
  Widget build(BuildContext context) {
    final info = _AstroDayInfo(day, sunSign);
    final toneColor = _toneColor(info.tone) ?? NimitColors.goldDeep;
    Widget glyph(String text, Color color, String tip) => Tooltip(
      message: tr(tip),
      child: Padding(
        padding: const EdgeInsets.only(left: 6),
        child: Text(
          text,
          style: _symbolStyle.copyWith(fontSize: 18, color: color),
        ),
      ),
    );
    return NimitCard(
      color: info.isToday ? NimitColors.goldWash : null,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => _AstroDayScreen(day: day, sunSign: sunSign),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(info.dateLabel, style: NimitText.caption)),
              Tooltip(
                message: tr(info.tone.label),
                child: Icon(_toneIcon(info.tone), size: 20, color: toneColor),
              ),
              for (final e in day.events) glyph(e.glyph, _eventColor, e.title),
              if (info.season) glyph('☉', NimitColors.goldDeep, 'Solar season'),
              if (info.retro.isNotEmpty)
                glyph('℞', NimitColors.inkSoft, 'Retrograde'),
              const Icon(Icons.chevron_right, color: NimitColors.inkMuted),
            ],
          ),
          const SizedBox(height: 6),
          Text(info.headline, style: NimitText.section.copyWith(height: 1.4)),
          const SizedBox(height: 6),
          Text(
            info.phaseLabel,
            style: NimitText.caption.copyWith(color: NimitColors.inkSoft),
          ),
        ],
      ),
    );
  }
}

/// Everything about one calendar day: tone, events, solar season and
/// retrogrades.
class _AstroDayScreen extends StatelessWidget {
  final AstroDay day;
  final ZodiacSign sunSign;
  const _AstroDayScreen({required this.day, required this.sunSign});

  @override
  Widget build(BuildContext context) {
    final info = _AstroDayInfo(day, sunSign);
    final retro = info.retro;
    return DetailScaffold(
      title: DateFormat('d MMMM yyyy').format(day.date),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(info.dateLabel, style: NimitText.caption),
          const SizedBox(height: 6),
          Text(info.headline, style: NimitText.section.copyWith(height: 1.4)),
          const SizedBox(height: 6),
          Text(
            info.phaseLabel,
            style: NimitText.caption.copyWith(color: NimitColors.inkSoft),
          ),
          const SizedBox(height: 14),
          _ToneBox(
            tone: info.tone,
            detail: 'Moon ${AstroCalendarService.relationName(info.distance)}',
          ),
          for (final e in day.events) ...[
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TintCircle(text: e.glyph, color: _eventColor, size: 34),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        e.title,
                        style: NimitText.section.copyWith(fontSize: 15),
                      ),
                      const SizedBox(height: 2),
                      Text(e.about, style: NimitText.body),
                    ],
                  ),
                ),
              ],
            ),
          ],
          if (info.season) ...[
            const SizedBox(height: 10),
            const Text(
              'It is your solar season: the Sun is travelling through your own sign. A time to renew your intentions.',
              style: NimitText.body,
            ),
          ],
          if (retro.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'Retrograde: ${retro.map((p) => p.name).join(', ')}',
              style: NimitText.caption.copyWith(color: NimitColors.inkSoft),
            ),
          ],
        ],
      ),
    );
  }
}

class _AstroDayCell extends StatelessWidget {
  final AstroDay day;
  final DayTone tone;
  final bool today;
  final bool selected;
  final VoidCallback onTap;

  const _AstroDayCell({
    required this.day,
    required this.tone,
    required this.today,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final event = day.events.isNotEmpty;
    final dot = _toneColor(tone);
    return Padding(
      padding: const EdgeInsets.all(2),
      child: Material(
        color: event ? _eventColor.withValues(alpha: 0.10) : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: selected
              ? const BorderSide(color: NimitColors.goldDeep, width: 2)
              : today
              ? const BorderSide(color: NimitColors.goldSoft, width: 1.5)
              : BorderSide.none,
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Stack(
            children: [
              if (dot != null)
                Positioned(
                  top: 4,
                  right: 4,
                  child: Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: tone == DayTone.good ? dot : null,
                      border: tone == DayTone.good
                          ? null
                          : Border.all(
                              color: dot.withValues(alpha: 0.6),
                              width: 1,
                            ),
                    ),
                  ),
                ),
              Positioned.fill(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${day.date.day}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: today ? FontWeight.w700 : FontWeight.w500,
                        color: NimitColors.ink,
                      ),
                    ),
                    Text(
                      day.moon.sign.symbol,
                      style: _symbolStyle.copyWith(
                        fontSize: 11,
                        color: NimitColors.inkMuted,
                      ),
                    ),
                    SizedBox(
                      height: 12,
                      child: event
                          ? Text(
                              day.events.first.glyph,
                              style: _symbolStyle.copyWith(
                                fontSize: 9,
                                color: _eventColor,
                              ),
                            )
                          : null,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  final bool hollow;
  const _Legend({
    required this.color,
    required this.label,
    this.hollow = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: hollow ? null : color,
            border: hollow ? Border.all(color: color, width: 1.5) : null,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: NimitText.caption),
      ],
    );
  }
}
