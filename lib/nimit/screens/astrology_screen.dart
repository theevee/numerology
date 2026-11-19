import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import 'package:intl/intl.dart';
import '../app_state.dart';
import '../services/astrology_service.dart';
import '../services/nimit_store.dart';
import '../theme.dart';
import '../widgets/chart_wheel.dart';
import '../widgets/common.dart';
import '../widgets/save_reading.dart';

class AstrologyScreen extends StatefulWidget {
  const AstrologyScreen({super.key});

  @override
  State<AstrologyScreen> createState() => _AstrologyScreenState();
}

class _AstrologyScreenState extends State<AstrologyScreen> {
  int _tab = 0;
  final DateTime _now = DateTime.now();
  late final List<PlanetPosition> _today = AstrologyService.positionsAt(
    DateTime.utc(_now.year, _now.month, _now.day, 12),
  );

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final chart = state.chart!;
    final sun = chart.sun.sign;

    return DetailScaffold(
      title: 'Astrology',
      tabs: const ['Birth Chart', 'Transits', 'Forecast'],
      selectedTab: _tab,
      onTabChanged: (i) => setState(() => _tab = i),
      actions: [
        SaveReadingButton(
          kind: ReadingKind.astrology,
          title: 'Sun in ${sun.name}, Moon in ${chart.moon.sign.name}',
          summary: '${sun.element} sign · ${state.active!.fullName}',
        ),
      ],
      body: switch (_tab) {
        0 => _BirthChartTab(chart: chart),
        1 => _TransitsTab(today: _today, sunSign: sun, date: _now),
        _ => _ForecastTab(today: _today, chart: chart, date: _now),
      },
    );
  }
}

class _BirthChartTab extends StatelessWidget {
  final BirthChart chart;
  const _BirthChartTab({required this.chart});

  @override
  Widget build(BuildContext context) {
    final sun = chart.sun.sign;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: ChartWheel(planets: chart.planets, aspects: chart.aspects),
        ),
        const SizedBox(height: 16),
        NimitCard(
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
                    Text(
                      sun.name,
                      style: NimitText.title.copyWith(fontSize: 20),
                    ),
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
            ],
          ),
        ),
        const SectionTitle('Key Planetary Influences'),
        NimitCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Column(
            children: [
              for (final (i, p) in chart.planets.indexed) ...[
                if (i > 0) const Divider(height: 1),
                _PlanetRow(p),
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
                  Padding(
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
                      ],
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
      ],
    );
  }
}

class _PlanetRow extends StatelessWidget {
  final PlanetPosition p;
  final String? trailing;
  const _PlanetRow(this.p, {this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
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
        ],
      ),
    );
  }
}

class _TransitsTab extends StatelessWidget {
  final List<PlanetPosition> today;
  final ZodiacSign sunSign;
  final DateTime date;
  const _TransitsTab({
    required this.today,
    required this.sunSign,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        Text(
          'Sky for ${DateFormat('EEEE, MMM d').format(date)}',
          textAlign: TextAlign.center,
          style: NimitText.caption,
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: ChartWheel(
            planets: today,
            aspects: AstrologyService.aspectsBetween(today),
          ),
        ),
        const SectionTitle('Current Planet Positions'),
        NimitCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Column(
            children: [
              for (final (i, p) in today.indexed) ...[
                if (i > 0) const Divider(height: 1),
                _PlanetRow(
                  p,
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
      ],
    );
  }
}

class _ForecastTab extends StatelessWidget {
  final List<PlanetPosition> today;
  final BirthChart chart;
  final DateTime date;
  const _ForecastTab({
    required this.today,
    required this.chart,
    required this.date,
  });

  static const _verbs = {
    'Sun': 'puts the spotlight on',
    'Moon': 'stirs your feelings around',
    'Mercury': 'brings conversations and ideas about',
    'Venus': 'brings warmth and ease to',
    'Mars': 'fires up your drive for',
    'Jupiter': 'expands opportunities in',
    'Saturn': 'asks for patience and structure in',
  };

  @override
  Widget build(BuildContext context) {
    final sun = chart.sun.sign;
    final moonToday = today[1];
    final moonHouse = AstrologyService.solarHouse(sun, moonToday.longitude);
    final returnSoon = today.first.sign.index == sun.index;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        NimitCard(
          color: NimitColors.goldWash,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${sun.name} · ${DateFormat('MMMM d').format(date)}',
                style: NimitText.caption,
              ),
              const SizedBox(height: 6),
              Text(
                'Today the Moon is in ${moonToday.sign.name}, '
                'your ${AstrologyService.ordinal(moonHouse)} house of '
                '${AstrologyService.houseThemes[moonHouse - 1]}.',
                style: NimitText.section.copyWith(height: 1.4),
              ),
              if (returnSoon) ...[
                const SizedBox(height: 8),
                const Text(
                  'It is your solar season: the Sun is travelling through your own sign. A time to renew your intentions.',
                  style: NimitText.body,
                ),
              ],
            ],
          ),
        ),
        const SectionTitle('This Season'),
        for (final p in today.where((p) => p.name != 'Moon'))
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: NimitCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TintCircle(
                    text: p.symbol,
                    color: elementColor(p.sign.element),
                  ),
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
                        Text(() {
                          final h = AstrologyService.solarHouse(
                            sun,
                            p.longitude,
                          );
                          return '${p.name} ${_verbs[p.name]} '
                              '${AstrologyService.houseThemes[h - 1]} '
                              '(your ${AstrologyService.ordinal(h)} house).';
                        }(), style: NimitText.body),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
