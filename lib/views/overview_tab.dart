import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import 'package:numerology/nimit/l10n/l10n.dart';
import 'package:intl/intl.dart';
import '../constants/app_theme.dart';
import '../constants/numerology_interpretations.dart';
import '../models/numerology_models.dart';
import '../widgets/number_card.dart';
import '../widgets/calculation_breakdown_sheet.dart';

class OverviewTab extends StatelessWidget {
  final FullNumerologyReport report;
  final VoidCallback onEditProfile;

  const OverviewTab({
    super.key,
    required this.report,
    required this.onEditProfile,
  });

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMMM dd, yyyy');
    final lifePathMeaning =
        NumerologyInterpretations.numberMeanings[report.lifePath.number];
    final destinyMeaning =
        NumerologyInterpretations.numberMeanings[report.destiny.number];
    final soulUrgeMeaning =
        NumerologyInterpretations.numberMeanings[report.soulUrge.number];
    final personalityMeaning =
        NumerologyInterpretations.numberMeanings[report.personality.number];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Profile Hero Header Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.surfaceLight, AppColors.surfaceCard],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.purpleLight.withOpacity(0.3)),
            boxShadow: [
              BoxShadow(
                color: AppColors.purpleDark.withOpacity(0.25),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          report.profile.fullName,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.cake_outlined,
                              size: 14,
                              color: AppColors.gold,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              dateFormat.format(report.profile.birthDate),
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: onEditProfile,
                    icon: const Icon(Icons.edit_note, color: AppColors.gold),
                    tooltip: tr('Edit Profile'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surface.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.surfaceBorder),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.auto_awesome,
                      color: AppColors.gold,
                      size: 18,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Life Archetype: ${lifePathMeaning?.archetype ?? "The Mystic"}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.goldLight,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Section Title: Core Blueprint
        const Row(
          children: [
            Icon(Icons.workspace_premium, color: AppColors.gold, size: 20),
            SizedBox(width: 8),
            Text(
              'Core Blueprint Numbers',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'Tap any number to read its full meaning.',
          style: TextStyle(fontSize: 12, color: AppColors.textMuted),
        ),
        const SizedBox(height: 14),

        // 2x2 Grid of Core Numbers
        Row(
          children: [
            Expanded(
              child: NumberCard(
                number: report.lifePath.number,
                label: 'LIFE PATH',
                subtitle: 'Soul journey & life destiny',
                icon: Icons.alt_route,
                isPrimary: true,
                isMaster: report.lifePath.isMasterNumber,
                onTap: () {
                  CalculationBreakdownSheet.show(
                    context,
                    number: report.lifePath.number,
                    categoryTitle: 'Life Path Number',
                    calculationTrail: report.lifePath.calculationTrail,
                    detailedDescription:
                        lifePathMeaning?.lifePathDescription ?? '',
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: NumberCard(
                number: report.destiny.number,
                label: 'DESTINY',
                subtitle: 'Talents & life purpose',
                icon: Icons.stars,
                isMaster: report.destiny.isMasterNumber,
                onTap: () {
                  CalculationBreakdownSheet.show(
                    context,
                    number: report.destiny.number,
                    categoryTitle: 'Destiny / Expression Number',
                    calculationTrail: report.destiny.calculationTrail,
                    detailedDescription:
                        destinyMeaning?.destinyDescription ?? '',
                  );
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: NumberCard(
                number: report.soulUrge.number,
                label: 'SOUL URGE',
                subtitle: 'Inner desires & cravings',
                icon: Icons.favorite_border,
                isMaster: report.soulUrge.isMasterNumber,
                onTap: () {
                  CalculationBreakdownSheet.show(
                    context,
                    number: report.soulUrge.number,
                    categoryTitle: 'Soul Urge / Heart’s Desire',
                    calculationTrail: report.soulUrge.calculationTrail,
                    detailedDescription:
                        soulUrgeMeaning?.soulUrgeDescription ?? '',
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: NumberCard(
                number: report.personality.number,
                label: 'PERSONALITY',
                subtitle: 'Outer aura & first impressions',
                icon: Icons.face,
                isMaster: report.personality.isMasterNumber,
                onTap: () {
                  CalculationBreakdownSheet.show(
                    context,
                    number: report.personality.number,
                    categoryTitle: 'Personality Number',
                    calculationTrail: report.personality.calculationTrail,
                    detailedDescription:
                        personalityMeaning?.personalityDescription ?? '',
                  );
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 28),

        // Auxiliary Supporting Numbers
        const Row(
          children: [
            Icon(Icons.tune, color: AppColors.purpleLight, size: 20),
            SizedBox(width: 8),
            Text(
              'Supporting Vibrations',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        _buildAuxiliaryRow(
          context,
          icon: Icons.cake,
          label: 'Birthday Number',
          number: report.birthdayNumber,
          description: 'Special innate gifts from the day of your birth.',
          trail:
              'Day ${report.profile.birthDate.day} reduced = ${report.birthdayNumber}',
        ),
        const SizedBox(height: 10),
        _buildAuxiliaryRow(
          context,
          icon: Icons.wb_sunny_outlined,
          label: 'Attitude / Sun Number',
          number: report.attitudeNumber,
          description:
              'How you naturally respond to new situations and challenges.',
          trail:
              'Month ${report.profile.birthDate.month} + Day ${report.profile.birthDate.day} = ${report.attitudeNumber}',
        ),
        const SizedBox(height: 10),
        _buildAuxiliaryRow(
          context,
          icon: Icons.hourglass_top,
          label: 'Maturity Number',
          number: report.maturityNumber,
          description:
              'Your emerging superpower during the second half of life.',
          trail:
              'Life Path (${report.lifePath.number}) + Destiny (${report.destiny.number}) = ${report.maturityNumber}',
        ),

        const SizedBox(height: 28),

        // Compatible Business Numbers
        const Row(
          children: [
            Icon(Icons.business_center, color: AppColors.green, size: 20),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Compatible Business Numbers',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'Numbers 1\u20139 ranked by how well they support your Life Path, Destiny, '
          'and Soul Urge. Steer a trading name, domain, registration number, or '
          'launch date toward the top of this list.',
          style: TextStyle(fontSize: 12, color: AppColors.textMuted),
        ),
        const SizedBox(height: 14),
        ..._buildBusinessSuggestions(context),

        const SizedBox(height: 30),
      ],
    );
  }

  List<Widget> _buildBusinessSuggestions(BuildContext context) {
    final suggestions = report.businessSuggestions;
    if (suggestions.isEmpty) return const [];

    final top = suggestions.take(3).toList();
    final rest = suggestions.skip(3).toList();

    return [
      ...top.map(
        (s) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _buildTopSuggestionCard(context, s),
        ),
      ),
      if (rest.isNotEmpty) ...[
        const SizedBox(height: 6),
        const Text(
          'REMAINING NUMBERS',
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.bold,
            color: AppColors.textMuted,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 8),
        ...rest.map(
          (s) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _buildCompactSuggestionRow(context, s),
          ),
        ),
      ],
      const SizedBox(height: 6),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.surfaceBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.lightbulb_outline, size: 15, color: AppColors.gold),
                SizedBox(width: 8),
                Text(
                  'Where to apply your number',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.gold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: NumerologyInterpretations.businessNumberApplications
                  .map(
                    (application) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceLight,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.surfaceBorder),
                      ),
                      child: Text(
                        application,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    ];
  }

  Widget _buildTopSuggestionCard(
    BuildContext context,
    BusinessNumberSuggestion suggestion,
  ) {
    final meaning = NumerologyInterpretations.numberMeanings[suggestion.number];
    final accent = _fitColor(suggestion.fit);

    return InkWell(
      onTap: () => _openSuggestionDetail(context, suggestion),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.surfaceCard, accent.withOpacity(0.08)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: accent.withOpacity(0.4)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: [AppColors.purpleDark, accent],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: accent.withOpacity(0.25),
                        blurRadius: 12,
                      ),
                    ],
                  ),
                  child: Text(
                    '${suggestion.number}',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      fontFamily: 'serif',
                    ),
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        meaning?.archetype ?? 'Business ${suggestion.number}',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        suggestion.fit.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: accent,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${suggestion.affinityScore}%',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: accent,
                      ),
                    ),
                    const Text(
                      'affinity',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: suggestion.affinityScore / 100,
                minHeight: 5,
                backgroundColor: AppColors.surfaceLight,
                valueColor: AlwaysStoppedAnimation<Color>(accent),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              suggestion.ventureStyle,
              style: const TextStyle(
                fontSize: 12.5,
                height: 1.5,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompactSuggestionRow(
    BuildContext context,
    BusinessNumberSuggestion suggestion,
  ) {
    final meaning = NumerologyInterpretations.numberMeanings[suggestion.number];
    final accent = _fitColor(suggestion.fit);

    return InkWell(
      onTap: () => _openSuggestionDetail(context, suggestion),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.surfaceBorder),
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surfaceLight,
                border: Border.all(color: accent.withOpacity(0.5)),
              ),
              child: Text(
                '${suggestion.number}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: accent,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    meaning?.archetype ?? 'Business ${suggestion.number}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    suggestion.fit.label,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '${suggestion.affinityScore}%',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: accent,
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: AppColors.textMuted,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  void _openSuggestionDetail(
    BuildContext context,
    BusinessNumberSuggestion suggestion,
  ) {
    final meaning = NumerologyInterpretations.numberMeanings[suggestion.number];
    CalculationBreakdownSheet.show(
      context,
      number: suggestion.number,
      categoryTitle:
          'Business Number ${suggestion.number} \u2022 '
          '${suggestion.affinityScore}% affinity',
      calculationTrail: suggestion.calculationTrail,
      detailedDescription: meaning?.businessDescription ?? '',
    );
  }

  Color _fitColor(BusinessFit fit) => switch (fit) {
    BusinessFit.excellent => AppColors.green,
    BusinessFit.favorable => AppColors.cyan,
    BusinessFit.neutral => AppColors.purpleLight,
    BusinessFit.strained => AppColors.pink,
  };

  Widget _buildAuxiliaryRow(
    BuildContext context, {
    required IconData icon,
    required String label,
    required int number,
    required String description,
    required String trail,
  }) {
    final meaning = NumerologyInterpretations.numberMeanings[number];

    return InkWell(
      onTap: () {
        CalculationBreakdownSheet.show(
          context,
          number: number,
          categoryTitle: label,
          calculationTrail: trail,
          detailedDescription:
              meaning?.birthdayDescription ??
              meaning?.lifePathDescription ??
              '',
        );
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.surfaceBorder),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.purpleLight.withOpacity(0.3),
                ),
              ),
              child: Text(
                '$number',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.gold,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: AppColors.textMuted,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
