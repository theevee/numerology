import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import '../../constants/numerology_interpretations.dart';
import '../../models/numerology_models.dart';
import '../app_state.dart';
import '../l10n/l10n.dart';
import '../services/karmic_content.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'calculate_screen.dart';
import 'karmic_detail_screen.dart';

/// The Advanced tab: the in-depth analysis. The birth grid (with its planes
/// and arrows), karmic debts and lessons in full, and business numbers. Core
/// numbers and cycles live on the Overview and Calendar tabs.
class AdvancedTab extends StatefulWidget {
  const AdvancedTab({super.key});

  @override
  State<AdvancedTab> createState() => _AdvancedTabState();
}

class _AdvancedTabState extends State<AdvancedTab> {
  int _section = 0;

  @override
  Widget build(BuildContext context) {
    final r = AppScope.of(context).report!;
    final grid = r.gridData;
    final suggestions = r.businessSuggestions;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      children: [
        UnderlineTabs(
          labels: const ['Business', 'Karma', 'Birth Grid'],
          selected: _section,
          onChanged: (i) => setState(() => _section = i),
        ),
        if (_section == 2) ...[
          const SectionTitle(
            'Birth Grid',
            padding: EdgeInsets.only(top: 16, bottom: 6),
          ),
          const Text(
            'The Pythagorean Grid plots every digit from your date of birth into 3 cosmic planes to reveal your innate strengths and life challenges.',
            style: NimitText.caption,
          ),
          const SizedBox(height: 12),
          _BirthGrid(grid: grid),
          if (grid.strengthArrows.isNotEmpty) ...[
            const SectionTitle('Arrows of Strength'),
            _ArrowsCard(arrows: grid.strengthArrows, color: NimitColors.gold),
          ],
          if (grid.challengeArrows.isNotEmpty) ...[
            const SectionTitle('Arrows to Grow'),
            _ArrowsCard(
              arrows: grid.challengeArrows,
              color: NimitColors.violet,
            ),
          ],
          const SectionTitle('The 3 Planes of Expression'),
          _PlanesCard(grid: grid),
        ],
        if (_section == 1) ...[
          SectionTitle(
            'Karmic Debt Numbers',
            padding: const EdgeInsets.only(top: 16, bottom: 10),
            trailing: _CountPill(
              r.karmicDebts.isEmpty ? 'CLEAR' : '${r.karmicDebts.length} FOUND',
              color: r.karmicDebts.isEmpty
                  ? NimitColors.jade
                  : NimitColors.rose,
            ),
          ),
          const Text(
            'Karmic debts (13, 14, 16, 19) highlight past-life imbalances that require conscious mastery in this incarnation.',
            style: NimitText.caption,
          ),
          const SizedBox(height: 12),
          if (r.karmicDebts.isEmpty)
            const _ClearCard(
              icon: Icons.verified_outlined,
              color: NimitColors.jade,
              title: 'No Major Karmic Debts Detected',
              body:
                  'Your core numbers are clear of the 13/4, 14/5, 16/7, and 19/1 karmic burdens. You can build forward without past karmic resistance.',
            )
          else
            for (final (i, d) in r.karmicDebts.indexed) ...[
              if (i > 0) const SizedBox(height: 10),
              _KarmicDebtCard(debt: d),
            ],
          SectionTitle(
            'Karmic Lessons (Missing Numbers)',
            trailing: _CountPill(
              '${r.karmicLessons.length} Missing',
              color: NimitColors.amber,
            ),
          ),
          const Text(
            'Numbers 1 through 9 absent from your birth name represent virtues your soul did not prioritize in the past and is invited to master now.',
            style: NimitText.caption,
          ),
          const SizedBox(height: 12),
          if (r.karmicLessons.isEmpty)
            const _ClearCard(
              icon: Icons.workspace_premium_outlined,
              color: NimitColors.gold,
              title: 'Complete Name Spectrum (All 1-9 Present)',
              body:
                  'Your name contains every digit from 1 to 9 at least once. You possess a well-rounded toolkit of human experiences.',
            )
          else
            NimitCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Column(
                children: [
                  for (final (i, n) in r.karmicLessons.indexed) ...[
                    if (i > 0) const Divider(height: 1),
                    _KarmicLessonRow(number: n),
                  ],
                ],
              ),
            ),
        ],
        if (_section == 0) ...[
          SectionTitle(
            'Top 3 numbers',
            padding: const EdgeInsets.only(top: 16, bottom: 6),
            trailing: _PillButton(
              label: 'Check my business',
              icon: Icons.storefront_outlined,
              onTap: () => openBusinessCalculator(context),
            ),
          ),
          const Text(
            'Numbers 1–9 ranked by how well they support your Life Path, Destiny, '
            'and Soul Urge. Steer a trading name, domain, registration number, or '
            'launch date toward the top of this list.',
            style: NimitText.caption,
          ),
          const SizedBox(height: 12),
          for (final s in suggestions.take(3)) ...[
            _BusinessTopCard(suggestion: s),
            const SizedBox(height: 10),
          ],
          if (suggestions.length > 3) ...[
            const SectionTitle(
              'Other numbers',
              padding: EdgeInsets.only(top: 10, bottom: 10),
            ),
            NimitCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Column(
                children: [
                  for (final (i, s) in suggestions.skip(3).indexed) ...[
                    if (i > 0) const Divider(height: 1),
                    _BusinessRow(suggestion: s),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          NimitCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      size: 20,
                      color: NimitColors.goldDeep,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Where to apply your number',
                        style: NimitText.section,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final a
                        in NumerologyInterpretations.businessNumberApplications)
                      TagChip(a, color: NimitColors.goldDeep),
                  ],
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// A small gold pill that sits on the right of a section title.
class _PillButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _PillButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: NimitColors.goldWash,
      shape: StadiumBorder(side: BorderSide(color: NimitColors.goldSoft)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: NimitColors.goldDeep),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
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

// ---------------------------------------------------------------- Birth grid

/// Digits laid out as the Pythagorean grid: mind on top, physical at bottom.
const _gridRows = [
  [3, 6, 9],
  [2, 5, 8],
  [1, 4, 7],
];

class _Plane {
  final String name;
  final String about;
  final IconData icon;
  final Color color;
  final List<int> digits;
  const _Plane(this.name, this.about, this.icon, this.color, this.digits);
}

const _planes = [
  _Plane(
    'Mind Plane',
    'Governs intellectual memory, logical thinking, imagination, and analytical capabilities.',
    Icons.psychology_outlined,
    NimitColors.teal,
    [3, 6, 9],
  ),
  _Plane(
    'Soul Plane',
    'Governs emotional sensitivity, empathy, spiritual intuition, artistic appreciation, and heart wisdom.',
    Icons.favorite_outline,
    NimitColors.violet,
    [2, 5, 8],
  ),
  _Plane(
    'Physical Plane',
    'Governs practical manifestation, physical stamina, patience, verbal articulation, and material execution.',
    Icons.fitness_center_outlined,
    NimitColors.amber,
    [1, 4, 7],
  ),
];

class _BirthGrid extends StatelessWidget {
  final PythagoreanGridData grid;
  const _BirthGrid({required this.grid});

  @override
  Widget build(BuildContext context) {
    return NimitCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          for (final (r, row) in _gridRows.indexed) ...[
            if (r > 0) const SizedBox(height: 8),
            Row(
              children: [
                SizedBox(
                  width: 6,
                  height: 72,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: _planes[r].color.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                for (final (c, d) in row.indexed) ...[
                  if (c > 0) const SizedBox(width: 8),
                  Expanded(
                    child: _GridCell(digit: d, count: grid.countFor(d)),
                  ),
                ],
              ],
            ),
          ],
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 14,
            runSpacing: 6,
            children: [
              for (final p in _planes)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: p.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(p.name, style: NimitText.caption),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GridCell extends StatelessWidget {
  final int digit;
  final int count;
  const _GridCell({required this.digit, required this.count});

  @override
  Widget build(BuildContext context) {
    final present = count > 0;
    return Container(
      height: 72,
      decoration: BoxDecoration(
        color: present
            ? Color.alphaBlend(
                NimitColors.gold.withValues(alpha: 0.12),
                NimitColors.card,
              )
            : NimitColors.cream,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: present ? NimitColors.goldSoft : NimitColors.border,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 6,
            left: 9,
            child: Text(
              '$digit',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: NimitColors.inkMuted,
              ),
            ),
          ),
          Center(
            child: present
                ? FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Text(
                        List.filled(count, '$digit').join(),
                        style: const TextStyle(
                          fontFamily: kSerif,
                          fontFamilyFallback: kSerifFallback,
                          fontSize: 24,
                          letterSpacing: 1,
                          color: NimitColors.ink,
                        ),
                      ),
                    ),
                  )
                : const Text(
                    '—',
                    style: TextStyle(fontSize: 16, color: NimitColors.inkMuted),
                  ),
          ),
          if (count > 1)
            Positioned(
              bottom: 5,
              right: 9,
              child: Text(
                '×$count',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: NimitColors.goldDeep,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PlanesCard extends StatelessWidget {
  final PythagoreanGridData grid;
  const _PlanesCard({required this.grid});

  @override
  Widget build(BuildContext context) {
    return NimitCard(
      child: Column(
        children: [
          for (final (i, p) in _planes.indexed) ...[
            if (i > 0) const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TintCircle(icon: p.icon, color: p.color, size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(p.name, style: NimitText.section),
                          ),
                          Text(
                            '${p.digits.where((d) => grid.countFor(d) > 0).length} of 3 present',
                            style: TextStyle(fontSize: 12, color: p.color),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(p.digits.join(' · '), style: NimitText.caption),
                      const SizedBox(height: 4),
                      Text(p.about, style: NimitText.body),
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

class _ArrowsCard extends StatelessWidget {
  final List<ArrowOfIndividuality> arrows;
  final Color color;
  const _ArrowsCard({required this.arrows, required this.color});

  @override
  Widget build(BuildContext context) {
    return NimitCard(
      child: Column(
        children: [
          for (final (i, a) in arrows.indexed) ...[
            if (i > 0) const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: color.withValues(alpha: 0.4)),
                  ),
                  child: Text(
                    a.numbers.join('-'),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: color,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(a.name, style: NimitText.section),
                      const SizedBox(height: 4),
                      Text(a.description, style: NimitText.body),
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

// ------------------------------------------------------------------- Karma

class _CountPill extends StatelessWidget {
  final String text;
  final Color color;
  const _CountPill(this.text, {required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

/// Shown when there are no karmic debts or no missing numbers.
class _ClearCard extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String body;
  const _ClearCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return NimitCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TintCircle(icon: icon, color: color, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: NimitText.section),
                const SizedBox(height: 4),
                Text(body, style: NimitText.body),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _KarmicDebtCard extends StatelessWidget {
  final KarmicDebt debt;
  const _KarmicDebtCard({required this.debt});

  @override
  Widget build(BuildContext context) {
    final d = debt;
    return NimitCard(
      onTap: () => openKarmicDetail(context, d.number, source: d.source),
      color: Color.alphaBlend(
        NimitColors.rose.withValues(alpha: 0.06),
        NimitColors.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              TintCircle(
                text: '${d.number}',
                color: NimitColors.rose,
                size: 42,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      KarmicContent.of(d.number)?.theme ?? d.title,
                      style: NimitText.section,
                    ),
                    const SizedBox(height: 2),
                    Text(d.source, style: NimitText.caption),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: NimitColors.rose),
            ],
          ),
          const SizedBox(height: 12),
          Text(d.lesson, style: NimitText.body),
        ],
      ),
    );
  }
}

class _KarmicLessonRow extends StatelessWidget {
  final int number;
  const _KarmicLessonRow({required this.number});

  @override
  Widget build(BuildContext context) {
    // "Missing 1: Needs to ..." -> "Needs to ...", the number is shown already.
    final about = tr(
      NumerologyInterpretations.karmicLessonDescriptions[number] ?? '',
    ).replaceFirst(RegExp(r'^[^:៖]*[:៖]\s*'), '');
    return InkWell(
      onTap: () => openKarmicDetail(context, number),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TintCircle(text: '$number', color: NimitColors.amber, size: 36),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    KarmicContent.of(number)?.theme ?? 'Number $number',
                    style: NimitText.section.copyWith(fontSize: 14.5),
                  ),
                  const SizedBox(height: 2),
                  Text(about, style: NimitText.body),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: NimitColors.inkMuted),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------- Business numbers

Color _fitColor(BusinessFit fit) => switch (fit) {
  BusinessFit.excellent => NimitColors.jade,
  BusinessFit.favorable => NimitColors.teal,
  BusinessFit.neutral => NimitColors.amber,
  BusinessFit.strained => NimitColors.rose,
};

String _archetypeOf(int n) =>
    NumerologyInterpretations.numberMeanings[n]?.archetype ?? 'Number $n';

void _openBusiness(BuildContext context, BusinessNumberSuggestion s) =>
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => BusinessNumberScreen(suggestion: s)),
    );

class _AffinityBar extends StatelessWidget {
  final int score;
  final Color color;
  const _AffinityBar({required this.score, required this.color});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: LinearProgressIndicator(
        value: score / 100,
        minHeight: 6,
        backgroundColor: NimitColors.border,
        valueColor: AlwaysStoppedAnimation(color),
      ),
    );
  }
}

class _BusinessTopCard extends StatelessWidget {
  final BusinessNumberSuggestion suggestion;
  const _BusinessTopCard({required this.suggestion});

  @override
  Widget build(BuildContext context) {
    final s = suggestion;
    final color = _fitColor(s.fit);
    return NimitCard(
      onTap: () => _openBusiness(context, s),
      color: Color.alphaBlend(color.withValues(alpha: 0.07), NimitColors.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              TintCircle(text: '${s.number}', color: color, size: 46),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_archetypeOf(s.number), style: NimitText.section),
                    const SizedBox(height: 2),
                    Text(
                      s.fit.label,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${s.affinityScore}%',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
              Icon(Icons.chevron_right, color: color),
            ],
          ),
          const SizedBox(height: 12),
          _AffinityBar(score: s.affinityScore, color: color),
          const SizedBox(height: 12),
          Text(s.ventureStyle, style: NimitText.body),
        ],
      ),
    );
  }
}

class _BusinessRow extends StatelessWidget {
  final BusinessNumberSuggestion suggestion;
  const _BusinessRow({required this.suggestion});

  @override
  Widget build(BuildContext context) {
    final s = suggestion;
    final color = _fitColor(s.fit);
    return InkWell(
      onTap: () => _openBusiness(context, s),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            TintCircle(text: '${s.number}', color: color, size: 36),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _archetypeOf(s.number),
                    style: NimitText.section.copyWith(fontSize: 14.5),
                  ),
                  Text(s.fit.label, style: NimitText.caption),
                ],
              ),
            ),
            Text(
              '${s.affinityScore}%',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
            const Icon(Icons.chevron_right, color: NimitColors.inkMuted),
          ],
        ),
      ),
    );
  }
}

/// One business number in full: why it scored as it did and what it suits.
class BusinessNumberScreen extends StatelessWidget {
  final BusinessNumberSuggestion suggestion;
  const BusinessNumberScreen({super.key, required this.suggestion});

  @override
  Widget build(BuildContext context) {
    final s = suggestion;
    final color = _fitColor(s.fit);
    final m = NumerologyInterpretations.numberMeanings[s.number];

    return DetailScaffold(
      title: 'Business Number',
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
                    '${s.number}',
                    style: TextStyle(
                      fontFamily: kSerif,
                      fontFamilyFallback: kSerifFallback,
                      fontSize: 38,
                      color: color,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  _archetypeOf(s.number),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: kSerif,
                    fontFamilyFallback: kSerifFallback,
                    fontSize: 22,
                    color: NimitColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${s.fit.label} · ${s.affinityScore}% affinity',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  s.ventureStyle,
                  textAlign: TextAlign.center,
                  style: NimitText.body,
                ),
              ],
            ),
          ),
          const SectionTitle('Why this score'),
          NimitCard(
            child: Column(
              children: [
                for (final (i, f) in s.factors.indexed) ...[
                  if (i > 0) const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${f.label} ${f.personalNumber}',
                          style: NimitText.section.copyWith(fontSize: 14.5),
                        ),
                      ),
                      Text(
                        'Weight ${(f.weight * 100).round()}%',
                        style: NimitText.caption,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: _AffinityBar(score: f.harmony, color: color),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 40,
                        child: Text(
                          '${f.harmony}%',
                          textAlign: TextAlign.end,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: color,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 14),
                const Divider(height: 1),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Expanded(
                      child: Text('Overall affinity', style: NimitText.section),
                    ),
                    Text(
                      '${s.affinityScore}%',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (m != null) ...[
            const SectionTitle('In business'),
            NimitCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(m.businessDescription, style: NimitText.body),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final k in m.keywords) TagChip(k, color: color),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
