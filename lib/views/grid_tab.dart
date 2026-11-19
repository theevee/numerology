import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import '../constants/app_theme.dart';
import '../models/numerology_models.dart';
import '../widgets/pythagorean_grid_view.dart';

class GridTab extends StatelessWidget {
  final FullNumerologyReport report;

  const GridTab({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Intro banner
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.surfaceBorder),
          ),
          child: const Row(
            children: [
              Icon(Icons.info_outline, color: AppColors.gold, size: 20),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'The Pythagorean Grid plots every digit from your date of birth into 3 cosmic planes to reveal your innate strengths and life challenges.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 18),

        // Grid & Arrows
        PythagoreanGridView(gridData: report.gridData),

        const SizedBox(height: 24),

        // The 3 Planes explanation
        const Text(
          'The 3 Planes of Expression',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 12),

        _buildPlaneCard(
          title: 'The Mind Plane (Row: 3 - 6 - 9)',
          description:
              'Governs intellectual memory, logical thinking, imagination, and analytical capabilities.',
          color: AppColors.cyan,
        ),
        const SizedBox(height: 10),
        _buildPlaneCard(
          title: 'The Soul Plane (Row: 2 - 5 - 8)',
          description:
              'Governs emotional sensitivity, empathy, spiritual intuition, artistic appreciation, and heart wisdom.',
          color: AppColors.purpleLight,
        ),
        const SizedBox(height: 10),
        _buildPlaneCard(
          title: 'The Physical Plane (Row: 1 - 4 - 7)',
          description:
              'Governs practical manifestation, physical stamina, patience, verbal articulation, and material execution.',
          color: AppColors.gold,
        ),

        const SizedBox(height: 30),
      ],
    );
  }

  Widget _buildPlaneCard({
    required String title,
    required String description,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
