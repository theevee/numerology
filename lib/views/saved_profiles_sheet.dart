import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import 'package:intl/intl.dart';
import '../constants/app_theme.dart';
import '../models/numerology_models.dart';
import '../services/numerology_calculator.dart';
import 'profile_input_dialog.dart';

class SavedProfilesSheet extends StatelessWidget {
  final List<NumerologyProfile> profiles;
  final NumerologyProfile activeProfile;
  final Function(NumerologyProfile) onSelect;
  final Function(NumerologyProfile) onAddNew;
  final Function(String) onDelete;

  const SavedProfilesSheet({
    super.key,
    required this.profiles,
    required this.activeProfile,
    required this.onSelect,
    required this.onAddNew,
    required this.onDelete,
  });

  static void show(
    BuildContext context, {
    required List<NumerologyProfile> profiles,
    required NumerologyProfile activeProfile,
    required Function(NumerologyProfile) onSelect,
    required Function(NumerologyProfile) onAddNew,
    required Function(String) onDelete,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => SavedProfilesSheet(
        profiles: profiles,
        activeProfile: activeProfile,
        onSelect: onSelect,
        onAddNew: onAddNew,
        onDelete: onDelete,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Drag handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.surfaceBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Saved Profiles',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                TextButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    ProfileInputDialog.show(context, onSave: onAddNew);
                  },
                  icon: const Icon(Icons.add, color: AppColors.gold, size: 18),
                  label: const Text(
                    'Add Person',
                    style: TextStyle(color: AppColors.gold),
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: AppColors.surfaceBorder),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: profiles.length,
              separatorBuilder: (_, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final p = profiles[index];
                final isActive = p.id == activeProfile.id;
                final lp = NumerologyCalculator.calculateLifePath(
                  p.birthDate,
                ).number;

                return Container(
                  decoration: BoxDecoration(
                    color: isActive
                        ? AppColors.surfaceLight
                        : AppColors.surfaceCard,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isActive
                          ? AppColors.gold
                          : AppColors.surfaceBorder,
                      width: isActive ? 1.5 : 1.0,
                    ),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 4,
                    ),
                    leading: CircleAvatar(
                      backgroundColor: isActive
                          ? AppColors.gold
                          : AppColors.surfaceBorder,
                      child: Text(
                        '$lp',
                        style: TextStyle(
                          color: isActive ? Colors.black : AppColors.gold,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(
                      p.fullName,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: isActive
                            ? FontWeight.bold
                            : FontWeight.w500,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    subtitle: Text(
                      'Born: ${DateFormat('MMM d, yyyy').format(p.birthDate)} • Path $lp',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isActive)
                          const Icon(
                            Icons.check_circle,
                            color: AppColors.gold,
                            size: 20,
                          )
                        else
                          IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: AppColors.textMuted,
                              size: 20,
                            ),
                            onPressed: () => onDelete(p.id),
                          ),
                      ],
                    ),
                    onTap: () {
                      onSelect(p);
                      Navigator.pop(context);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
