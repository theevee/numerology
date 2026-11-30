import 'dart:ui' as ui;
import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import '../app_state.dart';
import '../services/ad_service.dart';
import '../services/guidance_service.dart';
import '../services/khmer_calendar_service.dart';
import '../services/khmer_year_service.dart';
import '../theme.dart';
import '../widgets/art.dart';
import '../widgets/common.dart';
import 'astrology_screen.dart';
import 'bazi_screen.dart';
import 'compatibility_screen.dart';
import 'daily_guidance_screen.dart';
import 'divination_screen.dart';
import 'khmer_calendar_screen.dart';
import 'numerology_screen.dart';
import 'profile_switcher.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onOpenReadings;
  final VoidCallback onOpenProfile;

  const HomeScreen({
    super.key,
    required this.onOpenReadings,
    required this.onOpenProfile,
  });

  static const _shadow = [
    Shadow(color: Color(0x66000000), blurRadius: 8, offset: Offset(0, 1)),
  ];

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning,';
    if (h < 18) return 'Good afternoon,';
    return 'Good evening,';
  }

  void _push(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    AdService.instance.maybeShowInterstitial();
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final report = state.report!;
    final guidance = GuidanceService.forPersonalDay(report.personalDay);
    final dm = state.bazi?.dayMaster;
    final lunar = KhmerCalendarService.lunarOf(DateTime.now());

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
        'Khmer Calendar',
        'Sacred Days & Holidays',
        NimitColors.jade,
        Icons.calendar_month_outlined,
        // Today's lunar day, e.g. ១៣ for 13 Roch.
        KhmerYearService.khmerDigits(lunar.phaseDay),
        const KhmerCalendarScreen(),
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
              height: 360 + MediaQuery.of(context).padding.top,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.asset(
                      'assets/images/home_bg.jpg',
                      fit: BoxFit.cover,
                      // Sky for the logo, then the temple and its reflection.
                      alignment: const Alignment(0, -0.12),
                    ),
                  ),
                  // Darken the top for legible text; fade into the page below.
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.38),
                            Colors.black.withValues(alpha: 0),
                            NimitColors.cream.withValues(alpha: 0),
                            NimitColors.cream,
                          ],
                          stops: const [0, 0.42, 0.78, 1],
                        ),
                      ),
                    ),
                  ),
                  // Full logo, centred at the top. A blurred dark copy behind
                  // it keeps the gold lettering readable against the sky.
                  SafeArea(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Stack(
                          children: [
                            for (final (blur, alpha) in const [
                              (9.0, 0.55),
                              (2.5, 0.8),
                            ])
                              ImageFiltered(
                                imageFilter: ui.ImageFilter.blur(
                                  sigmaX: blur,
                                  sigmaY: blur,
                                ),
                                child: ColorFiltered(
                                  colorFilter: ColorFilter.mode(
                                    Colors.black.withValues(alpha: alpha),
                                    BlendMode.srcIn,
                                  ),
                                  child: const NimitLogo(height: 100),
                                ),
                              ),
                            const NimitLogo(height: 100),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SafeArea(
                    child: Align(
                      alignment: Alignment.topRight,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(0, 12, 16, 0),
                        child: GestureDetector(
                          onTap: onOpenProfile,
                          child: CircleAvatar(
                            radius: 19,
                            backgroundColor: Colors.white.withValues(
                              alpha: 0.9,
                            ),
                            child: Text(
                              state.firstName[0].toUpperCase(),
                              style: TextStyle(
                                color: profileColor(state.active!),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Greeting sits just above Today's Guidance.
                  Positioned(
                    left: 20,
                    right: 16,
                    bottom: 14,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _greeting(),
                          style: const TextStyle(
                            fontSize: 15,
                            color: Colors.white,
                            shadows: _shadow,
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
                                    color: Colors.white,
                                    shadows: _shadow,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.expand_more,
                                color: Colors.white,
                                size: 26,
                                shadows: _shadow,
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
                      const SizedBox(height: 10),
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
                // About 30% less than before, when the grid also added the
                // status bar height above itself.
                const SizedBox(height: 32),
                GridView.builder(
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: features.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.78,
                  ),
                  itemBuilder: (context, i) {
                    final f = features[i];
                    return InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () => _push(context, f.screen),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Column(
                          children: [
                            IconBadge(
                              icon: f.icon,
                              color: f.color,
                              text: f.badgeText,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              f.title,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: NimitColors.ink,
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
