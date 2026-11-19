import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import 'package:numerology/nimit/l10n/l10n.dart';
import 'package:intl/intl.dart';
import '../services/khmer_calendar_service.dart';
import '../services/khmer_year_service.dart';
import '../theme.dart';
import '../widgets/common.dart';

const _holidayColor = NimitColors.fire;
const _festivalColor = NimitColors.violet;
const _silColor = NimitColors.gold;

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

/// Khmer lunar calendar with Buddhist holy days and public holidays.
class KhmerCalendarScreen extends StatefulWidget {
  const KhmerCalendarScreen({super.key});

  @override
  State<KhmerCalendarScreen> createState() => _KhmerCalendarScreenState();
}

class _KhmerCalendarScreenState extends State<KhmerCalendarScreen> {
  late DateTime _month;
  late DateTime _selected;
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

  void _select(DateTime d) => setState(() {
    _selected = d;
    _month = DateTime(d.year, d.month);
  });

  /// The next day from [from] (inclusive) matching [test], within a year.
  DateTime? _next(DateTime from, bool Function(List<KhmerEvent>) test) {
    for (var i = 0; i < 400; i++) {
      final d = DateTime(from.year, from.month, from.day + i);
      if (test(KhmerCalendarService.eventsOn(d))) return d;
    }
    return null;
  }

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

    return DetailScaffold(
      title: 'Khmer Calendar',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          _TodayCard(
            today: _today,
            nextSil: _next(
              _today.add(const Duration(days: 1)),
              (e) => e.any((x) => x.kind == KhmerEventKind.sil),
            ),
            nextHoliday: _next(
              _today.add(const Duration(days: 1)),
              (e) => e.any((x) => x.isHoliday),
            ),
            onSelect: _select,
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
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _DayDetail(date: _selected, lunar: selLunar, events: selEvents),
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
            'Lunar dates follow the traditional Chhankitek calendar. Khmer New Year is shown on 14–16 April; '
            'in some years it starts on the 13th. The government confirms holidays each year and may add '
            'substitute days off.',
            style: NimitText.caption,
          ),
        ],
      ),
    );
  }

  String _lunarSpan(KhmerLunarDate a, KhmerLunarDate b) => a.month == b.month
      ? 'ខែ${a.monthKhmer} · ${a.monthName}'
      : 'ខែ${a.monthKhmer} – ${b.monthKhmer} · ${a.monthName} – ${b.monthName}';
}

class _TodayCard extends StatelessWidget {
  final DateTime today;
  final DateTime? nextSil;
  final DateTime? nextHoliday;
  final ValueChanged<DateTime> onSelect;

  const _TodayCard({
    required this.today,
    required this.nextSil,
    required this.nextHoliday,
    required this.onSelect,
  });

  String _inDays(DateTime d) {
    final n = d.difference(today).inDays;
    return n == 1 ? 'tomorrow' : 'in $n days';
  }

  @override
  Widget build(BuildContext context) {
    final l = KhmerCalendarService.lunarOf(today);
    final year = KhmerYearService.khmerYearOf(today);
    final be = KhmerCalendarService.buddhistEra(today);
    final todayEvents = KhmerCalendarService.eventsOn(today, l);
    final holiday = nextHoliday == null
        ? null
        : KhmerCalendarService.eventsOn(
            nextHoliday!,
          ).firstWhere((e) => e.isHoliday);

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
                      l.khmerLabel,
                      style: NimitText.section.copyWith(fontSize: 20),
                    ),
                    Text(
                      L10n.isKhmer ? 'ព.ស. $be' : '${l.label} · BE $be',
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
          Text(
            L10n.isKhmer
                ? year.khmerName
                : '${year.khmerName} · ${year.displayName}',
            style: NimitText.caption,
          ),
          if (todayEvents.isNotEmpty) ...[
            const SizedBox(height: 10),
            for (final e in todayEvents)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: TagChip(e.name, color: _kindColor(e.kind)),
              ),
          ],
          const Divider(height: 22),
          if (nextSil != null)
            _NextLine(
              icon: _moonIcon(KhmerCalendarService.lunarOf(nextSil!)),
              color: _silColor,
              text:
                  'Next sacred day: ${DateFormat('EEE d MMM').format(nextSil!)}, ${_inDays(nextSil!)}',
              onTap: () => onSelect(nextSil!),
            ),
          if (holiday != null) ...[
            const SizedBox(height: 6),
            _NextLine(
              icon: Icons.celebration_outlined,
              color: _holidayColor,
              text:
                  'Next holiday: ${holiday.name}, ${DateFormat('EEE d MMM').format(nextHoliday!)} (${_inDays(nextHoliday!)})',
              onTap: () => onSelect(nextHoliday!),
            ),
          ],
        ],
      ),
    );
  }
}

class _NextLine extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;
  final VoidCallback onTap;

  const _NextLine({
    required this.icon,
    required this.color,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 8),
            Expanded(child: Text(text, style: NimitText.body)),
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

class _DayCell extends StatelessWidget {
  final DateTime date;
  final KhmerLunarDate lunar;
  final List<KhmerEvent> events;
  final bool today;
  final bool selected;
  final VoidCallback onTap;

  const _DayCell({
    required this.date,
    required this.lunar,
    required this.events,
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
                  lunar.shortKhmer,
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
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  const _Legend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: NimitText.caption),
      ],
    );
  }
}

class _DayDetail extends StatelessWidget {
  final DateTime date;
  final KhmerLunarDate lunar;
  final List<KhmerEvent> events;

  const _DayDetail({
    required this.date,
    required this.lunar,
    required this.events,
  });

  @override
  Widget build(BuildContext context) {
    return NimitCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            DateFormat('EEEE, d MMMM yyyy').format(date),
            style: NimitText.section,
          ),
          const SizedBox(height: 2),
          Text(
            [
              lunar.khmerLabel,
              if (!L10n.isKhmer) lunar.label,
              ?lunar.moonName,
            ].join(' · '),
            style: NimitText.caption,
          ),
          const SizedBox(height: 10),
          if (events.isEmpty)
            const Text(
              'An ordinary day, with no holiday or holy day.',
              style: NimitText.body,
            )
          else
            for (final (i, e) in events.indexed) ...[
              if (i > 0) const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TintCircle(
                    icon: switch (e.kind) {
                      KhmerEventKind.holiday => Icons.celebration_outlined,
                      KhmerEventKind.buddhist => Icons.temple_buddhist_outlined,
                      KhmerEventKind.sil => _moonIcon(lunar),
                    },
                    color: _kindColor(e.kind),
                    size: 34,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          e.name,
                          style: NimitText.section.copyWith(fontSize: 15),
                        ),
                        Text(
                          e.khmer,
                          style: NimitText.caption.copyWith(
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
                    events.map((e) => e.name).join(' · '),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: NimitColors.ink,
                    ),
                  ),
                  Text(
                    '${lunar.khmerLabel}${today ? ' · Today' : ''}',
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
