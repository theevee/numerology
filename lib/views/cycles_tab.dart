import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import 'package:intl/intl.dart';
import '../constants/app_theme.dart';
import '../constants/numerology_interpretations.dart';
import '../models/numerology_models.dart';

class CyclesTab extends StatelessWidget {
  final FullNumerologyReport report;

  const CyclesTab({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final todayFormatted = DateFormat('EEEE, MMMM d, yyyy').format(now);
    final monthFormatted = DateFormat('MMMM yyyy').format(now);

    final yearGuidance =
        NumerologyInterpretations.personalYearGuidance[report.personalYear] ??
        'A transformative cycle of growth.';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Date Banner
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.surfaceBorder),
          ),
          child: Row(
            children: [
              const Icon(Icons.today, color: AppColors.gold, size: 20),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'CURRENT COSMIC TIMING',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.purpleLight,
                      letterSpacing: 1.0,
                    ),
                  ),
                  Text(
                    todayFormatted,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Personal Day / Month / Year Cards
        Row(
          children: [
            Expanded(
              child: _buildCycleBox(
                title: 'PERSONAL DAY',
                sub: 'Daily Rhythm',
                number: report.personalDay,
                color: AppColors.gold,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildCycleBox(
                title: 'PERSONAL MONTH',
                sub: monthFormatted,
                number: report.personalMonth,
                color: AppColors.purpleLight,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildCycleBox(
                title: 'PERSONAL YEAR',
                sub: '${now.year}',
                number: report.personalYear,
                color: AppColors.cyan,
              ),
            ),
          ],
        ),

        const SizedBox(height: 24),

        // Personal Year Focus Card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.cyan.withOpacity(0.4)),
            boxShadow: [
              BoxShadow(
                color: AppColors.cyan.withOpacity(0.08),
                blurRadius: 12,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.cyan.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.wb_twilight,
                      color: AppColors.cyan,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Year ${report.personalYear} Cosmic Theme',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          'Governs the energy of your entire ${now.year}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                yearGuidance,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // 9-Year Cycle Visual Timeline
        const Row(
          children: [
            Icon(Icons.timeline, color: AppColors.gold, size: 20),
            SizedBox(width: 8),
            Text(
              'The 9-Year Epicycle Path',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          'Numerology life patterns unfold in recurring 9-year cycles from initiation (1) to completion (9).',
          style: TextStyle(fontSize: 12, color: AppColors.textMuted),
        ),
        const SizedBox(height: 16),

        // Step-by-step 1..9 cycle
        for (int y = 1; y <= 9; y++) ...[
          _buildTimelineStep(
            yearNumber: y,
            isCurrent: y == report.personalYear,
            text: NumerologyInterpretations.personalYearGuidance[y] ?? '',
          ),
          if (y < 9) const SizedBox(height: 8),
        ],

        const SizedBox(height: 30),
      ],
    );
  }

  Widget _buildCycleBox({
    required String title,
    required String sub,
    required int number,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: FontWeight.bold,
              color: color,
              letterSpacing: 0.8,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            '$number',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w900,
              color: color,
              fontFamily: 'serif',
            ),
          ),
          const SizedBox(height: 4),
          Text(
            sub,
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineStep({
    required int yearNumber,
    required bool isCurrent,
    required String text,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isCurrent
            ? AppColors.surfaceLight
            : AppColors.surface.withOpacity(0.4),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCurrent ? AppColors.gold : AppColors.surfaceBorder,
          width: isCurrent ? 1.5 : 1.0,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isCurrent ? AppColors.gold : AppColors.surfaceBorder,
            ),
            child: Text(
              '$yearNumber',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: isCurrent ? Colors.black : AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (isCurrent)
                  Container(
                    margin: const EdgeInsets.only(bottom: 4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      'ACTIVE YEAR',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: AppColors.gold,
                      ),
                    ),
                  ),
                Text(
                  text,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: isCurrent
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                    height: 1.4,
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
