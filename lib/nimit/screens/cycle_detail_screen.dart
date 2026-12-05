import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import '../../constants/numerology_interpretations.dart';
import '../l10n/l10n.dart';
import '../services/cycle_insights.dart';
import '../theme.dart';
import '../widgets/cycle_insight_view.dart';
import '../widgets/common.dart';

/// Splits a translated guidance line such as "Year 6: Family, Home. Dedicate
/// your energy..." or "Completion. Finish, let go..." into its heading and the
/// rest. Works on English and Khmer (which ends sentences with ។ and uses ៖).
(String, String) splitGuidance(String translated) {
  var s = translated.replaceFirst(RegExp(r'^[^.។:៖]*[:៖]\s*'), '');
  final end = RegExp(r'[.។]\s*').firstMatch(s);
  if (end == null) return (s, '');
  return (s.substring(0, end.start), s.substring(end.end).trim());
}

/// Full guidance for a Personal Month or Personal Year.
class CycleDetailScreen extends StatelessWidget {
  /// 'Personal Month' or 'Personal Year'.
  final String title;
  final int number;

  /// When it applies, e.g. "December 2026" or "2026".
  final String caption;

  /// The English guidance line; translated here, then split.
  final String guidance;
  final Color color;

  /// Deeper guidance: meaning, embrace / avoid, areas of life, affirmation.
  final CycleInsight? insight;

  /// Extra sections under the number's energy (coming months, the cycle...).
  final List<Widget> extra;

  const CycleDetailScreen({
    super.key,
    required this.title,
    required this.number,
    required this.caption,
    required this.guidance,
    required this.color,
    this.insight,
    this.extra = const [],
  });

  @override
  Widget build(BuildContext context) {
    final (heading, body) = splitGuidance(tr(guidance));
    final meaning = NumerologyInterpretations.numberMeanings[number];

    return DetailScaffold(
      title: title,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
            decoration: BoxDecoration(
              color: Color.alphaBlend(
                color.withValues(alpha: 0.08),
                NimitColors.card,
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: color.withValues(alpha: 0.3)),
            ),
            child: Column(
              children: [
                Container(
                  width: 84,
                  height: 84,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color.withValues(alpha: 0.12),
                    border: Border.all(color: color, width: 2),
                  ),
                  child: Text(
                    L10n.digits(number),
                    style: TextStyle(
                      fontFamily: kSerif,
                      fontFamilyFallback: kSerifFallback,
                      fontSize: 38,
                      color: color,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(caption, style: NimitText.caption),
                const SizedBox(height: 2),
                Text(
                  heading,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: kSerif,
                    fontFamilyFallback: kSerifFallback,
                    fontSize: 22,
                    color: NimitColors.ink,
                  ),
                ),
                if (body.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    body,
                    textAlign: TextAlign.center,
                    style: NimitText.body,
                  ),
                ],
              ],
            ),
          ),
          if (insight != null) ...cycleInsightSections(insight!),
          if (meaning != null) ...[
            SectionTitle('Energy of $number'),
            NimitCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(meaning.title, style: NimitText.section),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final k in meaning.keywords)
                        TagChip(k, color: color),
                    ],
                  ),
                ],
              ),
            ),
          ],
          ...extra,
        ],
      ),
    );
  }
}
