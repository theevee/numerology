import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import 'package:intl/intl.dart';
import '../../services/numerology_calculator.dart';
import '../app_state.dart';
import '../services/guidance_service.dart';
import '../services/nimit_store.dart';
import '../theme.dart';
import '../widgets/art.dart';
import '../widgets/common.dart';
import '../widgets/save_reading.dart';
import 'readings_screen.dart';

class DailyGuidanceScreen extends StatefulWidget {
  const DailyGuidanceScreen({super.key});

  @override
  State<DailyGuidanceScreen> createState() => _DailyGuidanceScreenState();
}

class _DailyGuidanceScreenState extends State<DailyGuidanceScreen> {
  final DateTime _today = DateTime.now();
  late DateTime _selected = DateTime(_today.year, _today.month, _today.day);

  int _personalDayFor(DateTime birth, DateTime d) {
    final py = NumerologyCalculator.calculatePersonalYear(
      birth.day,
      birth.month,
      d.year,
    );
    final pm = NumerologyCalculator.calculatePersonalMonth(py, d.month);
    return NumerologyCalculator.calculatePersonalDay(pm, d.day);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final birth = state.active!.birthDate;
    final pd = _personalDayFor(birth, _selected);
    final g = GuidanceService.forPersonalDay(pd);
    final isToday = DateUtils.isSameDay(_selected, _today);
    final week = List.generate(
      7,
      (i) => DateTime(_today.year, _today.month, _today.day + i),
    );

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SizedBox(
              height: 230 + MediaQuery.of(context).padding.top,
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: TempleScene(
                      mood: SceneMood.mist,
                      templeScale: 0.7,
                      showWater: false,
                    ),
                  ),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            NimitColors.cream.withValues(alpha: 0),
                            NimitColors.cream,
                          ],
                          stops: const [0.6, 1],
                        ),
                      ),
                    ),
                  ),
                  SafeArea(
                    child: Column(
                      children: [
                        SizedBox(
                          height: 52,
                          child: Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.chevron_left, size: 28),
                                color: NimitColors.ink,
                                onPressed: () =>
                                    Navigator.of(context).maybePop(),
                              ),
                              const Expanded(
                                child: Text(
                                  'Daily Guidance',
                                  textAlign: TextAlign.center,
                                  style: NimitText.title,
                                ),
                              ),
                              SizedBox(
                                width: 48,
                                child: SaveReadingButton(
                                  kind: ReadingKind.guidance,
                                  title:
                                      '${DateFormat('MMM d').format(_selected)}: ${g.theme}',
                                  summary: 'Personal Day $pd · ${g.message}',
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          DateFormat('EEEE, MMM d, yyyy').format(_selected),
                          style: NimitText.caption.copyWith(
                            color: NimitColors.inkSoft,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          g.theme,
                          style: const TextStyle(
                            fontFamily: kSerif,
                            fontFamilyFallback: kSerifFallback,
                            fontSize: 26,
                            color: NimitColors.ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${isToday ? 'Today is' : 'This is'} Personal Day $pd',
                          style: NimitText.body,
                        ),
                      ],
                    ),
                  ),
                ],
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
                SizedBox(
                  height: 72,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: week.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, i) {
                      final d = week[i];
                      final sel = DateUtils.isSameDay(d, _selected);
                      return GestureDetector(
                        onTap: () => setState(() => _selected = d),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 52,
                          decoration: BoxDecoration(
                            color: sel ? NimitColors.gold : NimitColors.card,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: sel
                                  ? NimitColors.gold
                                  : NimitColors.border,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                DateFormat('E').format(d),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: sel
                                      ? Colors.white
                                      : NimitColors.inkMuted,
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
                                  color: sel
                                      ? Colors.white70
                                      : NimitColors.goldDeep,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),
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
                const SizedBox(height: 12),
                NimitCard(
                  color: NimitColors.goldWash,
                  child: Column(
                    children: [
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
