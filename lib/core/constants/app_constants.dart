/// Application-wide constants for LinguaFlow.
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'LinguaFlow';
  static const String appVersion = '1.0.0';
  static const String appTagline = 'Translate Anything, Instantly';

  // Animation Durations
  static const Duration animationFast = Duration(milliseconds: 200);
  static const Duration animationNormal = Duration(milliseconds: 350);
  static const Duration animationSlow = Duration(milliseconds: 600);
  static const Duration splashDuration = Duration(seconds: 2);

  // Text Limits
  static const int maxInputLength = 5000;
  static const int maxHistoryItems = 100;

  // Pagination
  static const int pageSize = 20;

  // Timeouts
  static const int connectTimeout = 30000;
  static const int receiveTimeout = 30000;
  static const int sendTimeout = 30000;

  // Retry
  static const int maxRetries = 3;

  // Cache Duration
  static const Duration cacheExpiry = Duration(hours: 24);

  // Default Language Codes
  static const String defaultSourceLanguage = 'en';
  static const String defaultTargetLanguage = 'ur';

  // Firestore Collections
  static const String usersCollection = 'users';
  static const String historyCollection = 'translation_history';
  static const String favoritesCollection = 'favorites';

  // SharedPreferences Keys
  static const String prefLastSourceLang = 'last_source_lang';
  static const String prefLastTargetLang = 'last_target_lang';
  static const String prefOnboardingDone = 'onboarding_done';

  // Supported Languages (static fallback if API fails)
  static const List<Map<String, String>> fallbackLanguages = [
    {'code': 'en', 'name': 'English', 'flag': '🇺🇸'},
    {'code': 'ur', 'name': 'Urdu', 'flag': '🇵🇰'},
    {'code': 'ar', 'name': 'Arabic', 'flag': '🇸🇦'},
    {'code': 'fr', 'name': 'French', 'flag': '🇫🇷'},
    {'code': 'de', 'name': 'German', 'flag': '🇩🇪'},
    {'code': 'es', 'name': 'Spanish', 'flag': '🇪🇸'},
    {'code': 'hi', 'name': 'Hindi', 'flag': '🇮🇳'},
    {'code': 'zh', 'name': 'Chinese', 'flag': '🇨🇳'},
    {'code': 'ja', 'name': 'Japanese', 'flag': '🇯🇵'},
    {'code': 'tr', 'name': 'Turkish', 'flag': '🇹🇷'},
    {'code': 'it', 'name': 'Italian', 'flag': '🇮🇹'},
    {'code': 'ko', 'name': 'Korean', 'flag': '🇰🇷'},
    {'code': 'ru', 'name': 'Russian', 'flag': '🇷🇺'},
    {'code': 'pt', 'name': 'Portuguese', 'flag': '🇧🇷'},
  ];
}
