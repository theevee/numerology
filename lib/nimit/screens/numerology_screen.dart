import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import 'package:numerology/nimit/l10n/l10n.dart';
import 'package:intl/intl.dart';
import '../../constants/numerology_interpretations.dart';
import '../../services/numerology_calculator.dart';
import '../../models/numerology_models.dart';
import '../app_state.dart';
import '../services/cycle_insights.dart';
import '../services/guidance_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/cycle_insight_view.dart';
import '../widgets/guidance_carousel.dart';
import 'advanced_tab.dart';
import 'cycle_detail_screen.dart';
import 'daily_guidance_screen.dart';
import 'karmic_detail_screen.dart';

class NumerologyScreen extends StatefulWidget {
  final int initialTab;
  const NumerologyScreen({super.key, this.initialTab = 0});

  @override
  State<NumerologyScreen> createState() => _NumerologyScreenState();
}

class _NumerologyScreenState extends State<NumerologyScreen> {
  late int _tab = widget.initialTab;

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: 'Numerology',
      tabs: const ['Overview', 'Calendar', 'Advanced'],
      selectedTab: _tab,
      onTabChanged: (i) => setState(() => _tab = i),
      body: switch (_tab) {
        0 => const _LifePathTab(),
        1 => const _CalendarTab(),
        _ => const AdvancedTab(),
      },
    );
  }
}

NumberMeaning _meaningOf(int n) => NumerologyInterpretations.meaningOf(n);

/// One of the person's core numbers and how to describe it.
class CoreNumber {
  final String label;
  final String about;
  final int number;
  final String Function(NumberMeaning m) describe;
  final Color color;
  const CoreNumber(
    this.label,
    this.about,
    this.number,
    this.describe,
    this.color,
  );
}

List<CoreNumber> _coreNumbers(FullNumerologyReport r) => [
  CoreNumber(
    'Life Path',
    'Your path and purpose in this life',
    r.lifePath.number,
    (m) => m.lifePathDescription,
    NimitColors.gold,
  ),
  CoreNumber(
    'Destiny',
    'What you are here to achieve',
    r.destiny.number,
    (m) => m.destinyDescription,
    NimitColors.teal,
  ),
  CoreNumber(
    'Soul Urge',
    'What your heart truly desires',
    r.soulUrge.number,
    (m) => m.soulUrgeDescription,
    NimitColors.rose,
  ),
  CoreNumber(
    'Personality',
    'How others see you at first',
    r.personality.number,
    (m) => m.personalityDescription,
    NimitColors.violet,
  ),
  CoreNumber(
    'Birthday',
    'A special gift from your birth day',
    r.birthdayNumber,
    (m) => m.birthdayDescription,
    NimitColors.amber,
  ),
  CoreNumber(
    'Attitude',
    'How you meet new people and situations',
    r.attitudeNumber,
    (m) => _attitudeText[m.number] ?? m.personalityDescription,
    NimitColors.fire,
  ),
  CoreNumber(
    'Maturity',
    'Who you grow into in later life',
    r.maturityNumber,
    (m) => m.lifePathDescription,
    NimitColors.jade,
  ),
];

/// Attitude (Sun) number: month + day, reduced to 1–9.
const Map<int, String> _attitudeText = {
  1: 'You meet life head-on. In new situations you take charge, decide quickly and prefer to lead rather than wait. Others see you as confident and independent; watch that it does not come across as impatient or bossy.',
  2: 'You approach life gently and cooperatively. You read the room first, look for harmony and put others at ease. People find you warm and tactful; just make sure your own needs are heard too.',
  3: 'You greet the world with optimism and charm. Conversation, humour and creativity come easily, and you lift the mood wherever you go. Keep your focus so the sparkle turns into results.',
  4: 'You are steady, practical and dependable. You like to understand the plan before you act, and others trust you to follow through. Stay open to change so caution does not become rigidity.',
  5: 'You are curious, adaptable and quick to say yes to something new. Variety energises you and you handle surprises well. Give yourself enough structure that restlessness does not scatter your energy.',
  6: 'You lead with care. Your first instinct is to help, protect and make things comfortable for others, and people come to you for support. Remember to look after yourself as kindly as you look after everyone else.',
  7: 'You observe before you engage. Thoughtful and a little reserved at first, you want to understand what lies beneath the surface. Once trust is built, others discover your depth and insight.',
  8: 'You carry natural authority. You size up situations quickly, think in terms of goals and results, and others often see you as capable and ambitious. Balance strength with warmth so people feel included.',
  9: 'You meet life with a broad, compassionate outlook. You are tolerant, generous and see the bigger picture, so people of all kinds feel accepted by you. Let go gracefully of what no longer serves you.',
};

void _openCore(BuildContext context, CoreNumber c) {
  Navigator.of(
    context,
  ).push(MaterialPageRoute(builder: (_) => CoreNumberScreen(core: c)));
}

// ---------------------------------------------------------------- Life Path

class _LifePathTab extends StatelessWidget {
  const _LifePathTab();

  @override
  Widget build(BuildContext context) {
    final r = AppScope.of(context).report!;
    final cores = _coreNumbers(r);
    final lifePath = cores.first;
    final m = _meaningOf(lifePath.number);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        NimitCard(
          onTap: () => _openCore(context, lifePath),
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
          child: Column(
            children: [
              Text(
                'Your Life Path Number',
                style: NimitText.section.copyWith(fontSize: 16),
              ),
              const SizedBox(height: 18),
              _NumberRing(number: lifePath.number),
              const SizedBox(height: 16),
              Text(
                m.archetype,
                style: const TextStyle(
                  fontFamily: kSerif,
                  fontFamilyFallback: kSerifFallback,
                  fontSize: 22,
                  color: NimitColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                m.title,
                style: NimitText.caption,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 14),
              Text(
                m.lifePathDescription,
                style: NimitText.body,
                textAlign: TextAlign.center,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 12),
              const Text(
                'Tap for details →',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: NimitColors.goldDeep,
                ),
              ),
            ],
          ),
        ),
        const SectionTitle('Core Numbers'),
        // Two cards per row, each pair as tall as its taller card.
        for (var i = 1; i < cores.length; i += 2) ...[
          if (i > 1) const SizedBox(height: 10),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: _CoreCard(core: cores[i])),
                const SizedBox(width: 10),
                Expanded(
                  child: i + 1 < cores.length
                      ? _CoreCard(core: cores[i + 1])
                      : const SizedBox(),
                ),
              ],
            ),
          ),
        ],
        const SectionTitle('Karmic Lessons'),
        NimitCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (r.karmicLessons.isEmpty)
                const Text(
                  'Every number from 1 to 9 appears in your name, so there are no missing-number lessons.',
                  style: NimitText.body,
                )
              else ...[
                KarmicNumberRow(numbers: r.karmicLessons),
                const SizedBox(height: 10),
                const Text(
                  'Missing from your name: qualities you are here to learn. Tap a number to learn more.',
                  style: NimitText.caption,
                ),
              ],
              if (r.karmicDebts.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text('Karmic Debts', style: NimitText.section),
                const SizedBox(height: 10),
                KarmicDebtList(debts: r.karmicDebts),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _CoreCard extends StatelessWidget {
  final CoreNumber core;
  const _CoreCard({required this.core});

  @override
  Widget build(BuildContext context) {
    final m = _meaningOf(core.number);
    return NimitCard(
      onTap: () => _openCore(context, core),
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              TintCircle(text: '${core.number}', color: core.color, size: 42),
              const Spacer(),
              const Icon(Icons.chevron_right, color: NimitColors.inkMuted),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            core.label,
            style: const TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: NimitColors.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            m.archetype,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12.5, color: core.color),
          ),
          const SizedBox(height: 4),
          Text(
            core.about,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: NimitText.caption,
          ),
        ],
      ),
    );
  }
}

/// Full meaning of one core number.
class CoreNumberScreen extends StatelessWidget {
  final CoreNumber core;
  const CoreNumberScreen({super.key, required this.core});

  @override
  Widget build(BuildContext context) {
    final m = _meaningOf(core.number);
    return DetailScaffold(
      title: core.label,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          NimitCard(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
            child: Column(
              children: [
                Text(
                  'Your ${core.label} Number',
                  style: NimitText.section.copyWith(fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(core.about, style: NimitText.caption),
                const SizedBox(height: 18),
                _NumberRing(number: core.number),
                const SizedBox(height: 16),
                Text(
                  m.archetype,
                  style: const TextStyle(
                    fontFamily: kSerif,
                    fontFamilyFallback: kSerifFallback,
                    fontSize: 22,
                    color: NimitColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  m.title,
                  style: NimitText.caption,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 14),
                Text(
                  core.describe(m),
                  style: NimitText.body,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          if (m.number != 0) ...[
            const SectionTitle('Key Traits'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (i, k) in m.keywords.indexed)
                  TagChip(
                    k,
                    color: const [
                      NimitColors.teal,
                      NimitColors.violet,
                      NimitColors.jade,
                      NimitColors.amber,
                      NimitColors.rose,
                    ][i % 5],
                  ),
              ],
            ),
            const SizedBox(height: 12),
            InsightListCard(
              title: 'Strengths',
              icon: Icons.star_outline,
              color: NimitColors.jade,
              items: m.strengths,
            ),
            const SizedBox(height: 12),
            InsightListCard(
              title: 'Challenges',
              icon: Icons.terrain_outlined,
              color: NimitColors.fire,
              items: m.challenges,
            ),
            const SectionTitle('At a Glance'),
            NimitCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Column(
                children: [
                  _GlanceRow(
                    Icons.work_outline,
                    'Best Careers',
                    m.careers.join(', '),
                  ),
                  const Divider(height: 1),
                  _GlanceRow(
                    Icons.diamond_outlined,
                    'Gemstone',
                    m.resonantGemstone,
                  ),
                  const Divider(height: 1),
                  _GlanceRow(
                    Icons.local_fire_department_outlined,
                    'Element',
                    m.rulingElement,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- Calendar

const personalMonthThemes = {
  1: 'New starts. Begin something and take the lead.',
  2: 'Patience and partnership. Cooperate and listen.',
  3: 'Expression and joy. Create, share and connect.',
  4: 'Work and order. Build steadily and get organised.',
  5: 'Change and freedom. Stay flexible and try new things.',
  6: 'Home and care. Give time to family and responsibilities.',
  7: 'Reflection. Study, rest and look inward.',
  8: 'Power and money. Push ambitions and handle finances.',
  9: 'Completion. Finish, let go and make room for what is next.',
};

/// Personal Year guidance without its "Year N: Theme." heading, which the
/// card already shows. Translates first: the translation is keyed on the
/// full English text, so cutting the heading off before would leave it
/// untranslated.
String stripYearPrefix(String s) {
  final t = tr(s);
  final english = s.startsWith('Year ');
  final khmer = t.startsWith('ឆ្នាំទី');
  if (!english && !khmer) return t;
  final idx = t.indexOf(khmer && t != s ? '។ ' : '. ');
  return idx > 0 ? t.substring(idx + 2) : t;
}

class _CalendarTab extends StatefulWidget {
  const _CalendarTab();

  @override
  State<_CalendarTab> createState() => _CalendarTabState();
}

class _CalendarTabState extends State<_CalendarTab> {
  late DateTime _month;
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
    _selected = DateUtils.dateOnly(now);
  }

  void _open(Widget screen) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));

  /// Full reading for Personal Year [py], which falls in calendar [year].
  Widget _yearScreen(int py, int year) => CycleDetailScreen(
    title: 'Personal Year',
    number: py,
    insight: CycleInsights.of(
      CycleKind.year,
      NumerologyCalculator.toSingleDigitBase(py),
    ),
    caption: '$year',
    guidance: NumerologyInterpretations.personalYearGuidance[py] ?? '',
    color: NimitColors.amber,
    extra: [
      const SectionTitle('Your 9-year cycle'),
      NimitCard(child: _NineYearCycle(current: py)),
    ],
  );

  /// One calendar year in the 11-year list: its Personal Year and theme.
  Widget _yearRow(int year, int py, {required bool current}) {
    final (heading, _) = splitGuidance(
      tr(NumerologyInterpretations.personalYearGuidance[py] ?? ''),
    );
    return InkWell(
      onTap: () => _open(_yearScreen(py, year)),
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
            TintCircle(text: '$py', color: _dayColor(py), size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (current)
                    const Text('This year', style: NimitText.caption),
                  Text(
                    heading,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: NimitText.body.copyWith(
                      fontWeight: current ? FontWeight.w600 : null,
                      color: NimitColors.ink,
                    ),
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

  /// One upcoming month: its Personal Month number and theme.
  Widget _monthAheadRow(DateTime month, int n, {required bool last}) {
    final (heading, _) = splitGuidance(tr(personalMonthThemes[n] ?? ''));
    return Padding(
      padding: EdgeInsets.only(bottom: last ? 0 : 12),
      child: Row(
        children: [
          TintCircle(text: '$n', color: _dayColor(n), size: 36),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat('MMMM yyyy').format(month),
                  style: NimitText.caption,
                ),
                Text(heading, style: NimitText.section),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final birth = AppScope.of(context).active!.birthDate;
    int yearOf(DateTime d) => NumerologyCalculator.calculatePersonalYear(
      birth.day,
      birth.month,
      d.year,
    );
    int monthOf(DateTime d) =>
        NumerologyCalculator.calculatePersonalMonth(yearOf(d), d.month);
    int dayOf(DateTime d) =>
        NumerologyCalculator.calculatePersonalDay(monthOf(d), d.day);

    final today = DateUtils.dateOnly(DateTime.now());
    final py = yearOf(_month);
    final pm = monthOf(_month);
    final pd = dayOf(_selected);
    final guide = GuidanceService.forPersonalDay(pd);
    final daysInMonth = DateUtils.getDaysInMonth(_month.year, _month.month);
    final lead = (DateTime(_month.year, _month.month).weekday - 1) % 7;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        // Day, month and year in one swipeable carousel, day first.
        GuidanceCarousel(
          day: _selected,
          slides: [
            GuidanceSlide(
              label: 'Personal Day',
              badge: '$pd',
              caption: _selected == today
                  ? 'Today'
                  : DateFormat('MMM d').format(_selected),
              body: guide.message,
              theme: guide.theme,
              color: NimitColors.teal,
              // The day has a full screen already: Daily Guidance.
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => DailyGuidanceScreen(initialDate: _selected),
                ),
              ),
            ),
            GuidanceSlide(
              label: 'Personal Month',
              badge: '$pm',
              caption: DateFormat('MMMM').format(_month),
              body: personalMonthThemes[pm] ?? '',
              color: NimitColors.violet,
              onTap: () => _open(
                CycleDetailScreen(
                  title: 'Personal Month',
                  number: pm,
                  insight: CycleInsights.of(
                    CycleKind.month,
                    NumerologyCalculator.toSingleDigitBase(pm),
                  ),
                  caption: DateFormat('MMMM yyyy').format(_month),
                  guidance: personalMonthThemes[pm] ?? '',
                  color: NimitColors.violet,
                  extra: [
                    const SectionTitle('Months ahead'),
                    NimitCard(
                      child: Column(
                        children: [
                          for (var i = 1; i <= 3; i++)
                            _monthAheadRow(
                              DateTime(_month.year, _month.month + i),
                              monthOf(DateTime(_month.year, _month.month + i)),
                              last: i == 3,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            GuidanceSlide(
              label: 'Personal Year',
              badge: '$py',
              caption: '${_month.year}',
              body: stripYearPrefix(
                NumerologyInterpretations.personalYearGuidance[py] ?? '',
              ),
              color: NimitColors.amber,
              onTap: () => _open(_yearScreen(py, _month.year)),
            ),
          ],
        ),
        const SizedBox(height: 14),
        NimitCard(
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 12),
          child: Column(
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: tr('Previous month'),
                    onPressed: () => setState(
                      () => _month = DateTime(_month.year, _month.month - 1),
                    ),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            DateFormat('MMMM yyyy').format(_month),
                            textAlign: TextAlign.center,
                            style: NimitText.section,
                          ),
                        ),
                        // Shown once the view has moved off today.
                        if (_selected != today ||
                            _month != DateTime(today.year, today.month)) ...[
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () => setState(() {
                              _month = DateTime(today.year, today.month);
                              _selected = today;
                            }),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: NimitColors.goldWash,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: NimitColors.goldSoft),
                              ),
                              child: const Text(
                                'Today',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: NimitColors.goldDeep,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: tr('Next month'),
                    onPressed: () => setState(
                      () => _month = DateTime(_month.year, _month.month + 1),
                    ),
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
                    _PersonalDayCell(
                      date: DateTime(_month.year, _month.month, day),
                      number: dayOf(DateTime(_month.year, _month.month, day)),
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
              const Text(
                'Small number: the Personal Day',
                style: NimitText.caption,
              ),
            ],
          ),
        ),
        const SectionTitle('Your years'),
        const Text(
          'Five years back and five ahead, so you can see where you have been and plan what comes next.',
          style: NimitText.caption,
        ),
        const SizedBox(height: 8),
        NimitCard(
          padding: const EdgeInsets.all(6),
          child: Column(
            children: [
              for (var y = today.year - 5; y <= today.year + 5; y++)
                _yearRow(y, yearOf(DateTime(y)), current: y == today.year),
            ],
          ),
        ),
      ],
    );
  }
}

Color _dayColor(int n) => const [
  NimitColors.gold,
  NimitColors.teal,
  NimitColors.rose,
  NimitColors.amber,
  NimitColors.jade,
  NimitColors.violet,
  NimitColors.water,
  NimitColors.fire,
  NimitColors.goldDeep,
][(NumerologyCalculator.toSingleDigitBase(n) - 1) % 9];

/// The 9 Personal Years as steps, with [current] highlighted and next year's
/// theme underneath.
class _NineYearCycle extends StatelessWidget {
  final int current;
  const _NineYearCycle({required this.current});

  @override
  Widget build(BuildContext context) {
    final next = current % 9 + 1;
    final (nextHeading, _) = splitGuidance(
      tr(NumerologyInterpretations.personalYearGuidance[next] ?? ''),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (var y = 1; y <= 9; y++)
              Expanded(
                child: Center(
                  child: Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: y == current
                          ? NimitColors.amber
                          : y < current
                          ? NimitColors.amber.withValues(alpha: 0.18)
                          : Colors.transparent,
                      border: Border.all(
                        color: y <= current
                            ? NimitColors.amber
                            : NimitColors.border,
                      ),
                    ),
                    child: Text(
                      '$y',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: y == current
                            ? Colors.white
                            : y < current
                            ? NimitColors.goldDeep
                            : NimitColors.inkMuted,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        Text('Year $current of 9', style: NimitText.section),
        const SizedBox(height: 4),
        Text('Next year: $nextHeading', style: NimitText.body),
      ],
    );
  }
}

class _PersonalDayCell extends StatelessWidget {
  final DateTime date;
  final int number;
  final bool today;
  final bool selected;
  final VoidCallback onTap;

  const _PersonalDayCell({
    required this.date,
    required this.number,
    required this.today,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = _dayColor(number);
    return Padding(
      padding: const EdgeInsets.all(2),
      child: Material(
        color: selected ? color.withValues(alpha: 0.18) : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: today
              ? const BorderSide(color: NimitColors.goldDeep, width: 1.5)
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
                  fontWeight: today ? FontWeight.w700 : FontWeight.w500,
                  color: NimitColors.ink,
                ),
              ),
              Text(
                '$number',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NumberRing extends StatelessWidget {
  final int number;
  const _NumberRing({required this.number});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 112,
      height: 112,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: NimitColors.goldSoft, width: 1.5),
        gradient: const RadialGradient(
          colors: [Color(0xFFFFFAF1), NimitColors.goldWash],
        ),
      ),
      padding: const EdgeInsets.all(7),
      child: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: NimitColors.gold, width: 1),
        ),
        alignment: Alignment.center,
        child: Text(
          '$number',
          style: const TextStyle(
            fontFamily: kSerif,
            fontFamilyFallback: kSerifFallback,
            fontSize: 52,
            color: NimitColors.ink,
          ),
        ),
      ),
    );
  }
}

class _GlanceRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _GlanceRow(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: NimitColors.gold),
          const SizedBox(width: 10),
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: NimitColors.ink,
              ),
            ),
          ),
          Expanded(
            child: Text(value, style: NimitText.body.copyWith(height: 1.35)),
          ),
        ],
      ),
    );
  }
}
