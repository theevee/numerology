import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import 'package:intl/intl.dart';
import '../constants/app_theme.dart';
import '../models/numerology_models.dart';
import '../services/numerology_calculator.dart';
import 'profile_input_dialog.dart';

class CompatibilityTab extends StatefulWidget {
  final NumerologyProfile activeProfile;
  final List<NumerologyProfile> savedProfiles;

  const CompatibilityTab({
    super.key,
    required this.activeProfile,
    required this.savedProfiles,
  });

  @override
  State<CompatibilityTab> createState() => _CompatibilityTabState();
}

class _CompatibilityTabState extends State<CompatibilityTab> {
  NumerologyProfile? _secondPerson;

  @override
  void initState() {
    super.initState();
    // Default second person if there's another saved profile
    final other = widget.savedProfiles.where(
      (p) => p.id != widget.activeProfile.id,
    );
    if (other.isNotEmpty) {
      _secondPerson = other.first;
    } else {
      _secondPerson = NumerologyProfile(
        id: 'sample_partner',
        fullName: 'Eleanor Roosevelt',
        birthDate: DateTime(1993, 10, 11),
        createdAt: DateTime.now(),
      );
    }
  }

  void _choosePartner() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Select Person to Compare',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                ...widget.savedProfiles.map((p) {
                  final isSelected = p.id == _secondPerson?.id;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: isSelected
                          ? AppColors.gold
                          : AppColors.surfaceLight,
                      child: Text(
                        p.fullName.isNotEmpty ? p.fullName[0] : '?',
                        style: TextStyle(
                          color: isSelected ? Colors.black : AppColors.gold,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(
                      p.fullName,
                      style: const TextStyle(color: AppColors.textPrimary),
                    ),
                    subtitle: Text(
                      DateFormat('MMM d, yyyy').format(p.birthDate),
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(Icons.check, color: AppColors.gold)
                        : null,
                    onTap: () {
                      setState(() {
                        _secondPerson = p;
                      });
                      Navigator.pop(ctx);
                    },
                  );
                }),
                const Divider(color: AppColors.surfaceBorder),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.purpleLight,
                    child: Icon(Icons.add, color: Colors.white),
                  ),
                  title: const Text(
                    'Enter Another Person...',
                    style: TextStyle(color: AppColors.gold),
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    ProfileInputDialog.show(
                      context,
                      onSave: (newProfile) {
                        setState(() {
                          _secondPerson = newProfile;
                        });
                      },
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_secondPerson == null) {
      return const Center(
        child: Text('Please select a second person to compare.'),
      );
    }

    final analysis = NumerologyCalculator.evaluateCompatibility(
      widget.activeProfile,
      _secondPerson!,
    );

    final score = analysis.harmonyScore;
    final Color levelColor;
    final String levelName;

    switch (analysis.level) {
      case CompatibilityLevel.soulmate:
        levelColor = AppColors.gold;
        levelName = 'Soulmate Synergy';
      case CompatibilityLevel.harmonious:
        levelColor = AppColors.green;
        levelName = 'Harmonious Flow';
      case CompatibilityLevel.complementary:
        levelColor = AppColors.cyan;
        levelName = 'Complementary Growth';
      case CompatibilityLevel.challenging:
        levelColor = AppColors.pink;
        levelName = 'Dynamic & Challenging';
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Two profiles card
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.surfaceBorder),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  // Person 1
                  Expanded(
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: AppColors.gold.withOpacity(0.2),
                          child: Text(
                            '${analysis.lifePath1}',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: AppColors.gold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          widget.activeProfile.fullName,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'Path ${analysis.lifePath1}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Heart / Spark Icon
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceLight,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.purpleLight.withOpacity(0.5),
                        ),
                      ),
                      child: const Icon(
                        Icons.favorite,
                        color: AppColors.pink,
                        size: 24,
                      ),
                    ),
                  ),

                  // Person 2
                  Expanded(
                    child: InkWell(
                      onTap: _choosePartner,
                      borderRadius: BorderRadius.circular(12),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 26,
                            backgroundColor: AppColors.purpleLight.withOpacity(
                              0.2,
                            ),
                            child: Text(
                              '${analysis.lifePath2}',
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: AppColors.purpleLight,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Flexible(
                                child: Text(
                                  _secondPerson!.fullName,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const Icon(
                                Icons.arrow_drop_down,
                                color: AppColors.textMuted,
                                size: 18,
                              ),
                            ],
                          ),
                          Text(
                            'Path ${analysis.lifePath2}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _choosePartner,
                icon: const Icon(Icons.swap_horiz, size: 18),
                label: const Text('Change Partner / Friend'),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Score Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surfaceLight,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: levelColor.withOpacity(0.5)),
            boxShadow: [
              BoxShadow(
                color: levelColor.withOpacity(0.12),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    levelName.toUpperCase(),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: levelColor,
                      letterSpacing: 1.0,
                    ),
                  ),
                  Text(
                    '$score% Resonance',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: levelColor,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: score / 100.0,
                  minHeight: 8,
                  backgroundColor: AppColors.surfaceCard,
                  valueColor: AlwaysStoppedAnimation<Color>(levelColor),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                analysis.summary,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Dynamics Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.surfaceBorder),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.psychology,
                    color: AppColors.purpleLight,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Relationship Dynamics',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                analysis.relationshipDynamics,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // Advice Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.gold.withOpacity(0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.lightbulb_outline,
                    color: AppColors.gold,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Golden Advice for Harmony',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.gold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                analysis.advice,
                style: const TextStyle(
                  fontSize: 13,
                  height: 1.5,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 30),
      ],
    );
  }
}
