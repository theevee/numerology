import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import 'package:intl/intl.dart';
import '../../services/numerology_calculator.dart';
import '../app_state.dart';
import '../services/cycle_insights.dart';
import '../services/guidance_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/cycle_insight_view.dart';
import 'numerology_screen.dart';
import 'journal_screen.dart';

class DailyGuidanceScreen extends StatefulWidget {
  /// Day to show first; today when null.
  final DateTime? initialDate;
  const DailyGuidanceScreen({super.key, this.initialDate});

  @override
  State<DailyGuidanceScreen> createState() => _DailyGuidanceScreenState();
}

class _DailyGuidanceScreenState extends State<DailyGuidanceScreen> {
  final DateTime _today = DateTime.now();
  late DateTime _selected = DateUtils.dateOnly(widget.initialDate ?? _today);

  int _personalDayFor(DateTime birth, DateTime d) {
    final py = NumerologyCalculator.calculatePersonalYear(
      birth.day,
      birth.month,
      d.year,
    );
    final pm = NumerologyCalculator.calculatePersonalMonth(py, d.month);
    return NumerologyCalculator.calculatePersonalDay(pm, d.day);
  }

  Widget _dayTile(DateTime birth, DateTime d) {
    final sel = DateUtils.isSameDay(d, _selected);
    return GestureDetector(
      onTap: () => setState(() => _selected = d),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: sel ? NimitColors.gold : NimitColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: sel ? NimitColors.gold : NimitColors.border,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              DateFormat('E').format(d),
              style: TextStyle(
                fontSize: 11,
                color: sel ? Colors.white : NimitColors.inkMuted,
              ),
            ),
            Text(
              '${d.day}',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: sel ? Colors.white : NimitColors.ink,
              ),
            ),
            Text(
              '${_personalDayFor(birth, d)}',
              style: TextStyle(
                fontSize: 10,
                color: sel ? Colors.white70 : NimitColors.goldDeep,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final birth = state.active!.birthDate;
    final pd = _personalDayFor(birth, _selected);
    final g = GuidanceService.forPersonalDay(pd);
    final insight = CycleInsights.of(
      CycleKind.day,
      NumerologyCalculator.toSingleDigitBase(pd),
    );
    final week = List.generate(
      5,
      (i) => DateTime(_today.year, _today.month, _today.day + i),
    );

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  children: [
                    SizedBox(
                      height: 52,
                      child: Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.chevron_left, size: 28),
                            color: NimitColors.ink,
                            onPressed: () => Navigator.of(context).maybePop(),
                          ),
                          const Expanded(
                            child: Text(
                              'Daily Guidance',
                              textAlign: TextAlign.center,
                              style: NimitText.title,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      DateFormat('EEEE, MMMM d, yyyy').format(_selected),
                      style: NimitText.caption.copyWith(
                        color: NimitColors.inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            // Clear the system navigation bar at the bottom.
            padding: EdgeInsets.fromLTRB(
              16,
              0,
              16,
              32 + MediaQuery.of(context).padding.bottom,
            ),
            sliver: SliverList.list(
              children: [
                // Next 5 days, then a tile that opens the full numerology
                // calendar.
                SizedBox(
                  height: 72,
                  child: Row(
                    children: [
                      for (final d in week) ...[
                        Expanded(child: _dayTile(birth, d)),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: GestureDetector(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  const NumerologyScreen(initialTab: 1),
                            ),
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              color: NimitColors.card,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: NimitColors.border),
                            ),
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.calendar_month_outlined,
                                  size: 22,
                                  color: NimitColors.goldDeep,
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'More',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: NimitColors.inkMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                NimitCard(
                  color: NimitColors.goldWash,
                  child: Column(
                    children: [
                      TintCircle(
                        text: '$pd',
                        color: NimitColors.goldDeep,
                        size: 56,
                      ),
                      const SizedBox(height: 6),
                      Text('Personal Day $pd', style: NimitText.caption),
                      const SizedBox(height: 10),
                      Text(
                        '“${g.quote}”',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: kSerif,
                          fontFamilyFallback: kSerifFallback,
                          fontStyle: FontStyle.italic,
                          fontSize: 16,
                          height: 1.4,
                          color: NimitColors.ink,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        g.message,
                        textAlign: TextAlign.center,
                        style: NimitText.body,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                NimitCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            color: NimitColors.jade,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Auspicious Activities',
                            style: NimitText.section,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      for (final a in g.auspicious)
                        _ActivityRow(activity: a, color: NimitColors.jade),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                NimitCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.do_not_disturb_on_outlined,
                            color: NimitColors.fire,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text('Avoid', style: NimitText.section),
                        ],
                      ),
                      const SizedBox(height: 6),
                      for (final a in g.avoid)
                        _ActivityRow(activity: a, color: NimitColors.fire),
                    ],
                  ),
                ),
                if (insight != null) ...[
                  const SizedBox(height: 12),
                  InsightAreasCard(insight: insight),
                  const SizedBox(height: 12),
                  AffirmationCard(text: insight.affirmation),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    _Lucky(
                      'Lucky Colour',
                      g.luckyColor,
                      Icons.palette_outlined,
                    ),
                    const SizedBox(width: 10),
                    _Lucky('Lucky Number', '${g.luckyNumber}', Icons.tag),
                  ],
                ),
                const SizedBox(height: 18),
                GoldButton(
                  label: 'Reflect in Journal',
                  icon: Icons.edit_note,
                  onPressed: () => JournalEditor.open(
                    context,
                    refTitle: 'Daily Guidance · ${g.theme}',
                    prompt: 'Today\'s theme is “${g.theme}”. ${g.message}',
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

class _ActivityRow extends StatelessWidget {
  final GuidanceActivity activity;
  final Color color;
  const _ActivityRow({required this.activity, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          TintCircle(icon: activity.icon, color: color, size: 38),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: NimitColors.ink,
                  ),
                ),
                Text(activity.detail, style: NimitText.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Lucky extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  const _Lucky(this.label, this.value, this.icon);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: NimitCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Icon(icon, color: NimitColors.gold, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: NimitText.caption),
                  Text(
                    value,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: NimitColors.ink,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
