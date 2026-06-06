import 'package:firebase_analytics/firebase_analytics.dart';

/// Firebase Analytics service wrapper.
class AnalyticsService {
  final FirebaseAnalytics _analytics;

  AnalyticsService(this._analytics);

  FirebaseAnalyticsObserver get observer =>
      FirebaseAnalyticsObserver(analytics: _analytics);

  Future<void> logTranslation({
    required String sourceLang,
    required String targetLang,
  }) async {
    await _analytics.logEvent(
      name: 'translation_made',
      parameters: {
        'source_language': sourceLang,
        'target_language': targetLang,
      },
    );
  }

  Future<void> logFavoriteSaved() async {
    await _analytics.logEvent(name: 'favorite_saved');
  }

  Future<void> logScreenView(String screenName) async {
    await _analytics.logScreenView(screenName: screenName);
  }

  Future<void> logLogin(String method) async {
    await _analytics.logLogin(loginMethod: method);
  }

  Future<void> setUserProperties(String userId) async {
    await _analytics.setUserId(id: userId);
  }
}
