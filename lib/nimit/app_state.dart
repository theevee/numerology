import 'package:flutter/widgets.dart';
import '../models/numerology_models.dart';
import '../services/numerology_calculator.dart';
import '../services/profile_storage_service.dart';
import 'l10n/l10n.dart';
import 'services/astrology_service.dart';
import 'services/bazi_service.dart';
import 'services/nimit_store.dart';

/// App-wide state: profiles, the active profile and everything derived from it.
class AppState extends ChangeNotifier {
  bool loading = true;
  bool onboarded = false;
  bool notificationsEnabled = true;

  /// App language code: 'en' (English) or 'km' (Khmer).
  String language = 'en';
  static const languages = {'en': 'English', 'km': 'ខ្មែរ'};
  List<NumerologyProfile> profiles = [];
  NumerologyProfile? active;
  FullNumerologyReport? report;
  BirthChart? chart;
  BaziChart? bazi;

  /// Bumped whenever readings or journal entries change, so lists refresh.
  int dataVersion = 0;

  Future<void> load() async {
    try {
      onboarded = await NimitStore.getSetting('onboarded') == '1';
      notificationsEnabled =
          await NimitStore.getSetting('notifications') != '0';
      final lang = await NimitStore.getSetting('language');
      if (lang != null && languages.containsKey(lang)) {
        language = lang;
      } else {
        // First run: follow the phone's language.
        final device =
            WidgetsBinding.instance.platformDispatcher.locale.languageCode;
        if (device == 'km') language = 'km';
      }
      L10n.setLanguage(language);
      profiles = await ProfileStorageService.getProfiles();
      _setActive(await ProfileStorageService.getActiveProfile());
    } catch (e, st) {
      debugPrint('Nimit load failed: $e\n$st');
      _setActive(
        NumerologyProfile(
          id: 'default_1',
          fullName: 'Alexander Hamilton',
          birthDate: DateTime(1995, 1, 11),
          createdAt: DateTime.now(),
        ),
      );
      profiles = [active!];
    }
    loading = false;
    notifyListeners();
  }

  void _setActive(NumerologyProfile p) {
    active = p;
    report = NumerologyCalculator.generateReport(p);
    chart = AstrologyService.chartFor(
      p.birthDate,
      birthMinutes: p.birthMinutes,
      utcOffsetMinutes: p.utcOffset,
    );
    bazi = BaziService.chartFor(p.birthDate, hour: p.birthHour);
  }

  String get firstName {
    final name = active?.fullName.trim() ?? '';
    return name.isEmpty ? 'Friend' : name.split(RegExp(r'\s+')).first;
  }

  Future<void> completeOnboarding(NumerologyProfile profile) async {
    await ProfileStorageService.saveProfile(profile);
    await NimitStore.setSetting('onboarded', '1');
    onboarded = true;
    profiles = await ProfileStorageService.getProfiles();
    _setActive(profile);
    notifyListeners();
  }

  Future<void> signOut() async {
    await NimitStore.setSetting('onboarded', '0');
    onboarded = false;
    notifyListeners();
  }

  Future<void> switchProfile(NumerologyProfile p) async {
    await ProfileStorageService.setActiveProfileId(p.id);
    _setActive(p);
    notifyListeners();
  }

  Future<void> saveProfile(
    NumerologyProfile p, {
    bool makeActive = true,
  }) async {
    await ProfileStorageService.saveProfile(p);
    profiles = await ProfileStorageService.getProfiles();
    if (makeActive) {
      _setActive(p);
    } else if (active != null) {
      // saveProfile marks the saved profile active; restore the current one.
      await ProfileStorageService.setActiveProfileId(active!.id);
    }
    notifyListeners();
  }

  Future<void> deleteProfile(String id) async {
    await ProfileStorageService.deleteProfile(id);
    profiles = await ProfileStorageService.getProfiles();
    _setActive(await ProfileStorageService.getActiveProfile());
    notifyListeners();
  }

  /// Sets the gender of the active profile.
  Future<void> setGender(bool male) async {
    final p = active;
    if (p == null || p.isMale == male) return;
    await saveProfile(p.withGender(male));
  }

  Future<void> setNotifications(bool on) async {
    notificationsEnabled = on;
    await NimitStore.setSetting('notifications', on ? '1' : '0');
    notifyListeners();
  }

  Future<void> setLanguage(String code) async {
    if (!languages.containsKey(code) || code == language) return;
    language = code;
    L10n.setLanguage(code);
    await NimitStore.setSetting('language', code);
    notifyListeners();
  }

  void touchData() {
    dataVersion++;
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
