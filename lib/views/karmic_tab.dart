import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import '../constants/app_theme.dart';
import '../constants/numerology_interpretations.dart';
import '../models/numerology_models.dart';
import '../nimit/screens/karmic_detail_screen.dart';

class KarmicTab extends StatelessWidget {
  final FullNumerologyReport report;

  const KarmicTab({super.key, required this.report});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Karmic Debt Section
        Row(
          children: [
            const Icon(Icons.history_edu, color: AppColors.gold, size: 20),
            const SizedBox(width: 8),
            const Text(
              'Karmic Debt Numbers',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: report.karmicDebts.isEmpty
                    ? AppColors.green.withOpacity(0.15)
                    : AppColors.pink.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: report.karmicDebts.isEmpty
                      ? AppColors.green
                      : AppColors.pink,
                  width: 0.8,
                ),
              ),
              child: Text(
                report.karmicDebts.isEmpty
                    ? 'CLEAR'
                    : '${report.karmicDebts.length} FOUND',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: report.karmicDebts.isEmpty
                      ? AppColors.green
                      : AppColors.pink,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'Karmic debts (13, 14, 16, 19) highlight past-life imbalances that require conscious mastery in this incarnation.',
          style: TextStyle(fontSize: 12, color: AppColors.textMuted),
        ),
        const SizedBox(height: 14),

        if (report.karmicDebts.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.green.withOpacity(0.3)),
            ),
            child: const Row(
              children: [
                Icon(Icons.verified_outlined, color: AppColors.green, size: 28),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'No Major Karmic Debts Detected',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.green,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Your core numbers are clear of the 13/4, 14/5, 16/7, and 19/1 karmic burdens. You can build forward without past karmic resistance.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )
        else
          ...report.karmicDebts.map((debt) => _buildDebtCard(context, debt)),

        const SizedBox(height: 28),

        // Karmic Lessons Section
        Row(
          children: [
            const Icon(
              Icons.school_outlined,
              color: AppColors.purpleLight,
              size: 20,
            ),
            const SizedBox(width: 8),
            const Text(
              'Karmic Lessons (Missing Numbers)',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const Spacer(),
            Text(
              '${report.karmicLessons.length} Missing',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.purpleLight,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'Numbers 1 through 9 absent from your birth name represent virtues your soul did not prioritize in the past and is invited to master now.',
          style: TextStyle(fontSize: 12, color: AppColors.textMuted),
        ),
        const SizedBox(height: 14),

        if (report.karmicLessons.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.gold.withOpacity(0.3)),
            ),
            child: const Row(
              children: [
                Icon(Icons.workspace_premium, color: AppColors.gold, size: 28),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Complete Name Spectrum (All 1-9 Present)',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.gold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Your name contains every digit from 1 to 9 at least once. You possess a well-rounded toolkit of human experiences.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )
        else
          ...report.karmicLessons.map(
            (digit) => _buildLessonCard(context, digit),
          ),

        const SizedBox(height: 30),
      ],
    );
  }

  Widget _buildDebtCard(BuildContext context, KarmicDebt debt) {
    return GestureDetector(
      onTap: () => openKarmicDetail(context, debt.number, source: debt.source),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.pink.withOpacity(0.5)),
          boxShadow: [
            BoxShadow(color: AppColors.pink.withOpacity(0.08), blurRadius: 10),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  debt.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColors.pink,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.pink.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    debt.source,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppColors.pink,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              debt.lesson,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textPrimary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Tap to learn more →',
              style: TextStyle(fontSize: 11, color: AppColors.pink),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLessonCard(BuildContext context, int lessonNumber) {
    final lessonText =
        NumerologyInterpretations.karmicLessonDescriptions[lessonNumber] ??
        'Missing $lessonNumber: Cultivate this energy through conscious daily practice.';

    return GestureDetector(
      onTap: () => openKarmicDetail(context, lessonNumber),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.surfaceBorder),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.surfaceLight,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: AppColors.purpleLight.withOpacity(0.4),
                ),
              ),
              child: Text(
                '$lessonNumber',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.purpleLight,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                lessonText,
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textPrimary,
                  height: 1.4,
                ),
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }
}
