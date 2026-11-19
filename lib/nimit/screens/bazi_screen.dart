import 'dart:math' as math;
import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import '../app_state.dart';
import '../services/bazi_service.dart';
import '../services/nimit_store.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/bazi_views.dart';
import '../widgets/save_reading.dart';

Color colorOf(WuXing e) => switch (e) {
  WuXing.wood => NimitColors.wood,
  WuXing.fire => NimitColors.fire,
  WuXing.earth => NimitColors.earth,
  WuXing.metal => NimitColors.metal,
  WuXing.water => NimitColors.water,
};

class BaziScreen extends StatefulWidget {
  const BaziScreen({super.key});

  @override
  State<BaziScreen> createState() => _BaziScreenState();
}

class _BaziScreenState extends State<BaziScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final chart = state.bazi!;
    final dm = chart.dayMaster;
    final profile = state.active!;

    return DetailScaffold(
      title: 'BaZi',
      tabs: baziTabs,
      selectedTab: _tab,
      onTabChanged: (i) => setState(() => _tab = i),
      actions: [
        SaveReadingButton(
          kind: ReadingKind.bazi,
          title: '${dm.polarity} ${dm.element.label} Day Master',
          summary:
              '${chart.year.chars} ${chart.month.chars} ${chart.day.chars} · ${profile.fullName}',
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          BaziTabContent(
            tab: _tab,
            chart: chart,
            birth: profile.birthDate,
            hourNote: chart.hour == null
                ? 'Add your time of birth in My Profile to see the Hour pillar.'
                : 'Hour pillar from your birth time ${profile.birthTimeLabel}.',
            male: profile.isMale,
            onGender: state.setGender,
          ),
        ],
      ),
    );
  }
}

String _join(List<String> items) {
  if (items.length <= 1) return items.join();
  return '${items.sublist(0, items.length - 1).join(', ')} and ${items.last}';
}

class PillarCard extends StatelessWidget {
  final String label;
  final Pillar? pillar;
  final bool highlight;

  const PillarCard({
    super.key,
    required this.label,
    this.pillar,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final p = pillar;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: highlight ? NimitColors.goldWash : NimitColors.card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: highlight ? NimitColors.goldSoft : NimitColors.border,
          ),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: NimitColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            if (p == null) ...[
              const Text(
                '?',
                style: TextStyle(fontSize: 26, color: NimitColors.inkMuted),
              ),
              const SizedBox(height: 18),
              const Text(
                '?',
                style: TextStyle(fontSize: 26, color: NimitColors.inkMuted),
              ),
              const SizedBox(height: 4),
              const Text('Unknown', style: NimitText.caption),
            ] else ...[
              Text(
                p.stem.element.label,
                style: TextStyle(fontSize: 11, color: colorOf(p.stem.element)),
              ),
              Text(
                p.stem.char,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w500,
                  color: colorOf(p.stem.element),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                p.branch.char,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w500,
                  color: colorOf(p.branch.element),
                ),
              ),
              Text(
                p.branch.animal,
                style: NimitText.caption.copyWith(fontSize: 10.5),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class ElementBars extends StatelessWidget {
  final Map<WuXing, int> percents;
  const ElementBars({super.key, required this.percents});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final e in WuXing.values)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: colorOf(e),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 50,
                  child: Text(
                    e.label,
                    style: const TextStyle(
                      fontSize: 13,
                      color: NimitColors.ink,
                    ),
                  ),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: percents[e]! / 100,
                      minHeight: 9,
                      color: colorOf(e),
                      backgroundColor: NimitColors.creamDeep,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                SizedBox(
                  width: 36,
                  child: Text(
                    '${percents[e]}%',
                    textAlign: TextAlign.right,
                    style: NimitText.caption.copyWith(
                      color: NimitColors.inkSoft,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// The five-element generating/controlling cycle with this chart's counts.
class ElementCycle extends StatelessWidget {
  final Map<WuXing, int> counts;
  final WuXing dayMaster;
  const ElementCycle({
    super.key,
    required this.counts,
    required this.dayMaster,
  });

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.infinite,
    painter: _CyclePainter(counts, dayMaster),
  );
}

class _CyclePainter extends CustomPainter {
  final Map<WuXing, int> counts;
  final WuXing dayMaster;
  _CyclePainter(this.counts, this.dayMaster);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = math.min(size.width, size.height) / 2 - 30;
    Offset pos(int i) {
      final a = -math.pi / 2 + i * 2 * math.pi / 5;
      return c + Offset(math.cos(a), math.sin(a)) * r;
    }

    // Controlling star
    for (int i = 0; i < 5; i++) {
      canvas.drawLine(
        pos(i),
        pos((i + 2) % 5),
        Paint()
          ..color = NimitColors.inkMuted.withValues(alpha: 0.3)
          ..strokeWidth = 1,
      );
    }
    // Generating circle
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = NimitColors.gold.withValues(alpha: 0.5)
        ..strokeWidth = 1.5,
    );
    for (int i = 0; i < 5; i++) {
      final a = -math.pi / 2 + (i + 0.5) * 2 * math.pi / 5;
      final p = c + Offset(math.cos(a), math.sin(a)) * r;
      final tangent = a + math.pi / 2;
      final path = Path()
        ..moveTo(p.dx + math.cos(tangent) * 6, p.dy + math.sin(tangent) * 6)
        ..lineTo(
          p.dx + math.cos(tangent + 2.5) * 6,
          p.dy + math.sin(tangent + 2.5) * 6,
        )
        ..lineTo(
          p.dx + math.cos(tangent - 2.5) * 6,
          p.dy + math.sin(tangent - 2.5) * 6,
        )
        ..close();
      canvas.drawPath(path, Paint()..color = NimitColors.gold);
    }

    for (final e in WuXing.values) {
      final p = pos(e.index);
      final n = counts[e]!;
      final radius = 22.0 + n * 3;
      canvas.drawCircle(p, radius, Paint()..color = colorOf(e));
      if (e == dayMaster) {
        canvas.drawCircle(
          p,
          radius + 4,
          Paint()
            ..style = PaintingStyle.stroke
            ..color = NimitColors.goldDeep
            ..strokeWidth = 2,
        );
      }
      final tp = TextPainter(
        text: TextSpan(
          children: [
            TextSpan(
              text: '${e.hanzi}\n',
              style: const TextStyle(
                fontSize: 16,
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
            TextSpan(
              text: '$n',
              style: const TextStyle(fontSize: 11, color: Colors.white),
            ),
          ],
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, p - Offset(tp.width / 2, tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _CyclePainter old) =>
      old.counts != counts || old.dayMaster != dayMaster;
}

/// Day Master profile, favourable elements, zodiac and the element guide.
class BaziAnalysisView extends StatelessWidget {
  final BaziChart chart;
  const BaziAnalysisView({super.key, required this.chart});

  @override
  Widget build(BuildContext context) {
    final dm = chart.dayMaster;
    final fav = chart.favourableElements;
    final missing = chart.missingElements;
    final animal = chart.year.branch.animal;
    final percents = chart.elementPercents;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 14),
        NimitCard(
          color: NimitColors.goldWash,
          child: Column(
            children: [
              Text(
                dm.char,
                style: TextStyle(
                  fontSize: 48,
                  color: colorOf(dm.element),
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '${dm.polarity} ${dm.element.label} Day Master',
                style: NimitText.title,
              ),
              const SizedBox(height: 4),
              Text(
                chart.isStrong
                    ? 'A strong Day Master: well supported, ready to give and act.'
                    : 'A weak Day Master: thrives with support and good timing.',
                style: NimitText.body,
                textAlign: TextAlign.center,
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
                  for (final e in fav)
                    TagChip('${e.hanzi} ${e.label}', color: colorOf(e)),
                ],
              ),
              const SizedBox(height: 12),
              _Row('Lucky colours', fav.map((e) => e.colors).join(' · ')),
              _Row('Good directions', fav.map((e) => e.direction).join(', ')),
              _Row('Best seasons', fav.map((e) => e.season).join(', ')),
            ],
          ),
        ),
        const SectionTitle('Your Chinese Zodiac'),
        NimitCard(
          child: Row(
            children: [
              TintCircle(
                text: chart.year.branch.char,
                color: colorOf(chart.year.branch.element),
                size: 48,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${chart.year.stem.element.label} $animal',
                      style: NimitText.section,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Born in a ${chart.year.stem.polarity} ${chart.year.stem.element.label} year of the $animal (${chart.year.stem.char}${chart.year.branch.char}).',
                      style: NimitText.body,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (missing.isNotEmpty) ...[
          const SectionTitle('Missing Elements'),
          NimitCard(
            child: Text(
              'Your known pillars, including hidden stems, contain no ${_join(missing.map((e) => e.label).toList())}. '
              'Bringing in ${missing.map((e) => e.colors.split(',').first.toLowerCase()).join(' and ')} tones, '
              'or activities linked to ${missing.map((e) => e.season.toLowerCase()).join(' and ')}, can help restore balance.',
              style: NimitText.body,
            ),
          ),
        ],
        const SectionTitle('Relationships of Your Element'),
        NimitCard(
          child: Column(
            children: [
              _Row('Nourished by', dm.element.producedBy.label),
              _Row('You nourish', dm.element.produces.label),
              _Row('You shape', dm.element.controls.label),
              _Row('Shaped by', dm.element.controlledBy.label),
            ],
          ),
        ),
        const SectionTitle('Element Guide'),
        for (final e in WuXing.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: NimitCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TintCircle(text: e.hanzi, color: colorOf(e)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${e.label} · ${percents[e]}% of your chart',
                          style: NimitText.section,
                        ),
                        const SizedBox(height: 4),
                        Text(e.nature, style: NimitText.body),
                        const SizedBox(height: 6),
                        Text(
                          '${e.season} · ${e.direction} · ${e.colors}',
                          style: NimitText.caption,
                        ),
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

class _Row extends StatelessWidget {
  final String label;
  final String value;
  const _Row(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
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
            child: Text(value, style: NimitText.body.copyWith(height: 1.3)),
          ),
        ],
      ),
    );
  }
}
