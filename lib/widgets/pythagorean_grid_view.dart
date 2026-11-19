import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import '../constants/app_theme.dart';
import '../models/numerology_models.dart';

class PythagoreanGridView extends StatelessWidget {
  final PythagoreanGridData gridData;

  const PythagoreanGridView({super.key, required this.gridData});

  @override
  Widget build(BuildContext context) {
    // 3x3 layout standard:
    // Row 0: 3, 6, 9 (Mind)
    // Row 1: 2, 5, 8 (Soul)
    // Row 2: 1, 4, 7 (Physical)
    final matrix = [
      [3, 6, 9],
      [2, 5, 8],
      [1, 4, 7],
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 3x3 Grid Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.surfaceBorder),
          ),
          child: Column(
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.grid_3x3, color: AppColors.gold, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Birth Chart Matrix (Pythagorean 3×3)',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.gold,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // The 3 rows
              for (int r = 0; r < 3; r++) ...[
                Row(
                  children: [
                    for (int c = 0; c < 3; c++) ...[
                      Expanded(child: _buildGridCell(context, matrix[r][c])),
                      if (c < 2) const SizedBox(width: 10),
                    ],
                  ],
                ),
                if (r < 2) const SizedBox(height: 10),
              ],
              const SizedBox(height: 14),
              const Text(
                'Top: Mind Plane (3-6-9) • Mid: Soul Plane (2-5-8) • Bottom: Physical Plane (1-4-7)',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10.5, color: AppColors.textMuted),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Arrows of Strength
        if (gridData.strengthArrows.isNotEmpty) ...[
          Row(
            children: [
              const Icon(Icons.stars, color: AppColors.gold, size: 20),
              const SizedBox(width: 8),
              Text(
                'Arrows of Strength (${gridData.strengthArrows.length})',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...gridData.strengthArrows.map(
            (arrow) => _buildArrowCard(arrow, isStrength: true),
          ),
          const SizedBox(height: 16),
        ],

        // Arrows of Challenge / Empty
        if (gridData.challengeArrows.isNotEmpty) ...[
          Row(
            children: [
              const Icon(
                Icons.shield_outlined,
                color: AppColors.purpleLight,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Arrows of Growth & Challenge (${gridData.challengeArrows.length})',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...gridData.challengeArrows.map(
            (arrow) => _buildArrowCard(arrow, isStrength: false),
          ),
        ],
      ],
    );
  }

  Widget _buildGridCell(BuildContext context, int digit) {
    final count = gridData.countFor(digit);
    final isPresent = count > 0;

    return Container(
      height: 78,
      decoration: BoxDecoration(
        color: isPresent
            ? AppColors.surfaceLight
            : AppColors.surface.withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isPresent
              ? AppColors.gold.withOpacity(0.7)
              : AppColors.surfaceBorder,
          width: isPresent ? 1.5 : 1,
        ),
        boxShadow: isPresent
            ? [
                BoxShadow(
                  color: AppColors.gold.withOpacity(0.08),
                  blurRadius: 8,
                ),
              ]
            : null,
      ),
      child: Stack(
        children: [
          // Background position digit watermark
          Positioned(
            top: 4,
            left: 8,
            child: Text(
              '$digit',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: isPresent
                    ? AppColors.gold.withOpacity(0.5)
                    : AppColors.textMuted.withOpacity(0.4),
              ),
            ),
          ),
          // Actual occurrences
          Center(
            child: Text(
              isPresent ? List.filled(count, '$digit').join() : '—',
              style: TextStyle(
                fontSize: isPresent ? (count > 2 ? 18 : 22) : 16,
                fontWeight: FontWeight.w900,
                color: isPresent ? AppColors.textPrimary : AppColors.textMuted,
                letterSpacing: 2,
              ),
            ),
          ),
          if (count > 0)
            Positioned(
              bottom: 4,
              right: 8,
              child: Text(
                '×$count',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.purpleLight,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildArrowCard(
    ArrowOfIndividuality arrow, {
    required bool isStrength,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isStrength
              ? AppColors.gold.withOpacity(0.4)
              : AppColors.purpleLight.withOpacity(0.3),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            decoration: BoxDecoration(
              color: isStrength
                  ? AppColors.gold.withOpacity(0.15)
                  : AppColors.purpleLight.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isStrength ? AppColors.gold : AppColors.purpleLight,
                width: 1,
              ),
            ),
            child: Text(
              arrow.numbers.join('-'),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isStrength ? AppColors.gold : AppColors.purpleLight,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  arrow.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  arrow.description,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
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
