import 'dart:math' as math;
import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import 'package:numerology/nimit/l10n/l10n.dart';
import 'package:intl/intl.dart';
import '../screens/bazi_screen.dart'
    show BaziAnalysisView, ElementBars, ElementCycle, PillarCard, colorOf;
import '../screens/bazi_pillar_screen.dart';
import '../../models/numerology_models.dart';
import '../app_state.dart';
import '../services/bazi_reading.dart';
import '../services/bazi_service.dart';
import '../theme.dart';
import 'common.dart';
import 'guidance_carousel.dart';
import 'guidance_slides.dart';

String _joinAnd(List<String> items) {
  if (items.length <= 1) return items.join();
  return '${items.sublist(0, items.length - 1).join(', ')} and ${items.last}';
}

/// Tabs shared by the BaZi screen and the BaZi calculator.
const baziTabs = ['Overview', 'Calendar', 'Advanced'];

/// Content for one of [baziTabs].
class BaziTabContent extends StatelessWidget {
  final int tab;
  final BaziChart chart;
  final DateTime birth;
  final String hourNote;
  final bool? male;
  final ValueChanged<bool> onGender;

  /// Day to select when the Calendar tab opens.
  final DateTime? calendarDate;

  const BaziTabContent({
    super.key,
    required this.tab,
    this.calendarDate,
    required this.chart,
    required this.birth,
    required this.hourNote,
    required this.male,
    required this.onGender,
  });

  @override
  Widget build(BuildContext context) => switch (tab) {
    0 => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BaziPillarsView(chart: chart, hourNote: hourNote, elements: false),
        BaziCycleStrips(
          chart: chart,
          birth: birth,
          male: male,
          onGender: onGender,
        ),
        BaziAnalysisView(chart: chart),
      ],
    ),
    1 => NoblemanCalendar(
      dayMaster: chart.dayMaster,
      initialDate: calendarDate,
      chart: chart,
      birth: birth,
    ),
    _ => _BaziAdvanced(
      chart: chart,
      birth: birth,
      male: male,
      onGender: onGender,
    ),
  };
}

/// The Advanced tab: element strength and the luck cycles, as sub-tabs.
class _BaziAdvanced extends StatefulWidget {
  final BaziChart chart;
  final DateTime birth;
  final bool? male;
  final ValueChanged<bool> onGender;
  const _BaziAdvanced({
    required this.chart,
    required this.birth,
    required this.male,
    required this.onGender,
  });

  @override
  State<_BaziAdvanced> createState() => _BaziAdvancedState();
}

class _BaziAdvancedState extends State<_BaziAdvanced> {
  int _section = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        UnderlineTabs(
          labels: const ['Cycles', 'Strength'],
          selected: _section,
          onChanged: (i) => setState(() => _section = i),
        ),
        if (_section == 0)
          BaziCyclesView(
            birth: widget.birth,
            chart: widget.chart,
            male: widget.male,
            onGender: widget.onGender,
          )
        else
          BaziElementsView(chart: widget.chart),
      ],
    );
  }
}

/// The Four Pillars with the element strength analysis below.
class BaziPillarsView extends StatelessWidget {
  final BaziChart chart;
  final String hourNote;

  /// Whether to show the element strength analysis below the pillars.
  final bool elements;
  const BaziPillarsView({
    super.key,
    required this.chart,
    required this.hourNote,
    this.elements = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('Four Pillars'),
        Row(
          children: [
            PillarCard(label: 'Hour', pillar: chart.hour),
            const SizedBox(width: 8),
            PillarCard(label: 'Day', pillar: chart.day, highlight: true),
            const SizedBox(width: 8),
            PillarCard(label: 'Month', pillar: chart.month),
            const SizedBox(width: 8),
            PillarCard(label: 'Year', pillar: chart.year),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          '$hourNote The highlighted Day stem is the Day Master.',
          style: NimitText.caption,
          textAlign: TextAlign.center,
        ),
        if (elements) BaziElementsView(chart: chart),
      ],
    );
  }
}

/// A small stacked stem/branch tile in the elements' colours.
class PillarChars extends StatelessWidget {
  final Pillar pillar;
  final double size;
  final bool highlight;
  const PillarChars(
    this.pillar, {
    super.key,
    this.size = 46,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      padding: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        color: highlight ? NimitColors.goldWash : NimitColors.creamDeep,
        borderRadius: BorderRadius.circular(12),
        border: highlight ? Border.all(color: NimitColors.goldSoft) : null,
      ),
      child: Column(
        children: [
          Text(
            pillar.stem.char,
            style: TextStyle(
              fontSize: size * 0.4,
              height: 1.15,
              color: colorOf(pillar.stem.element),
            ),
          ),
          Text(
            pillar.branch.char,
            style: TextStyle(
              fontSize: size * 0.4,
              height: 1.15,
              color: colorOf(pillar.branch.element),
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------ Cycles

/// The solar (Li Chun) year that [now] falls in.
int baziSolarYear(DateTime now) {
  final thisYear = BaziService.chartFor(now).year;
  return thisYear.stem.index == (now.year - 4) % 10 ? now.year : now.year - 1;
}

/// Overview strips: ten-year luck pillars and annual pillars, each scrolled
/// to the current one, each opening its full reading.
class BaziCycleStrips extends StatelessWidget {
  final BaziChart chart;
  final DateTime birth;
  final bool? male;
  final ValueChanged<bool> onGender;

  const BaziCycleStrips({
    super.key,
    required this.chart,
    required this.birth,
    required this.male,
    required this.onGender,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final solarYear = baziSolarYear(now);
    final firstYear = birth.year;
    final lastYear = solarYear + 15;
    final years = [for (var y = firstYear; y <= lastYear; y++) y];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('Luck Cycles'),
        if (male == null)
          NimitCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Choose a gender to see the ten-year luck pillars.',
                  style: NimitText.body,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    for (final (label, value) in [
                      ('Male', true),
                      ('Female', false),
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(label),
                          selected: false,
                          onSelected: (_) => onGender(value),
                          selectedColor: NimitColors.goldWash,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          )
        else
          Builder(
            builder: (context) {
              final luck = BaziService.luckCycles(birth, chart, male: male!);
              final current = luck.at(now.year);
              return _CycleStrip(
                key: ValueKey('luck-$male'),
                current: current == null ? 0 : luck.pillars.indexOf(current),
                items: [
                  for (final p in luck.pillars)
                    _CycleItem(
                      label: 'Age ${p.startAge}–${p.endAge}',
                      sub: '${p.startYear}–${p.endYear}',
                      reading: PillarReading(p.pillar, chart, annual: false),
                      screenTitle: 'Luck Pillar',
                      period:
                          'Age ${p.startAge}–${p.endAge} · ${p.startYear}–${p.endYear}',
                      current: p == current,
                    ),
                ],
              );
            },
          ),
        const SectionTitle('Year Cycles'),
        _CycleStrip(
          current: years.indexOf(solarYear),
          items: [
            for (final y in years)
              _CycleItem(
                label: '$y',
                sub: y == solarYear ? 'This year' : 'Age ${y - birth.year}',
                reading: PillarReading(
                  BaziService.yearPillar(y),
                  chart,
                  annual: true,
                ),
                screenTitle: '$y Annual Pillar',
                period: 'Age ${y - birth.year} · from Li Chun, 4 Feb $y',
                current: y == solarYear,
              ),
          ],
        ),
      ],
    );
  }
}

class _CycleItem {
  final String label;
  final String sub;
  final PillarReading reading;
  final String screenTitle;
  final String period;
  final bool current;

  const _CycleItem({
    required this.label,
    required this.sub,
    required this.reading,
    required this.screenTitle,
    required this.period,
    required this.current,
  });
}

/// A horizontal list of pillar tiles that opens scrolled to [current].
class _CycleStrip extends StatefulWidget {
  final List<_CycleItem> items;
  final int current;
  const _CycleStrip({super.key, required this.items, required this.current});

  @override
  State<_CycleStrip> createState() => _CycleStripState();
}

class _CycleStripState extends State<_CycleStrip> {
  static const _width = 92.0;
  static const _gap = 8.0;
  ScrollController? _controller;

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _controller ??= ScrollController(
          initialScrollOffset: math.max(
            0,
            widget.current * (_width + _gap) -
                (constraints.maxWidth - _width) / 2,
          ),
        );
        return SizedBox(
          height: 168,
          child: ListView.separated(
            controller: _controller,
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: widget.items.length,
            separatorBuilder: (_, _) => const SizedBox(width: _gap),
            itemBuilder: (context, i) =>
                _CycleTile(item: widget.items[i], width: _width),
          ),
        );
      },
    );
  }
}

class _CycleTile extends StatelessWidget {
  final _CycleItem item;
  final double width;
  const _CycleTile({required this.item, required this.width});

  @override
  Widget build(BuildContext context) {
    final r = item.reading;
    final p = r.pillar;
    final tone = r.tone;
    final radius = BorderRadius.circular(16);
    return SizedBox(
      width: width,
      child: Material(
        color: item.current ? NimitColors.goldWash : NimitColors.card,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: () => BaziPillarScreen.open(
            context,
            reading: r,
            title: item.screenTitle,
            period: item.period,
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(6, 10, 6, 8),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: item.current ? NimitColors.gold : NimitColors.border,
                width: item.current ? 1.5 : 1,
              ),
            ),
            child: Column(
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    item.label,
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: item.current
                          ? NimitColors.goldDeep
                          : NimitColors.ink,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                PillarChars(p, size: 42, highlight: item.current),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    item.sub,
                    maxLines: 1,
                    style: NimitText.caption.copyWith(fontSize: 11),
                  ),
                ),
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: toneColor(tone),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          tone,
                          maxLines: 1,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: toneColor(tone),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Ten-year luck pillars and the coming annual pillars.
class BaziCyclesView extends StatelessWidget {
  final DateTime birth;
  final BaziChart chart;
  final bool? male;
  final ValueChanged<bool> onGender;

  const BaziCyclesView({
    super.key,
    required this.birth,
    required this.chart,
    required this.male,
    required this.onGender,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final dm = chart.dayMaster.element;
    final fav = chart.favourableElements;
    final solarYear = baziSolarYear(now);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('Gender'),
        Row(
          children: [
            for (final (label, value) in [('Male', true), ('Female', false)])
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(label),
                  selected: male == value,
                  onSelected: (_) => onGender(value),
                  selectedColor: NimitColors.goldWash,
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Luck pillars run forward or backward depending on gender and the year stem.',
          style: NimitText.caption,
        ),
        if (male == null)
          const Padding(
            padding: EdgeInsets.only(top: 14),
            child: NimitCard(
              child: Text(
                'Choose a gender to see the ten-year luck pillars.',
                style: NimitText.body,
              ),
            ),
          )
        else
          ..._luck(
            BaziService.luckCycles(birth, chart, male: male!),
            now,
            dm,
            fav,
          ),
        const SectionTitle('Annual Pillars'),
        NimitCard(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Column(
            children: [
              for (var i = 0; i < 6; i++) ...[
                if (i > 0) const Divider(height: 1),
                _CycleRow(
                  pillar: BaziService.yearPillar(solarYear + i),
                  title: '${solarYear + i}${i == 0 ? ' · This year' : ''}',
                  chart: chart,
                  annual: true,
                  screenTitle: '${solarYear + i} Annual Pillar',
                  period:
                      'Age ${solarYear + i - birth.year} · from Li Chun, 4 Feb ${solarYear + i}',
                  current: i == 0,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Each solar year begins at Li Chun, around 4 February.',
          style: NimitText.caption,
        ),
      ],
    );
  }

  List<Widget> _luck(
    LuckCycles luck,
    DateTime now,
    WuXing dm,
    List<WuXing> fav,
  ) {
    final current = luck.at(now.year);
    return [
      const SectionTitle('Ten-Year Luck Pillars'),
      NimitCard(
        color: NimitColors.goldWash,
        child: Text(
          'Your luck pillars step ${luck.forward ? 'forward' : 'backward'} from the month pillar '
          '${chart.month.chars}. The first begins around age ${luck.startAge}, '
          'then each lasts ten years.',
          style: NimitText.body,
        ),
      ),
      const SizedBox(height: 10),
      NimitCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: Column(
          children: [
            for (final (i, p) in luck.pillars.indexed) ...[
              if (i > 0) const Divider(height: 1),
              _CycleRow(
                pillar: p.pillar,
                title:
                    'Age ${p.startAge}–${p.endAge} · ${p.startYear}–${p.endYear}'
                    '${p == current ? ' · Now' : ''}',
                chart: chart,
                annual: false,
                screenTitle: 'Luck Pillar',
                period:
                    'Age ${p.startAge}–${p.endAge} · ${p.startYear}–${p.endYear}',
                current: p == current,
              ),
            ],
          ],
        ),
      ),
    ];
  }
}

class _CycleRow extends StatelessWidget {
  final Pillar pillar;
  final String title;
  final BaziChart chart;
  final bool annual;
  final String screenTitle;
  final String period;
  final bool current;

  const _CycleRow({
    required this.pillar,
    required this.title,
    required this.chart,
    required this.annual,
    required this.screenTitle,
    required this.period,
    this.current = false,
  });

  @override
  Widget build(BuildContext context) {
    final reading = PillarReading(pillar, chart, annual: annual);
    final stemEl = pillar.stem.element;
    final tone = reading.tone;

    return InkWell(
      onTap: () => BaziPillarScreen.open(
        context,
        reading: reading,
        title: screenTitle,
        period: period,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            PillarChars(pillar, highlight: current),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: current ? FontWeight.w700 : FontWeight.w600,
                      color: NimitColors.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${pillar.stem.polarity} ${stemEl.label} ${pillar.branch.animal} · '
                    '${reading.stemGod.label}',
                    style: NimitText.caption,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            TagChip(tone, color: toneColor(tone)),
            const Icon(Icons.chevron_right, color: NimitColors.inkMuted),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Elements

class BaziElementsView extends StatelessWidget {
  final BaziChart chart;
  const BaziElementsView({super.key, required this.chart});

  @override
  Widget build(BuildContext context) {
    final dm = chart.dayMaster;
    final counts = chart.elementCounts;
    final missing = chart.missingElements;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('Day Master Strength'),
        _StrengthCard(chart: chart),
        const SectionTitle('Season Strength'),
        _SeasonTable(chart: chart),
        const SectionTitle('Element Balance'),
        NimitCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [ElementBars(percents: chart.elementPercents)],
          ),
        ),
        const SizedBox(height: 12),
        NimitCard(
          child: Column(
            children: [
              const Text('The Five Elements Cycle', style: NimitText.section),
              const SizedBox(height: 4),
              const Text(
                'Outer arrows nourish · inner lines restrain',
                style: NimitText.caption,
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 220,
                child: ElementCycle(counts: counts, dayMaster: dm.element),
              ),
            ],
          ),
        ),
        const SectionTitle('Favourable Elements'),
        NimitCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final e in chart.favourableElements)
                    TagChip('${e.hanzi} ${e.label}', color: colorOf(e)),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'Colours: ${chart.favourableElements.map((e) => e.colors).join(' · ')}\n'
                'Directions: ${chart.favourableElements.map((e) => e.direction).join(', ')}',
                style: NimitText.caption.copyWith(height: 1.5),
              ),
              if (missing.isNotEmpty) ...[
                const SizedBox(height: 10),
                Text(
                  'Missing: ${_joinAnd(missing.map((e) => e.label).toList())}.',
                  style: NimitText.body,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

String _seasonName(WuXing season) => season == WuXing.earth
    ? 'an Earth month (the turn between seasons)'
    : 'a ${season.season} month';

class _StrengthCard extends StatelessWidget {
  final BaziChart chart;
  const _StrengthCard({required this.chart});

  @override
  Widget build(BuildContext context) {
    final dm = chart.dayMaster;
    final m = chart.month.branch;
    final state = chart.seasonState(dm.element);
    final pct = (chart.supportRatio * 100).round();
    final strong = chart.isStrong;
    final color = strong ? NimitColors.jade : NimitColors.amber;

    return NimitCard(
      color: NimitColors.goldWash,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              TintCircle(text: dm.char, color: colorOf(dm.element)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '${dm.polarity} ${dm.element.label} Day Master',
                  style: NimitText.section,
                ),
              ),
              TagChip(strong ? 'Strong' : 'Weak', color: color),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: chart.supportRatio,
                    minHeight: 10,
                    color: color,
                    backgroundColor: NimitColors.creamDeep,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '$pct% support',
                style: NimitText.caption.copyWith(color: NimitColors.inkSoft),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            tr(
              'Born in {season} ({branch}), when {ruler} rules. Your {dm} is '
              '{state}: {meaning}, so it {verb} the month\'s support ({tag}).',
              {
                'season': tr(_seasonName(chart.seasonElement)),
                'branch': '${m.char} ${tr(m.animal)}',
                'ruler': tr(chart.seasonElement.label),
                'dm': tr(dm.element.label),
                'state': '${state.hanzi} ${tr(state.label)}',
                'meaning': tr(state.meaning),
                'verb': tr(chart.dayMasterInSeason ? 'has' : 'lacks'),
                'tag': chart.dayMasterInSeason ? '得令' : '失令',
              },
            ),
            style: NimitText.body,
          ),
          if (chart.dayMasterRoot case final root?) ...[
            const SizedBox(height: 8),
            Text(
              tr(
                'It is rooted (得地) in the {pillar} branch {branch}, which holds its own element.',
                {
                  'pillar': tr(root.label),
                  'branch': '${root.branch.char} ${tr(root.branch.animal)}',
                },
              ),
              style: NimitText.body,
            ),
          ],
          const SizedBox(height: 8),
          Text(
            strong
                ? 'Overall the Day Master is strong and benefits from elements that drain or channel it.'
                : 'Overall the Day Master is weak and benefits from elements that feed and support it.',
            style: NimitText.body,
          ),
        ],
      ),
    );
  }
}

class _SeasonTable extends StatelessWidget {
  final BaziChart chart;
  const _SeasonTable({required this.chart});

  @override
  Widget build(BuildContext context) {
    final percents = chart.elementPercents;
    final dm = chart.dayMaster.element;
    final order = [...WuXing.values]
      ..sort(
        (a, b) =>
            chart.seasonState(a).index.compareTo(chart.seasonState(b).index),
      );
    return NimitCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Column(
        children: [
          for (final e in order)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                children: [
                  TintCircle(text: e.hanzi, color: colorOf(e), size: 34),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${e.label}${e == dm ? ' · Day Master' : ''}',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: e == dm ? FontWeight.w700 : FontWeight.w500,
                        color: NimitColors.ink,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 96,
                    child: Text(
                      '${chart.seasonState(e).hanzi} ${chart.seasonState(e).label}',
                      style: NimitText.caption.copyWith(
                        color: NimitColors.inkSoft,
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 38,
                    child: Text(
                      '${percents[e]}%',
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: NimitColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- Calendar

/// Month calendar marking Nobleman (天乙贵人) days for a Day Master.
class NoblemanCalendar extends StatefulWidget {
  final Stem dayMaster;

  /// Day selected when the calendar opens; today when null.
  final DateTime? initialDate;

  /// With the chart and birth date, the day card leads a day / month / year
  /// carousel.
  final BaziChart? chart;
  final DateTime? birth;
  const NoblemanCalendar({
    super.key,
    required this.dayMaster,
    this.initialDate,
    this.chart,
    this.birth,
  });

  @override
  State<NoblemanCalendar> createState() => _NoblemanCalendarState();
}

class _NoblemanCalendarState extends State<NoblemanCalendar> {
  late DateTime _month;
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    final d = widget.initialDate ?? DateTime.now();
    _month = DateTime(d.year, d.month);
    _selected = DateTime(d.year, d.month, d.day);
  }

  void _shift(int months) => setState(() {
    _month = DateTime(_month.year, _month.month + months);
  });

  bool _noble(DateTime d) => BaziService.isNoblemanDay(d, widget.dayMaster);

  /// Year and solar-month pillars in force during [_month], e.g.
  /// "丙午 year · 己亥 → 庚子 from 7th".
  String _monthEnergy() {
    final days = DateUtils.getDaysInMonth(_month.year, _month.month);
    final charts = [
      for (var d = 1; d <= days; d++)
        BaziService.chartFor(DateTime(_month.year, _month.month, d)),
    ];
    String part(Pillar p) => '${p.chars} ${p.stem.element.label}';
    final first = charts.first;
    final change = charts.indexWhere((c) => c.month.chars != first.month.chars);
    final yearChange = charts.indexWhere(
      (c) => c.year.chars != first.year.chars,
    );
    final year = yearChange < 0
        ? '${part(first.year)} year'
        : '${first.year.chars} → ${part(charts[yearChange].year)} year';
    final month = change < 0
        ? '${part(first.month)} month'
        : '${first.month.chars} → ${part(charts[change].month)} month from ${change + 1} ${DateFormat('MMM').format(_month)}';
    return '$year · $month';
  }

  @override
  Widget build(BuildContext context) {
    final dm = widget.dayMaster;
    final today = DateUtils.dateOnly(DateTime.now());
    final daysInMonth = DateUtils.getDaysInMonth(_month.year, _month.month);
    final lead = (DateTime(_month.year, _month.month).weekday - 1) % 7;
    final upcoming = [
      for (var i = 0; i < 60; i++) today.add(Duration(days: i)),
    ].where(_noble).take(4).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.chart != null && widget.birth != null)
          GuidanceCarousel(
            day: _selected,
            slides: baziSlides(
              context,
              widget.chart!,
              widget.birth!,
              _selected,
            ),
            dayCard: _DayDetail(
              date: _selected,
              dayMaster: dm,
              noble: _noble(_selected),
            ),
          )
        else
          _DayDetail(date: _selected, dayMaster: dm, noble: _noble(_selected)),
        const SizedBox(height: 12),
        NimitCard(
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 12),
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
                    child: Column(
                      children: [
                        Text(
                          DateFormat('MMMM yyyy').format(_month),
                          textAlign: TextAlign.center,
                          style: NimitText.section,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _monthEnergy(),
                          textAlign: TextAlign.center,
                          style: NimitText.caption,
                        ),
                      ],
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
                childAspectRatio: 0.82,
                children: [
                  for (var i = 0; i < lead; i++) const SizedBox(),
                  for (var day = 1; day <= daysInMonth; day++)
                    _DayCell(
                      date: DateTime(_month.year, _month.month, day),
                      noble: _noble(DateTime(_month.year, _month.month, day)),
                      today: DateTime(_month.year, _month.month, day) == today,
                      selected:
                          DateTime(_month.year, _month.month, day) == _selected,
                      onTap: () => setState(
                        () => _selected = DateTime(
                          _month.year,
                          _month.month,
                          day,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: const BoxDecoration(
                      color: NimitColors.gold,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text('Nobleman day', style: NimitText.caption),
                ],
              ),
            ],
          ),
        ),
        if (upcoming.isNotEmpty) ...[
          const SectionTitle('Nobleman Days'),
          NimitCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: Column(
              children: [
                for (final (i, d) in upcoming.indexed) ...[
                  if (i > 0) const Divider(height: 1),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    leading: const Icon(
                      Icons.star_rounded,
                      color: NimitColors.gold,
                    ),
                    title: Text(
                      d == today
                          ? 'Today'
                          : DateFormat('EEEE, MMM d').format(d),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: NimitColors.ink,
                      ),
                    ),
                    trailing: Text(
                      '${BaziService.dayPillar(d).chars} ${BaziService.dayPillar(d).branch.animal}',
                      style: NimitText.caption,
                    ),
                    onTap: () => setState(() {
                      _selected = d;
                      _month = DateTime(d.year, d.month);
                    }),
                  ),
                ],
              ],
            ),
          ),
        ],
        _NoblePeople(dayMaster: dm),
      ],
    );
  }
}

/// Saved profiles whose chart holds one of the Day Master's Nobleman
/// branches: the people most likely to help.
class _NoblePeople extends StatelessWidget {
  final Stem dayMaster;
  const _NoblePeople({required this.dayMaster});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final noble = BaziService.noblemanBranches(dayMaster);
    final people = <(NumerologyProfile, List<(String, Branch)>)>[];
    for (final p in state.profiles) {
      if (p.id == state.active?.id) continue;
      final c = BaziService.chartFor(p.birthDate, hour: p.birthHour);
      final hits = [
        for (final (label, pillar) in [
          ('Year', c.year),
          ('Month', c.month),
          ('Day', c.day),
          if (c.hour != null) ('Hour', c.hour!),
        ])
          if (noble.any((n) => n.index == pillar.branch.index))
            (label, pillar.branch),
      ];
      if (hits.isNotEmpty) people.add((p, hits));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('People who are your Nobleman'),
        NimitCard(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Saved profiles whose chart holds your Nobleman sign:',
                style: NimitText.caption,
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final b in noble)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: NimitColors.gold.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            '${b.char} ',
                            style: const TextStyle(
                              color: NimitColors.gold,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(b.animal, style: NimitText.caption),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              if (people.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    'None of your saved profiles has your Nobleman sign yet. Add family and friends to find yours.',
                    style: NimitText.body,
                  ),
                )
              else
                for (final (i, (p, hits)) in people.indexed) ...[
                  if (i > 0) const Divider(height: 1),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    leading: const Icon(
                      Icons.person_rounded,
                      color: NimitColors.gold,
                    ),
                    title: Text(
                      p.fullName,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: NimitColors.ink,
                      ),
                    ),
                    subtitle: Wrap(
                      spacing: 10,
                      children: [
                        for (final (label, b) in hits)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(label, style: NimitText.caption),
                              Text(' ${b.char} ', style: NimitText.caption),
                              Text(b.animal, style: NimitText.caption),
                            ],
                          ),
                      ],
                    ),
                  ),
                ],
            ],
          ),
        ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  final DateTime date;
  final bool noble;
  final bool today;
  final bool selected;
  final VoidCallback onTap;

  const _DayCell({
    required this.date,
    required this.noble,
    required this.today,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final pillar = BaziService.dayPillar(date);
    final fg = noble ? Colors.white : NimitColors.ink;
    return Padding(
      padding: const EdgeInsets.all(2),
      child: Material(
        color: noble ? NimitColors.gold : Colors.transparent,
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
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${date.day}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: noble || today
                      ? FontWeight.w700
                      : FontWeight.w500,
                  color: fg,
                ),
              ),
              Text(
                pillar.branch.char,
                style: TextStyle(
                  fontSize: 10.5,
                  color: noble
                      ? Colors.white.withValues(alpha: 0.9)
                      : NimitColors.inkMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayDetail extends StatelessWidget {
  final DateTime date;
  final Stem dayMaster;
  final bool noble;

  const _DayDetail({
    required this.date,
    required this.dayMaster,
    required this.noble,
  });

  @override
  Widget build(BuildContext context) {
    // Year and month follow the solar calendar (Li Chun, solar terms).
    final chart = BaziService.chartFor(date);
    final pillars = [chart.year, chart.month, chart.day];
    return NimitCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Text(
                  DateFormat('EEEE, d MMMM yyyy').format(date),
                  style: NimitText.section,
                ),
              ),
              // Nobleman days get a star next to the date.
              if (noble) ...[
                const SizedBox(width: 6),
                const Tooltip(
                  message: 'Nobleman day',
                  child: Icon(
                    Icons.star_rounded,
                    color: NimitColors.gold,
                    size: 22,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final p in pillars)
                Expanded(
                  child: _EnergyColumn(
                    pillar: p,
                    dayMaster: dayMaster,
                    highlight: noble && p.label == 'Day',
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One pillar of the date's energy: characters, element and its relation
/// to the Day Master.
class _EnergyColumn extends StatelessWidget {
  final Pillar pillar;
  final Stem dayMaster;
  final bool highlight;

  const _EnergyColumn({
    required this.pillar,
    required this.dayMaster,
    required this.highlight,
  });

  @override
  Widget build(BuildContext context) {
    final p = pillar;
    final relation = relationTo(p.stem.element, dayMaster.element);
    return Column(
      children: [
        Text(
          p.label.toUpperCase(),
          style: NimitText.caption.copyWith(
            fontSize: 10.5,
            letterSpacing: 1.2,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        PillarChars(p, size: 36, highlight: highlight),
        const SizedBox(height: 4),
        Text(
          '${p.stem.polarity} ${p.stem.element.label}',
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: colorOf(p.stem.element),
          ),
        ),
        Text(
          relation,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: NimitText.caption.copyWith(fontSize: 11.5),
        ),
      ],
    );
  }
}
