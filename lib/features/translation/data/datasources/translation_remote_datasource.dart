import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dio/dio.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../models/language_model.dart';
import '../models/translation_model.dart';

/// Remote data source for translation and language APIs.
class TranslationRemoteDataSource {
  final Dio _dio;
  final FirebaseFirestore _firestore;
  final String userId;
  final _uuid = const Uuid();

  TranslationRemoteDataSource(this._dio, this._firestore, this.userId);

  // ── Languages ──────────────────────────────────────────────────────────────
  Future<List<LanguageModel>> getSupportedLanguages() async {
    try {
      final response = await _dio.get(ApiConstants.languagesPath);
      final List data = response.data['languages'] as List;
      return data
          .map((e) => LanguageModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException {
      // Fallback to static list
      return LanguageModel.fallbackList;
    }
  }

  // ── Translate ──────────────────────────────────────────────────────────────
  Future<TranslationModel> translateText({
    required String text,
    required String sourceLanguage,
    required String targetLanguage,
    String sourceLanguageName = '',
    String targetLanguageName = '',
  }) async {
    try {
      final response = await _dio.post(
        ApiConstants.translatePath,
        data: {
          'text': text,
          'source': sourceLanguage,
          'target': targetLanguage,
        },
      );

      final translatedText = response.data['translatedText'] as String;
      final translation = TranslationModel(
        id: _uuid.v4(),
        sourceText: text,
        translatedText: translatedText,
        sourceLanguage: sourceLanguage,
        targetLanguage: targetLanguage,
        sourceLanguageName: sourceLanguageName,
        targetLanguageName: targetLanguageName,
        createdAt: DateTime.now(),
      );

      // Save to Firestore history
      await _saveToHistory(translation);
      return translation;
    } on DioException catch (e) {
      throw TranslationException(
        message: e.response?.data?['message'] as String? ??
            'Translation failed. Please try again.',
        statusCode: e.response?.statusCode,
      );
    }
  }

  // ── History ────────────────────────────────────────────────────────────────
  Future<void> _saveToHistory(TranslationModel translation) async {
    if (userId.isEmpty) return;
    await _firestore
        .collection(AppConstants.historyCollection)
        .doc(userId)
        .collection('items')
        .doc(translation.id)
        .set(translation.toFirestore());
  }

  Future<List<TranslationModel>> getHistory() async {
    if (userId.isEmpty) return [];
    final snapshot = await _firestore
        .collection(AppConstants.historyCollection)
        .doc(userId)
        .collection('items')
        .orderBy('createdAt', descending: true)
        .limit(AppConstants.maxHistoryItems)
        .get();

    return snapshot.docs
        .map(TranslationModel.fromFirestore)
        .toList();
  }

  Future<void> deleteHistoryItem(String id) async {
    await _firestore
        .collection(AppConstants.historyCollection)
        .doc(userId)
        .collection('items')
        .doc(id)
        .delete();
  }

  Future<void> clearHistory() async {
    final snapshot = await _firestore
        .collection(AppConstants.historyCollection)
        .doc(userId)
        .collection('items')
        .get();

    final batch = _firestore.batch();
    for (final doc in snapshot.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  // ── Favorites ──────────────────────────────────────────────────────────────
  Future<List<TranslationModel>> getFavorites() async {
    if (userId.isEmpty) return [];
    final snapshot = await _firestore
        .collection(AppConstants.favoritesCollection)
        .doc(userId)
        .collection('items')
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs
        .map(TranslationModel.fromFirestore)
        .toList();
  }

  Future<void> saveFavorite(TranslationModel translation) async {
    await _firestore
        .collection(AppConstants.favoritesCollection)
        .doc(userId)
        .collection('items')
        .doc(translation.id)
        .set({...translation.toFirestore(), 'isFavorite': true});
  }

  Future<void> removeFavorite(String id) async {
    await _firestore
        .collection(AppConstants.favoritesCollection)
        .doc(userId)
        .collection('items')
        .doc(id)
        .delete();
  }
}
