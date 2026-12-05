import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import '../constants/app_theme.dart';
import '../constants/numerology_interpretations.dart';

class NumberCard extends StatelessWidget {
  final int number;
  final String label;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final bool isPrimary;
  final bool isMaster;

  const NumberCard({
    super.key,
    required this.number,
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.isPrimary = false,
    this.isMaster = false,
  });

  @override
  Widget build(BuildContext context) {
    final meaning = NumerologyInterpretations.numberMeanings[number];

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: isPrimary ? AppColors.surfaceLight : AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isMaster
                ? AppColors.gold
                : isPrimary
                ? AppColors.purpleLight.withOpacity(0.5)
                : AppColors.surfaceBorder,
            width: isMaster ? 1.8 : 1.0,
          ),
          boxShadow: isMaster
              ? [
                  BoxShadow(
                    color: AppColors.gold.withOpacity(0.18),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Takes the space left by the badge; a long label shrinks.
                Expanded(
                  child: Row(
                    children: [
                      Icon(
                        icon,
                        size: 20,
                        color: isMaster
                            ? AppColors.gold
                            : AppColors.purpleLight,
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            label,
                            maxLines: 1,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (isMaster) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.gold, width: 0.8),
                    ),
                    child: const Text(
                      'MASTER',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: AppColors.gold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  '$number',
                  style: TextStyle(
                    fontSize: isPrimary ? 38 : 30,
                    fontWeight: FontWeight.w900,
                    color: isMaster ? AppColors.gold : AppColors.textPrimary,
                    fontFamily: 'serif',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    meaning?.archetype ?? subtitle,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                      overflow: TextOverflow.ellipsis,
                    ),
                    maxLines: 1,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
