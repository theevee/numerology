import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import '../app_state.dart';
import '../l10n/l10n.dart';
import 'package:intl/intl.dart';
import '../services/bazi_service.dart';
import '../services/guidance_service.dart';
import '../services/khmer_year_service.dart';
import '../theme.dart';
import '../widgets/about_sheet.dart';
import '../widgets/art.dart';
import '../widgets/common.dart';
import 'astrology_screen.dart';
import 'bazi_screen.dart';
import 'compatibility_screen.dart';
import 'daily_guidance_screen.dart';
import 'divination_screen.dart';
import 'khmer_metaphysics_screen.dart';
import 'numerology_screen.dart';
import 'profile_switcher.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onOpenReadings;

  const HomeScreen({super.key, required this.onOpenReadings});

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning,';
    if (h < 18) return 'Good afternoon,';
    return 'Good evening,';
  }

  void _push(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final report = state.report!;
    final guidance = GuidanceService.forPersonalDay(report.personalDay);
    final dm = state.bazi?.dayMaster;
    final birth = state.active?.birthDate;
    final zodiac = KhmerYearService.khmerYearOf(birth ?? DateTime.now()).emoji;

    final features = [
      _Feature(
        'Numerology',
        'Numbers & Life Path',
        NimitColors.teal,
        Icons.tag,
        '${report.lifePath.number}',
        const NumerologyScreen(),
      ),
      _Feature(
        'Astrology',
        'Birth Chart & Planetary Influences',
        NimitColors.violet,
        Icons.public,
        // The profile's Sun sign stands in for a generic icon.
        state.chart?.sun.sign.symbol,
        const AstrologyScreen(),
      ),
      _Feature(
        'BaZi',
        'Four Pillars & Element Analysis',
        // The profile's Day Master stem, tinted by its element.
        dm == null ? NimitColors.amber : colorOf(dm.element),
        Icons.grid_view_rounded,
        dm?.char,
        const BaziScreen(),
      ),
      _Feature(
        'Khmer Metaphysics',
        'Good Days, Calendar & Zodiac',
        NimitColors.jade,
        Icons.calendar_month_outlined,
        // The profile's Khmer zodiac animal, e.g. 🐎 for Horse.
        zodiac,
        const KhmerMetaphysicsScreen(),
      ),
      _Feature(
        'Compatibility',
        'Love, Family & Relationships',
        NimitColors.rose,
        Icons.favorite_border,
        null,
        const CompatibilityScreen(),
      ),
      _Feature(
        'I Ching',
        'Ancient divination & daily hexagram',
        NimitColors.peach,
        Icons.wb_sunny_outlined,
        null,
        const DivinationScreen(),
      ),
    ];

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SizedBox(
              height: 172 + MediaQuery.of(context).padding.top,
              child: Stack(
                children: [
                  // No banner background: the header sits on the page colour.
                  // Full logo, centred at the top. Tap it for About Nimit.
                  SafeArea(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Semantics(
                          button: true,
                          label: tr('About Nimit'),
                          child: GestureDetector(
                            key: const Key('home-logo'),
                            behavior: HitTestBehavior.opaque,
                            onTap: () => showAboutNimit(context),
                            // The button's label replaces the image's.
                            child: const ExcludeSemantics(
                              child: NimitLogo(height: 84),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Language switch, top right (same as the intro screen).
                  SafeArea(
                    child: Align(
                      alignment: Alignment.topRight,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(0, 8, 12, 0),
                        child: LanguageToggle(state: state),
                      ),
                    ),
                  ),
                  // Greeting sits just above Today's Guidance.
                  Positioned(
                    left: 20,
                    right: 16,
                    bottom: 8,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _greeting(),
                          style: const TextStyle(
                            fontSize: 15,
                            color: NimitColors.ink,
                          ),
                        ),
                        InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => ProfileSwitcher.show(context),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  state.firstName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontFamily: kSerif,
                                    fontFamilyFallback: kSerifFallback,
                                    fontSize: 30,
                                    color: NimitColors.ink,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.expand_more,
                                color: NimitColors.ink,
                                size: 26,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            sliver: SliverList.list(
              children: [
                NimitCard(
                  onTap: () => _push(context, const DailyGuidanceScreen()),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text(
                            "Today's Guidance",
                            style: NimitText.section,
                          ),
                          TagChip(
                            'Personal Day ${report.personalDay}',
                            color: NimitColors.gold,
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '“${guidance.quote}”',
                        style: const TextStyle(
                          fontFamily: kSerif,
                          fontFamilyFallback: kSerifFallback,
                          fontSize: 15,
                          height: 1.45,
                          fontStyle: FontStyle.italic,
                          color: NimitColors.inkSoft,
                        ),
                      ),
                    ],
                  ),
                ),
                if (dm != null) ...[
                  const SizedBox(height: 10),
                  _NoblemanDaysCard(
                    dayMaster: dm,
                    onOpen: (d) => _push(
                      context,
                      BaziScreen(initialTab: 1, initialDate: d),
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                GridView.builder(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: features.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 8,
                    childAspectRatio: 0.88,
                  ),
                  itemBuilder: (context, i) {
                    final f = features[i];
                    return InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => _push(context, f.screen),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Column(
                          children: [
                            IconBadge(
                              icon: f.icon,
                              color: f.color,
                              text: f.badgeText,
                            ),
                            const SizedBox(height: 6),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                f.title,
                                maxLines: 1,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: NimitColors.ink,
                                ),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              f.subtitle,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: NimitText.caption.copyWith(fontSize: 10.5),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Feature {
  final String title;
  final String subtitle;
  final Color color;
  final IconData icon;
  final String? badgeText;
  final Widget screen;
  const _Feature(
    this.title,
    this.subtitle,
    this.color,
    this.icon,
    this.badgeText,
    this.screen,
  );
}

/// The next few Nobleman (天乙贵人) days for the profile's Day Master. Each
/// day, and the card itself, opens the BaZi calendar.
class _NoblemanDaysCard extends StatelessWidget {
  final Stem dayMaster;
  final ValueChanged<DateTime?> onOpen;
  const _NoblemanDaysCard({required this.dayMaster, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final days = <DateTime>[
      for (var i = 0; i < 60; i++)
        if (BaziService.isNoblemanDay(
          DateTime(today.year, today.month, today.day + i),
          dayMaster,
        ))
          DateTime(today.year, today.month, today.day + i),
    ].take(4).toList();

    return NimitCard(
      onTap: () => onOpen(null),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.auto_awesome, size: 18, color: NimitColors.gold),
              SizedBox(width: 8),
              Expanded(
                child: Text('Upcoming Nobleman Days', style: NimitText.section),
              ),
              Icon(Icons.chevron_right, color: NimitColors.inkMuted),
            ],
          ),
          const SizedBox(height: 2),
          const Text(
            'Days when helpful people and support come to you.',
            style: NimitText.caption,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final (i, d) in days.indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: _NobleDay(
                    date: d,
                    today: d == today,
                    pillar: BaziService.chartFor(d).day,
                    onTap: () => onOpen(d),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _NobleDay extends StatelessWidget {
  final DateTime date;
  final bool today;
  final Pillar pillar;
  final VoidCallback onTap;
  const _NobleDay({
    required this.date,
    required this.today,
    required this.pillar,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(14);
    return Material(
      color: today ? NimitColors.goldWash : NimitColors.creamDeep,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: today ? NimitColors.gold : Colors.transparent,
            ),
          ),
          child: Column(
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  today ? 'Today' : DateFormat('EEE').format(date),
                  maxLines: 1,
                  style: NimitText.caption,
                ),
              ),
              Text(
                L10n.digits(date.day),
                style: const TextStyle(
                  fontFamily: kSerif,
                  fontFamilyFallback: kSerifFallback,
                  fontSize: 22,
                  color: NimitColors.ink,
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  DateFormat('MMM').format(date),
                  maxLines: 1,
                  style: NimitText.caption,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                pillar.chars,
                style: const TextStyle(
                  fontSize: 13,
                  color: NimitColors.goldDeep,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
