/// API endpoint constants and configuration for LinguaFlow.
/// All sensitive keys are loaded from environment variables via --dart-define.
class ApiConstants {
  ApiConstants._();

  // Backend Base URL
  // Set via: flutter run --dart-define=BACKEND_URL=https://your-backend.railway.app
  static const String backendBaseUrl = String.fromEnvironment(
    'BACKEND_URL',
    defaultValue: 'http://localhost:3000',
  );

  // API Prefix
  static const String apiPrefix = '/api';

  // Endpoints
  static const String healthCheck = '/health';
  static const String languages = '/languages';
  static const String translate = '/translate';
  static const String history = '/history';
  static const String favorites = '/favorites';

  // Full paths
  static String get healthPath => '$apiPrefix$healthCheck';
  static String get languagesPath => '$apiPrefix$languages';
  static String get translatePath => '$apiPrefix$translate';
  static String get historyPath => '$apiPrefix$history';
  static String get favoritesPath => '$apiPrefix$favorites';

  // Microsoft Translator (used by backend)
  static const String msTranslatorEndpoint =
      'https://api.cognitive.microsofttranslator.com';
  static const String msTranslatorVersion = '3.0';

  // Headers
  static const String contentTypeJson = 'application/json';
  static const String authorizationHeader = 'Authorization';
  static const String bearerPrefix = 'Bearer ';
}
