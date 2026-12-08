import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import 'package:numerology/nimit/l10n/l10n.dart';
import 'package:intl/intl.dart';
import '../app_state.dart';
import '../services/khmer_calendar_service.dart';
import '../services/khmer_day_omen_service.dart';
import '../services/khmer_year_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/guidance_carousel.dart';
import '../widgets/guidance_slides.dart';

const _holidayColor = NimitColors.fire;
const _festivalColor = NimitColors.violet;
const _silColor = NimitColors.gold;
const _goodColor = NimitColors.jade;
const _badColor = NimitColors.fire;

Color _omenColor(DayOmen o) => o.good ? _goodColor : _badColor;

Color _kindColor(KhmerEventKind k) => switch (k) {
  KhmerEventKind.holiday => _holidayColor,
  KhmerEventKind.buddhist => _festivalColor,
  KhmerEventKind.sil => _silColor,
};

IconData _moonIcon(KhmerLunarDate l) {
  if (l.isFullMoon) return Icons.circle;
  if (l.isNewMoon) return Icons.circle_outlined;
  return Icons.contrast;
}

/// Text in the app language only: Khmer or English, never both.
String _omenName(DayOmen o) => L10n.isKhmer ? o.khmer : o.english;

/// Short omen name for small cells.
String _omenShort(DayOmen o) => L10n.isKhmer
    ? o.khmer
    : switch (o) {
        DayOmen.sok => 'Happy',
        DayOmen.antarai => 'Danger',
        DayOmen.leab => 'Fortune',
        DayOmen.sith => 'Power',
        DayOmen.kam => 'Karma',
        DayOmen.morana => 'Death',
        DayOmen.chey => 'Victory',
      };

String _animalName(int i) =>
    L10n.isKhmer ? KhmerYear.animals[i].$2 : KhmerYear.animals[i].$1;

String _eventName(KhmerEvent e) => L10n.isKhmer ? e.khmer : e.name;

extension on KhmerLunarDate {
  String get localLabel => L10n.isKhmer ? khmerLabel : label;
  String get localShort =>
      L10n.isKhmer ? shortKhmer : '$phaseDay ${waxing ? 'Kert' : 'Roch'}';
}

extension on KhmerYear {
  String get localName => L10n.isKhmer ? khmerName : displayName;
}

const khmerMetaphysicsTabs = ['Overview', 'Calendar', 'Advanced'];

/// Khmer metaphysics: good and bad days by birth-year animal, the lunar
/// calendar with Buddhist holy days and public holidays, and the full
/// day-omen table.
class KhmerMetaphysicsScreen extends StatefulWidget {
  const KhmerMetaphysicsScreen({super.key});

  @override
  State<KhmerMetaphysicsScreen> createState() => _KhmerMetaphysicsScreenState();
}

class _KhmerMetaphysicsScreenState extends State<KhmerMetaphysicsScreen> {
  int _tab = 0;
  late DateTime _month;
  late DateTime _selected;

  /// Birth-year animal picked by hand; null follows the active profile.
  int? _animal;
  final _today = DateUtils.dateOnly(DateTime.now());

  @override
  void initState() {
    super.initState();
    _month = DateTime(_today.year, _today.month);
    _selected = _today;
  }

  void _shift(int months) => setState(() {
    _month = DateTime(_month.year, _month.month + months);
    _selected = _month.year == _today.year && _month.month == _today.month
        ? _today
        : _month;
  });

  /// Shows [d] on the Calendar tab.
  void _select(DateTime d) => setState(() {
    _selected = d;
    _month = DateTime(d.year, d.month);
    _tab = 1;
  });

  @override
  Widget build(BuildContext context) {
    final days = [
      for (
        var i = 1;
        i <= DateUtils.getDaysInMonth(_month.year, _month.month);
        i++
      )
        DateTime(_month.year, _month.month, i),
    ];
    final lunar = {for (final d in days) d: KhmerCalendarService.lunarOf(d)};
    final events = {
      for (final d in days) d: KhmerCalendarService.eventsOn(d, lunar[d]),
    };
    final lead = (_month.weekday - 1) % 7;
    final monthEvents = [
      for (final d in days)
        if (events[d]!.isNotEmpty) d,
    ];
    final selLunar = KhmerCalendarService.lunarOf(_selected);
    final selEvents = KhmerCalendarService.eventsOn(_selected, selLunar);
    final birth = context
        .dependOnInheritedWidgetOfExactType<AppScope>()
        ?.notifier
        ?.active
        ?.birthDate;
    final animal =
        _animal ??
        (birth == null ? null : KhmerDayOmenService.animalOfBirth(birth)) ??
        KhmerYearService.khmerYearOf(_today).animalIndex;
    DayOmen omen(DateTime d) => KhmerDayOmenService.omenOn(d, animal);
    final fromProfile = _animal == null && birth != null;
    void onAnimal(int? a) => setState(() => _animal = a);

    final overview = <Widget>[
      _TodayCard(today: _today),
      const SizedBox(height: 12),
      NimitCard(
        child: _OmenRow(omen: omen(_today), animal: animal, today: true),
      ),
      const SizedBox(height: 12),
      _LuckyDaysCard(
        animal: animal,
        fromProfile: fromProfile,
        onAll: () => setState(() => _tab = 2),
      ),
      const SectionTitle('Upcoming good days'),
      NimitCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: Column(
          children: [
            for (final (i, d) in [
              for (var k = 1; k <= 14; k++)
                DateTime(_today.year, _today.month, _today.day + k),
            ].where((d) => omen(d).good).take(6).indexed) ...[
              if (i > 0) const Divider(height: 1),
              _GoodDayRow(date: d, omen: omen(d), onTap: () => _select(d)),
            ],
          ],
        ),
      ),
      if (birth != null) ...[
        const SizedBox(height: 12),
        _KhmerYearCard(birth: birth),
      ],
    ];

    final calendar = <Widget>[
      GuidanceCarousel(
        day: _selected,
        slides: khmerSlides(context, animal, _selected),
        dayCard: _DayDetail(
          date: _selected,
          lunar: selLunar,
          events: selEvents,
          omen: omen(_selected),
          animal: animal,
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
                  child: Column(
                    children: [
                      Text(
                        DateFormat('MMMM yyyy').format(_month),
                        textAlign: TextAlign.center,
                        style: NimitText.section,
                      ),
                      Text(
                        _lunarSpan(lunar[days.first]!, lunar[days.last]!),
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
              childAspectRatio: 0.72,
              children: [
                for (var i = 0; i < lead; i++) const SizedBox(),
                for (final d in days)
                  _DayCell(
                    date: d,
                    lunar: lunar[d]!,
                    events: events[d]!,
                    omen: omen(d),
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
                _Legend(color: _holidayColor, label: 'Public holiday'),
                _Legend(color: _festivalColor, label: 'Buddhist festival'),
                _Legend(color: _silColor, label: 'Sacred day'),
                _Legend(color: _goodColor, label: 'Good day'),
                _Legend(color: _badColor, label: 'Bad day', hollow: true),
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
              for (final (i, d) in monthEvents.indexed) ...[
                if (i > 0) const Divider(height: 1),
                _EventRow(
                  date: d,
                  lunar: lunar[d]!,
                  events: events[d]!,
                  today: d == _today,
                  onTap: () => setState(() => _selected = d),
                ),
              ],
            ],
          ),
        ),
      ],
      const SizedBox(height: 14),
      const Text(
        'Good and bad days follow the traditional Khmer table of birth-year animal and weekday. '
        'Lunar dates follow the traditional Chhankitek calendar. Khmer New Year is shown on 14–16 April; '
        'in some years it starts on the 13th. The government confirms holidays each year and may add '
        'substitute days off.',
        style: NimitText.caption,
      ),
    ];

    final advanced = <Widget>[
      _OmenTable(animal: animal, onAnimal: onAnimal),
      const SectionTitle('The seven day omens'),
      NimitCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        child: Column(
          children: [
            for (final (i, o) in DayOmen.values.indexed) ...[
              if (i > 0) const Divider(height: 1),
              _OmenMeaning(omen: o),
            ],
          ],
        ),
      ),
      const SizedBox(height: 14),
      const Text(
        'Find your birth-year animal in the left column and read across: each weekday carries one of seven omens. '
        'Four are good (Happiness, Fortune, Authority, Victory) and three are bad (Danger, Misfortune, Death). '
        'Each animal\'s row is the one above shifted by a day, so the pattern repeats every seven years. '
        'The Khmer year turns at Khmer New Year in April, not on 1 January.',
        style: NimitText.caption,
      ),
    ];

    return DetailScaffold(
      title: 'Khmer Metaphysics',
      tabs: khmerMetaphysicsTabs,
      selectedTab: _tab,
      onTabChanged: (i) => setState(() => _tab = i),
      body: ListView(
        key: PageStorageKey(_tab),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: switch (_tab) {
          0 => overview,
          1 => calendar,
          _ => advanced,
        },
      ),
    );
  }

  String _lunarSpan(KhmerLunarDate a, KhmerLunarDate b) => L10n.isKhmer
      ? (a.month == b.month
            ? 'ខែ${a.monthKhmer}'
            : 'ខែ${a.monthKhmer} – ${b.monthKhmer}')
      : (a.month == b.month ? a.monthName : '${a.monthName} – ${b.monthName}');
}

/// The weekday omens for one birth-year animal.
class _LuckyDaysCard extends StatelessWidget {
  final int animal;
  final bool fromProfile;

  /// Opens the full weekday table (Advanced tab).
  final VoidCallback onAll;

  const _LuckyDaysCard({
    required this.animal,
    required this.fromProfile,
    required this.onAll,
  });

  @override
  Widget build(BuildContext context) {
    final name = _animalName(animal);
    return NimitCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: _goodColor.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  KhmerYear.animalEmoji[animal],
                  style: const TextStyle(fontSize: 18),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Good days',
                      style: NimitText.section.copyWith(fontSize: 16),
                    ),
                    Text(
                      fromProfile
                          ? 'Born in the {} year'.replaceFirst('{}', name)
                          : 'For the {} year'.replaceFirst('{}', name),
                      style: NimitText.caption,
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: onAll,
                style: TextButton.styleFrom(
                  foregroundColor: NimitColors.goldDeep,
                  visualDensity: VisualDensity.compact,
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [Text('All'), Icon(Icons.chevron_right, size: 18)],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (var w = 1; w <= 7; w++)
                if (KhmerDayOmenService.omenOf(animal, w).good)
                  Expanded(
                    child: _OmenPill(weekday: w, animal: animal),
                  ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OmenPill extends StatelessWidget {
  final int weekday;
  final int animal;
  const _OmenPill({required this.weekday, required this.animal});

  @override
  Widget build(BuildContext context) {
    final o = KhmerDayOmenService.omenOf(animal, weekday);
    final c = _omenColor(o);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        decoration: BoxDecoration(
          color: c.withValues(alpha: o.good ? 0.14 : 0.06),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: c.withValues(alpha: o.good ? 0.5 : 0.2)),
        ),
        child: Column(
          children: [
            Text(L10n.weekdayInitials[weekday - 1], style: NimitText.caption),
            const SizedBox(height: 2),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                _omenShort(o),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: o.good ? c : NimitColors.inkMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TodayCard extends StatelessWidget {
  final DateTime today;

  const _TodayCard({required this.today});

  @override
  Widget build(BuildContext context) {
    final l = KhmerCalendarService.lunarOf(today);
    final year = KhmerYearService.khmerYearOf(today);
    final be = KhmerCalendarService.buddhistEra(today);
    final todayEvents = KhmerCalendarService.eventsOn(today, l);

    return NimitCard(
      color: NimitColors.goldWash,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              TintCircle(
                icon: l.isSilDay ? _moonIcon(l) : Icons.calendar_today,
                color: l.isSilDay ? _silColor : NimitColors.goldDeep,
                size: 46,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Today · ${DateFormat('EEEE d MMMM').format(today)}',
                      style: NimitText.caption,
                    ),
                    Text(
                      l.localLabel,
                      style: NimitText.section.copyWith(fontSize: 20),
                    ),
                    Text(
                      L10n.isKhmer
                          ? 'ព.ស. ${KhmerYearService.khmerDigits(be)}'
                          : 'BE $be',
                      style: NimitText.caption.copyWith(
                        color: NimitColors.inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(year.localName, style: NimitText.caption),
          if (todayEvents.isNotEmpty) ...[
            const SizedBox(height: 10),
            for (final e in todayEvents)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: TagChip(_eventName(e), color: _kindColor(e.kind)),
              ),
          ],
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  final DateTime date;
  final KhmerLunarDate lunar;
  final List<KhmerEvent> events;
  final DayOmen omen;
  final bool today;
  final bool selected;
  final VoidCallback onTap;

  const _DayCell({
    required this.date,
    required this.lunar,
    required this.events,
    required this.omen,
    required this.today,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final holiday = events.any((e) => e.isHoliday);
    final festival = events.any((e) => e.kind == KhmerEventKind.buddhist);
    final bg = holiday
        ? _holidayColor.withValues(alpha: 0.14)
        : festival
        ? _festivalColor.withValues(alpha: 0.12)
        : Colors.transparent;
    final dayColor = holiday
        ? _holidayColor
        : date.weekday == DateTime.sunday
        ? NimitColors.inkSoft
        : NimitColors.ink;

    return Padding(
      padding: const EdgeInsets.all(2),
      child: Material(
        color: bg,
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
              Positioned(
                top: 4,
                right: 4,
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: omen.good ? _goodColor : null,
                    border: omen.good
                        ? null
                        : Border.all(
                            color: _badColor.withValues(alpha: 0.6),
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
                      '${date.day}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: holiday || today
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: dayColor,
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        lunar.localShort,
                        style: const TextStyle(
                          fontSize: 9.5,
                          color: NimitColors.inkMuted,
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 11,
                      child: lunar.isSilDay
                          ? Icon(_moonIcon(lunar), size: 9, color: _silColor)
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

/// The selected day as a compact card: date, lunar date and one pill per
/// omen / event. Tapping opens [_KhmerDayScreen] with the full meanings.
class _DayDetail extends StatelessWidget {
  final DateTime date;
  final KhmerLunarDate lunar;
  final List<KhmerEvent> events;
  final DayOmen omen;
  final int animal;

  const _DayDetail({
    required this.date,
    required this.lunar,
    required this.events,
    required this.omen,
    required this.animal,
  });

  @override
  Widget build(BuildContext context) {
    final c = _omenColor(omen);
    return NimitCard(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => _KhmerDayScreen(
            date: date,
            lunar: lunar,
            events: events,
            omen: omen,
            animal: animal,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DateFormat('EEEE, d MMMM yyyy').format(date),
                      style: NimitText.section,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [lunar.localLabel, ?lunar.moonName].join(' · '),
                      style: NimitText.caption,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: NimitColors.inkMuted),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _DayPill(
                icon: omen.good
                    ? Icons.thumb_up_alt_outlined
                    : Icons.warning_amber_rounded,
                label: L10n.isKhmer
                    ? '${omen.khmer} · ${omen.good ? 'ថ្ងៃល្អ' : 'ថ្ងៃមិនល្អ'}'
                    : '${omen.english} · ${omen.good ? 'good day' : 'bad day'}',
                color: c,
              ),
              for (final e in events)
                _DayPill(
                  icon: _eventIcon(e, lunar),
                  label: _eventName(e),
                  color: _kindColor(e.kind),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Icon and short label in a rounded tint.
class _DayPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _DayPill({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 6, 12, 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

IconData _eventIcon(KhmerEvent e, KhmerLunarDate lunar) => switch (e.kind) {
  KhmerEventKind.holiday => Icons.celebration_outlined,
  KhmerEventKind.buddhist => Icons.temple_buddhist_outlined,
  KhmerEventKind.sil => _moonIcon(lunar),
};

/// Full meaning of one calendar day: its omen and any holiday or holy day.
class _KhmerDayScreen extends StatelessWidget {
  final DateTime date;
  final KhmerLunarDate lunar;
  final List<KhmerEvent> events;
  final DayOmen omen;
  final int animal;

  const _KhmerDayScreen({
    required this.date,
    required this.lunar,
    required this.events,
    required this.omen,
    required this.animal,
  });

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      title: DateFormat('EEEE d MMMM').format(date),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          NimitCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  DateFormat('EEEE, d MMMM yyyy').format(date),
                  style: NimitText.section,
                ),
                const SizedBox(height: 2),
                Text(
                  [lunar.localLabel, ?lunar.moonName].join(' · '),
                  style: NimitText.caption,
                ),
                const SizedBox(height: 10),
                _OmenRow(omen: omen, animal: animal),
                for (final e in events) ...[
                  const SizedBox(height: 12),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TintCircle(
                        icon: _eventIcon(e, lunar),
                        color: _kindColor(e.kind),
                        size: 34,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _eventName(e),
                              style: NimitText.section.copyWith(
                                fontSize: 15,
                                color: _kindColor(e.kind),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(e.about, style: NimitText.body),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OmenRow extends StatelessWidget {
  final DayOmen omen;
  final int animal;
  final bool today;
  const _OmenRow({
    required this.omen,
    required this.animal,
    this.today = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = _omenColor(omen);
    final name = _animalName(animal);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            omen.good
                ? Icons.thumb_up_alt_outlined
                : Icons.warning_amber_rounded,
            size: 20,
            color: c,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  L10n.isKhmer
                      ? '${today ? 'ថ្ងៃនេះ · ' : ''}${omen.khmer} · ${omen.good ? 'ថ្ងៃល្អ' : 'ថ្ងៃមិនល្អ'} សម្រាប់ឆ្នាំ$name'
                      : '${today ? 'Today · ' : ''}${omen.english} · ${omen.good ? 'good' : 'bad'} day for the $name year',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: c,
                  ),
                ),
                const SizedBox(height: 2),
                Text(omen.about, style: NimitText.body),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EventRow extends StatelessWidget {
  final DateTime date;
  final KhmerLunarDate lunar;
  final List<KhmerEvent> events;
  final bool today;
  final VoidCallback onTap;

  const _EventRow({
    required this.date,
    required this.lunar,
    required this.events,
    required this.today,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final main = events.first;
    final color = _kindColor(main.kind);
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
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: color,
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
                    events.map(_eventName).join(' · '),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: NimitColors.ink,
                    ),
                  ),
                  Text(
                    L10n.isKhmer
                        ? '${lunar.khmerLabel}${today ? ' · ថ្ងៃនេះ' : ''}'
                        : '${lunar.label}${today ? ' · Today' : ''}',
                    style: NimitText.caption,
                  ),
                ],
              ),
            ),
            Icon(
              main.kind == KhmerEventKind.sil
                  ? _moonIcon(lunar)
                  : main.isHoliday
                  ? Icons.celebration_outlined
                  : Icons.temple_buddhist_outlined,
              size: 16,
              color: color,
            ),
          ],
        ),
      ),
    );
  }
}

class _GoodDayRow extends StatelessWidget {
  final DateTime date;
  final DayOmen omen;
  final VoidCallback onTap;
  const _GoodDayRow({
    required this.date,
    required this.omen,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final lunar = KhmerCalendarService.lunarOf(date);
    final events = KhmerCalendarService.eventsOn(date, lunar);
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
                      color: _goodColor,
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
                    _omenName(omen),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: NimitColors.ink,
                    ),
                  ),
                  Text(
                    [lunar.localLabel, ...events.map(_eventName)].join(' · '),
                    style: NimitText.caption,
                  ),
                ],
              ),
            ),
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

/// The profile's Khmer birth year, Sak and traditional age.
class _KhmerYearCard extends StatelessWidget {
  final DateTime birth;
  const _KhmerYearCard({required this.birth});

  @override
  Widget build(BuildContext context) {
    final r = KhmerYearService.calculate(birth);
    final y = r.birthYear;
    return NimitCard(
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: NimitColors.goldDeep.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: kDrawEmoji
                ? Text(y.emoji, style: const TextStyle(fontSize: 24))
                : const Icon(Icons.pets_outlined, color: NimitColors.goldDeep),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Your Khmer zodiac', style: NimitText.caption),
                Text(
                  L10n.isKhmer
                      ? y.khmerName
                      : '${y.animal} year · ${y.sakName}',
                  style: NimitText.section.copyWith(fontSize: 18),
                ),
                Text(
                  L10n.isKhmer
                      ? 'អាយុខ្មែរ ${KhmerYearService.khmerDigits(r.khmerAge)} ឆ្នាំ'
                      : 'Khmer age ${r.khmerAge}',
                  style: NimitText.caption.copyWith(color: NimitColors.inkSoft),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The traditional table: birth-year animal (rows) by weekday (columns).
class _OmenTable extends StatelessWidget {
  final int animal;
  final ValueChanged<int?> onAnimal;
  const _OmenTable({required this.animal, required this.onAnimal});

  @override
  Widget build(BuildContext context) {
    const head = TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w700,
      color: NimitColors.inkSoft,
    );
    return NimitCard(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              'Good and bad days by year',
              style: NimitText.section.copyWith(fontSize: 16),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(6, 2, 6, 10),
            child: Text(
              'Tap a year to use it across the screen.',
              style: NimitText.caption,
            ),
          ),
          Row(
            children: [
              const SizedBox(width: 62),
              for (final d in L10n.weekdayInitials)
                Expanded(
                  child: Text(d, textAlign: TextAlign.center, style: head),
                ),
            ],
          ),
          const SizedBox(height: 4),
          for (var i = 0; i < KhmerYear.animals.length; i++)
            InkWell(
              onTap: () => onAnimal(i),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 1),
                padding: const EdgeInsets.symmetric(vertical: 5),
                decoration: BoxDecoration(
                  color: i == animal ? NimitColors.goldWash : null,
                  borderRadius: BorderRadius.circular(8),
                  border: i == animal
                      ? Border.all(color: NimitColors.goldSoft)
                      : null,
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 62,
                      child: Column(
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '${KhmerYear.animalEmoji[i]} ${_animalName(i)}',
                              style: head.copyWith(
                                fontSize: 12,
                                color: i == animal
                                    ? NimitColors.goldDeep
                                    : NimitColors.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    for (var w = 1; w <= 7; w++)
                      Expanded(
                        child: _OmenCell(animal: i, weekday: w),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _OmenCell extends StatelessWidget {
  final int animal;
  final int weekday;
  const _OmenCell({required this.animal, required this.weekday});

  @override
  Widget build(BuildContext context) {
    final o = KhmerDayOmenService.omenOf(animal, weekday);
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 1),
        child: Text(
          _omenShort(o),
          style: TextStyle(
            fontSize: 11,
            fontWeight: o.good ? FontWeight.w600 : FontWeight.w400,
            color: o.good ? _goodColor : _badColor.withValues(alpha: 0.75),
          ),
        ),
      ),
    );
  }
}

class _OmenMeaning extends StatelessWidget {
  final DayOmen omen;
  const _OmenMeaning({required this.omen});

  @override
  Widget build(BuildContext context) {
    final c = _omenColor(omen);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TintCircle(
            icon: omen.good
                ? Icons.thumb_up_alt_outlined
                : Icons.warning_amber_rounded,
            color: c,
            size: 34,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  L10n.isKhmer
                      ? '${omen.khmer} · ${omen.good ? 'ថ្ងៃល្អ' : 'ថ្ងៃមិនល្អ'}'
                      : '${omen.english} · ${omen.good ? 'good' : 'bad'}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: c,
                  ),
                ),
                const SizedBox(height: 2),
                Text(omen.about, style: NimitText.body),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
