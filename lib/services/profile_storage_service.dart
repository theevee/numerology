import '../models/numerology_models.dart';
import 'database_service.dart';

class ProfileStorageService {
  /// Loads all saved profiles from the local SQLite database
  static Future<List<NumerologyProfile>> getProfiles() async {
    return await DatabaseService.instance.getProfiles();
  }

  /// Saves or updates a profile in the local SQLite database
  static Future<void> saveProfile(NumerologyProfile profile) async {
    await DatabaseService.instance.saveProfile(profile);
  }

  /// Deletes a profile from the local SQLite database
  static Future<void> deleteProfile(String id) async {
    await DatabaseService.instance.deleteProfile(id);
  }

  /// Sets active profile ID
  static Future<void> setActiveProfileId(String id) async {
    await DatabaseService.instance.setActiveProfileId(id);
  }

  /// Gets the currently active profile from the local SQLite database
  static Future<NumerologyProfile> getActiveProfile() async {
    return await DatabaseService.instance.getActiveProfile();
  }

  /// Gets the physical location of the SQLite database file
  static Future<String> getDatabasePath() async {
    return await DatabaseService.instance.getDatabaseFilePath();
  }
}
