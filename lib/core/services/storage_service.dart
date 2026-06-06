import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

/// Local storage service using SharedPreferences.
class StorageService {
  final SharedPreferences _prefs;

  StorageService(this._prefs);

  // Language Preferences
  String get lastSourceLang =>
      _prefs.getString(AppConstants.prefLastSourceLang) ??
      AppConstants.defaultSourceLanguage;

  String get lastTargetLang =>
      _prefs.getString(AppConstants.prefLastTargetLang) ??
      AppConstants.defaultTargetLanguage;

  Future<void> setLastSourceLang(String code) =>
      _prefs.setString(AppConstants.prefLastSourceLang, code);

  Future<void> setLastTargetLang(String code) =>
      _prefs.setString(AppConstants.prefLastTargetLang, code);

  // Onboarding
  bool get isOnboardingDone =>
      _prefs.getBool(AppConstants.prefOnboardingDone) ?? false;

  Future<void> setOnboardingDone() =>
      _prefs.setBool(AppConstants.prefOnboardingDone, true);

  // Generic helpers
  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);

  String? getString(String key) => _prefs.getString(key);

  Future<void> setBool(String key, bool value) =>
      _prefs.setBool(key, value);

  bool? getBool(String key) => _prefs.getBool(key);

  Future<void> remove(String key) => _prefs.remove(key);

  Future<void> clear() => _prefs.clear();
}
