import 'package:flutter/material.dart' hide Text;
import 'package:numerology/nimit/l10n/text.dart';
import '../constants/app_theme.dart';
import '../models/numerology_models.dart';
import '../services/numerology_calculator.dart';
import '../services/profile_storage_service.dart';
import 'overview_tab.dart';
import 'cycles_tab.dart';
import 'grid_tab.dart';
import 'karmic_tab.dart';
import 'compatibility_tab.dart';
import 'profile_input_dialog.dart';
import 'saved_profiles_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  bool _isLoading = true;
  List<NumerologyProfile> _profiles = [];
  NumerologyProfile? _activeProfile;
  FullNumerologyReport? _currentReport;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      setState(() => _isLoading = true);
      final profiles = await ProfileStorageService.getProfiles();
      final active = await ProfileStorageService.getActiveProfile();
      final report = NumerologyCalculator.generateReport(active);

      if (mounted) {
        setState(() {
          _profiles = profiles;
          _activeProfile = active;
          _currentReport = report;
          _isLoading = false;
        });
      }
    } catch (e, stack) {
      debugPrint('Error loading numerology data: $e\n$stack');
      final fallback = NumerologyProfile(
        id: 'default_1',
        fullName: 'Alexander Hamilton',
        birthDate: DateTime(1995, 1, 11),
        createdAt: DateTime.now(),
      );
      if (mounted) {
        setState(() {
          _profiles = [fallback];
          _activeProfile = fallback;
          _currentReport = NumerologyCalculator.generateReport(fallback);
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _switchProfile(NumerologyProfile profile) async {
    await ProfileStorageService.setActiveProfileId(profile.id);
    final report = NumerologyCalculator.generateReport(profile);
    setState(() {
      _activeProfile = profile;
      _currentReport = report;
    });
  }

  Future<void> _saveNewProfile(NumerologyProfile profile) async {
    await ProfileStorageService.saveProfile(profile);
    await _loadData();
  }

  Future<void> _deleteProfile(String id) async {
    await ProfileStorageService.deleteProfile(id);
    await _loadData();
  }

  void _openProfilesSheet() {
    if (_activeProfile == null) return;
    SavedProfilesSheet.show(
      context,
      profiles: _profiles,
      activeProfile: _activeProfile!,
      onSelect: _switchProfile,
      onAddNew: _saveNewProfile,
      onDelete: _deleteProfile,
    );
  }

  void _openEditProfileDialog() {
    if (_activeProfile == null) return;
    ProfileInputDialog.show(
      context,
      initialProfile: _activeProfile,
      onSave: (updated) async {
        await ProfileStorageService.saveProfile(updated);
        await _switchProfile(updated);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _currentReport == null || _activeProfile == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: AppColors.gold)),
      );
    }

    final pages = [
      OverviewTab(
        report: _currentReport!,
        onEditProfile: _openEditProfileDialog,
      ),
      CyclesTab(report: _currentReport!),
      GridTab(report: _currentReport!),
      KarmicTab(report: _currentReport!),
      CompatibilityTab(
        activeProfile: _activeProfile!,
        savedProfiles: _profiles,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.auto_awesome, color: AppColors.gold, size: 20),
            const SizedBox(width: 8),
            const Text('NUMEROLOGY'),
          ],
        ),
        actions: [
          // Profile switch pill button
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: InkWell(
              onTap: _openProfilesSheet,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLight,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.surfaceBorder),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 10,
                      backgroundColor: AppColors.gold,
                      child: Text(
                        '${_currentReport!.lifePath.number}',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 80),
                      child: Text(
                        _activeProfile!.fullName.split(' ').first,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.arrow_drop_down,
                      color: AppColors.textMuted,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      body: pages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: AppColors.surfaceBorder, width: 0.8),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard),
              label: 'Blueprint',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.calendar_today_outlined),
              activeIcon: Icon(Icons.calendar_month),
              label: 'Cycles',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.grid_3x3_outlined),
              activeIcon: Icon(Icons.grid_3x3),
              label: '3×3 Grid',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.auto_fix_normal_outlined),
              activeIcon: Icon(Icons.auto_fix_normal),
              label: 'Karma',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite_outline),
              activeIcon: Icon(Icons.favorite),
              label: 'Match',
            ),
          ],
        ),
      ),
    );
  }
}
