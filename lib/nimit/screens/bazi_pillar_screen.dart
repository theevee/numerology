import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import '../services/bazi_reading.dart';
import '../services/bazi_service.dart';
import '../theme.dart';
import '../widgets/bazi_views.dart' show PillarChars;
import '../widgets/common.dart';
import 'bazi_screen.dart' show colorOf;

Color toneColor(String tone) => switch (tone) {
  'Favourable' => NimitColors.jade,
  'Mixed' => NimitColors.amber,
  _ => NimitColors.fire,
};

/// Detail for one ten-year luck pillar or one annual pillar.
class BaziPillarScreen extends StatelessWidget {
  final PillarReading reading;
  final String title;
  final String period;

  const BaziPillarScreen({
    super.key,
    required this.reading,
    required this.title,
    required this.period,
  });

  static void open(
    BuildContext context, {
    required PillarReading reading,
    required String title,
    required String period,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            BaziPillarScreen(reading: reading, title: title, period: period),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = reading;
    final p = r.pillar;
    final stars = r.stars;
    final tone = r.tone;

    return DetailScaffold(
      title: title,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          NimitCard(
            child: Column(
              children: [
                PillarChars(p, size: 72, highlight: true),
                const SizedBox(height: 12),
                Text(
                  '${p.stem.pinyin} ${p.branch.animal} · ${p.chars}',
                  style: NimitText.section,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 2),
                Text(
                  '${p.stem.polarity} ${p.stem.element.label} over ${p.branch.element.label} ${p.branch.animal}',
                  style: NimitText.caption,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(period, style: NimitText.caption),
                const SizedBox(height: 10),
                TagChip(tone, color: toneColor(tone)),
                const SizedBox(height: 14),
                Text(r.summary, style: NimitText.body),
                if (!r.annual) ...[
                  const SizedBox(height: 8),
                  const Text(
                    'The stem (top) leads the first five years of the decade, the branch (bottom) the last five.',
                    style: NimitText.caption,
                  ),
                ],
              ],
            ),
          ),
          const SectionTitle('Element Energy'),
          NimitCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (p.stem.element == p.branch.element)
                  _ElementLine(
                    label: 'Stem ${p.stem.char} and branch ${p.branch.char}',
                    element: p.stem.element,
                    favourable: r.isFavourable(p.stem.element),
                    text:
                        'Both halves are ${p.stem.element.label}, so its energy is doubled. ${elementEffect(p.stem.element, r.chart)}',
                  )
                else ...[
                  _ElementLine(
                    label: 'Stem ${p.stem.char}',
                    element: p.stem.element,
                    favourable: r.isFavourable(p.stem.element),
                    text: elementEffect(p.stem.element, r.chart),
                  ),
                  const Divider(height: 22),
                  _ElementLine(
                    label: 'Branch ${p.branch.char}',
                    element: p.branch.element,
                    favourable: r.isFavourable(p.branch.element),
                    text: elementEffect(p.branch.element, r.chart),
                  ),
                ],
                const SizedBox(height: 10),
                Text(
                  'Hidden in ${p.branch.char}: ${p.branch.hiddenStems.map((h) => '${h.$1.char} ${h.$1.element.label}').join(', ')}.',
                  style: NimitText.caption,
                ),
              ],
            ),
          ),
          const SectionTitle('Ten Gods'),
          _GodCard(god: r.stemGod, position: 'Stem'),
          if (r.branchGod != r.stemGod) ...[
            const SizedBox(height: 10),
            _GodCard(god: r.branchGod, position: 'Branch'),
          ],
          const SectionTitle('Stars'),
          if (stars.isEmpty)
            const NimitCard(
              child: Text(
                'No special stars are triggered. The period follows its elements and Ten Gods.',
                style: NimitText.body,
              ),
            )
          else
            NimitCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: Column(
                children: [
                  for (final (i, s) in stars.indexed) ...[
                    if (i > 0) const Divider(height: 1),
                    _StarRow(star: s),
                  ],
                ],
              ),
            ),
          const SectionTitle('Suggestions'),
          NimitCard(
            color: NimitColors.goldWash,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final s in r.suggestions)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 6, right: 8),
                          child: Icon(
                            Icons.circle,
                            size: 6,
                            color: NimitColors.goldDeep,
                          ),
                        ),
                        Expanded(child: Text(s, style: NimitText.body)),
                      ],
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

class _ElementLine extends StatelessWidget {
  final String label;
  final WuXing element;
  final bool favourable;
  final String text;

  const _ElementLine({
    required this.label,
    required this.element,
    required this.favourable,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            TintCircle(text: element.hanzi, color: colorOf(element), size: 34),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '$label · ${element.label}',
                style: NimitText.section.copyWith(fontSize: 15),
              ),
            ),
            TagChip(
              favourable ? 'Helps you' : 'Use with care',
              color: favourable ? NimitColors.jade : NimitColors.amber,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(text, style: NimitText.body),
      ],
    );
  }
}

class _GodCard extends StatelessWidget {
  final TenGod god;
  final String position;
  const _GodCard({required this.god, required this.position});

  @override
  Widget build(BuildContext context) {
    return NimitCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              TintCircle(text: god.hanzi.characters.first, size: 34),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${god.label} ${god.hanzi}',
                      style: NimitText.section.copyWith(fontSize: 15),
                    ),
                    Text('$position · ${god.theme}', style: NimitText.caption),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _Labeled('Brings', god.strength, NimitColors.jade),
          const SizedBox(height: 6),
          _Labeled('Watch for', god.caution, NimitColors.fire),
        ],
      ),
    );
  }
}

class _Labeled extends StatelessWidget {
  final String label;
  final String text;
  final Color color;
  const _Labeled(this.label, this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$label  ',
            style: TextStyle(fontWeight: FontWeight.w600, color: color),
          ),
          TextSpan(text: text),
        ],
      ),
      style: NimitText.body,
    );
  }
}

class _StarRow extends StatelessWidget {
  final BaziStar star;
  const _StarRow({required this.star});

  @override
  Widget build(BuildContext context) {
    final color = star.lucky ? NimitColors.gold : NimitColors.fire;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TintCircle(
            icon: star.lucky ? Icons.auto_awesome : Icons.warning_amber_rounded,
            color: color,
            size: 34,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${star.name} ${star.hanzi}',
                  style: NimitText.section.copyWith(fontSize: 15),
                ),
                const SizedBox(height: 2),
                Text(star.meaning, style: NimitText.body),
                const SizedBox(height: 4),
                Text(
                  star.advice,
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
