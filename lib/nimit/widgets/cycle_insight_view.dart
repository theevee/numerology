import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import '../services/cycle_insights.dart';
import '../theme.dart';
import 'common.dart';

/// The sections that explain a Personal Year or Month in depth: what it means,
/// what to embrace and avoid, love / work / wellbeing, and an affirmation.
List<Widget> cycleInsightSections(CycleInsight i) => [
  if (i.focus.isNotEmpty) ...[
    const SectionTitle('What it means'),
    NimitCard(child: Text(i.focus, style: NimitText.body)),
  ],
  if (i.embrace.isNotEmpty) ...[
    const SizedBox(height: 12),
    InsightListCard(
      title: 'Embrace',
      icon: Icons.check_circle_outline,
      color: NimitColors.jade,
      items: i.embrace,
    ),
  ],
  if (i.watch.isNotEmpty) ...[
    const SizedBox(height: 12),
    InsightListCard(
      title: 'Watch out for',
      icon: Icons.error_outline,
      color: NimitColors.fire,
      items: i.watch,
    ),
  ],
  const SectionTitle('Areas of life'),
  InsightAreasCard(insight: i),
  const SizedBox(height: 12),
  AffirmationCard(text: i.affirmation),
];

/// A titled card of short points, each with a coloured dot.
class InsightListCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final List<String> items;

  const InsightListCard({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return NimitCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(title, style: NimitText.section),
            ],
          ),
          const SizedBox(height: 6),
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 8, left: 6, right: 12),
                    child: Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Expanded(child: Text(item, style: NimitText.body)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Love, work & money, and wellbeing for one period.
class InsightAreasCard extends StatelessWidget {
  final CycleInsight insight;
  const InsightAreasCard({super.key, required this.insight});

  @override
  Widget build(BuildContext context) {
    final rows = [
      (Icons.favorite_outline, NimitColors.rose, 'Love', insight.love),
      (Icons.work_outline, NimitColors.amber, 'Work & money', insight.work),
      (Icons.spa_outlined, NimitColors.jade, 'Wellbeing', insight.wellbeing),
    ];
    return NimitCard(
      child: Column(
        children: [
          for (final (i, r) in rows.indexed) ...[
            if (i > 0) const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TintCircle(icon: r.$1, color: r.$2, size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.$3, style: NimitText.section),
                      const SizedBox(height: 2),
                      Text(r.$4, style: NimitText.body),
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

/// A short affirmation to carry through the period.
class AffirmationCard extends StatelessWidget {
  final String text;
  const AffirmationCard({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return NimitCard(
      color: NimitColors.goldWash,
      child: Column(
        children: [
          const Text('Affirmation', style: NimitText.caption),
          const SizedBox(height: 6),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: kSerif,
              fontFamilyFallback: kSerifFallback,
              fontStyle: FontStyle.italic,
              fontSize: 17,
              height: 1.4,
              color: NimitColors.ink,
            ),
          ),
        ],
      ),
    );
  }
}
