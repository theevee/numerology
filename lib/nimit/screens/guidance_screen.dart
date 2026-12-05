import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import '../app_state.dart';
import '../services/khmer_day_omen_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/guidance_carousel.dart';
import '../widgets/guidance_slides.dart';
import 'khmer_metaphysics_screen.dart';

/// Today's, this month's and this year's guidance from each of the four
/// systems, one tab each.
class GuidanceScreen extends StatefulWidget {
  const GuidanceScreen({super.key});

  static const tabs = ['Numerology', 'Astrology', 'BaZi', 'Khmer'];

  @override
  State<GuidanceScreen> createState() => _GuidanceScreenState();
}

class _GuidanceScreenState extends State<GuidanceScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final birth = state.active!.birthDate;
    final today = DateUtils.dateOnly(DateTime.now());
    final slides = switch (_tab) {
      0 => numerologySlides(context, birth, today),
      1 => astrologySlides(context, state.chart!.sun.sign, today),
      2 => baziSlides(context, state.bazi!, birth, today),
      _ => khmerSlides(
        context,
        KhmerDayOmenService.animalOfBirth(birth),
        today,
        onOpenCalendar: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const KhmerMetaphysicsScreen()),
        ),
      ),
    };

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const SizedBox(
              height: 52,
              child: Center(child: Text('Guidance', style: NimitText.title)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: SegmentTabs(
                labels: GuidanceScreen.tabs,
                selected: _tab,
                onChanged: (i) => setState(() => _tab = i),
              ),
            ),
            Expanded(
              child: SwipeTabs(
                selected: _tab,
                count: GuidanceScreen.tabs.length,
                onChanged: (i) => setState(() => _tab = i),
                child: ListView(
                  key: PageStorageKey('guidance-$_tab'),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  children: [
                    for (final (i, s) in slides.indexed) ...[
                      if (i > 0) const SizedBox(height: 12),
                      GestureDetector(
                        onTap: s.onTap,
                        child: GuidanceSlideCard(slide: s),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
