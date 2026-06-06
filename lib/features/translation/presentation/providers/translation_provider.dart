import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/dio_client.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/datasources/translation_remote_datasource.dart';
import '../../data/models/language_model.dart';
import '../../data/repositories/translation_repository_impl.dart';
import '../../domain/entities/language_entity.dart';
import '../../domain/entities/translation_entity.dart';
import '../../domain/repositories/translation_repository.dart';

// ── Infrastructure ─────────────────────────────────────────────────────────────
final dioProvider = Provider((ref) {
  return DioClient.getInstance(
    authInterceptor: ref.watch(authInterceptorProvider),
  );
});

final translationDataSourceProvider = Provider<TranslationRemoteDataSource>((ref) {
  final user = ref.watch(currentUserProvider);
  return TranslationRemoteDataSource(
    ref.watch(dioProvider),
    ref.watch(firestoreProvider),
    user?.uid ?? '',
  );
});

final translationRepositoryProvider = Provider<TranslationRepository>((ref) {
  return TranslationRepositoryImpl(ref.watch(translationDataSourceProvider));
});

// ── Languages ──────────────────────────────────────────────────────────────────
final languagesProvider = FutureProvider<List<LanguageEntity>>((ref) async {
  final repo = ref.watch(translationRepositoryProvider);
  final result = await repo.getSupportedLanguages();
  return result.fold(
    (failure) => LanguageModel.fallbackList,
    (languages) => languages,
  );
});

// ── Translation State ──────────────────────────────────────────────────────────
class TranslationState {
  final String sourceText;
  final String? translatedText;
  final LanguageEntity? sourceLanguage;
  final LanguageEntity? targetLanguage;
  final bool isTranslating;
  final String? error;
  final TranslationEntity? lastTranslation;

  const TranslationState({
    this.sourceText = '',
    this.translatedText,
    this.sourceLanguage,
    this.targetLanguage,
    this.isTranslating = false,
    this.error,
    this.lastTranslation,
  });

  TranslationState copyWith({
    String? sourceText,
    String? translatedText,
    LanguageEntity? sourceLanguage,
    LanguageEntity? targetLanguage,
    bool? isTranslating,
    String? error,
    TranslationEntity? lastTranslation,
    bool clearError = false,
    bool clearTranslation = false,
  }) {
    return TranslationState(
      sourceText: sourceText ?? this.sourceText,
      translatedText: clearTranslation ? null : (translatedText ?? this.translatedText),
      sourceLanguage: sourceLanguage ?? this.sourceLanguage,
      targetLanguage: targetLanguage ?? this.targetLanguage,
      isTranslating: isTranslating ?? this.isTranslating,
      error: clearError ? null : (error ?? this.error),
      lastTranslation: clearTranslation ? null : (lastTranslation ?? this.lastTranslation),
    );
  }
}

class TranslationNotifier extends StateNotifier<TranslationState> {
  final TranslationRepository _repository;

  TranslationNotifier(this._repository) : super(const TranslationState());

  void initLanguages(List<LanguageEntity> languages) {
    if (state.sourceLanguage != null) return;
    final source = languages.firstWhere(
      (l) => l.code == AppConstants.defaultSourceLanguage,
      orElse: () => languages.first,
    );
    final target = languages.firstWhere(
      (l) => l.code == AppConstants.defaultTargetLanguage,
      orElse: () => languages.last,
    );
    state = state.copyWith(sourceLanguage: source, targetLanguage: target);
  }

  void setSourceText(String text) {
    state = state.copyWith(sourceText: text, clearTranslation: true, clearError: true);
  }

  void setSourceLanguage(LanguageEntity language) {
    state = state.copyWith(sourceLanguage: language, clearTranslation: true);
  }

  void setTargetLanguage(LanguageEntity language) {
    state = state.copyWith(targetLanguage: language, clearTranslation: true);
  }

  void swapLanguages() {
    state = state.copyWith(
      sourceLanguage: state.targetLanguage,
      targetLanguage: state.sourceLanguage,
      sourceText: state.translatedText ?? state.sourceText,
      clearTranslation: true,
    );
  }

  void clearInput() {
    state = state.copyWith(
      sourceText: '',
      clearTranslation: true,
      clearError: true,
    );
  }

  Future<void> translate() async {
    if (state.sourceText.trim().isEmpty) return;
    if (state.sourceLanguage == null || state.targetLanguage == null) return;

    state = state.copyWith(isTranslating: true, clearError: true);

    final result = await _repository.translateText(
      text: state.sourceText.trim(),
      sourceLanguage: state.sourceLanguage!.code,
      targetLanguage: state.targetLanguage!.code,
    );

    result.fold(
      (failure) {
        state = state.copyWith(isTranslating: false, error: failure.message);
      },
      (translation) {
        state = state.copyWith(
          isTranslating: false,
          translatedText: translation.translatedText,
          lastTranslation: translation,
        );
      },
    );
  }

  Future<bool> saveFavorite() async {
    final translation = state.lastTranslation;
    if (translation == null) return false;

    final result = await _repository.saveFavorite(translation);
    return result.isRight();
  }

  void clearError() {
    state = state.copyWith(clearError: true);
  }
}

final translationNotifierProvider =
    StateNotifierProvider<TranslationNotifier, TranslationState>(
  (ref) => TranslationNotifier(ref.watch(translationRepositoryProvider)),
);

// ── History ────────────────────────────────────────────────────────────────────
final historyProvider = FutureProvider<List<TranslationEntity>>((ref) async {
  final repo = ref.watch(translationRepositoryProvider);
  final result = await repo.getHistory();
  return result.fold((f) => [], (items) => items);
});

// ── Favorites ──────────────────────────────────────────────────────────────────
final favoritesProvider = FutureProvider<List<TranslationEntity>>((ref) async {
  final repo = ref.watch(translationRepositoryProvider);
  final result = await repo.getFavorites();
  return result.fold((f) => [], (items) => items);
});

// ── Connectivity ───────────────────────────────────────────────────────────────
// Re-exported from auth_provider but declared here for banner access
