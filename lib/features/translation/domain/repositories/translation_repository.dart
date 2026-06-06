import 'package:dartz/dartz.dart';
import '../../../../core/errors/failure.dart';
import '../entities/language_entity.dart';
import '../entities/translation_entity.dart';

abstract class TranslationRepository {
  Future<Either<Failure, List<LanguageEntity>>> getSupportedLanguages();

  Future<Either<Failure, TranslationEntity>> translateText({
    required String text,
    required String sourceLanguage,
    required String targetLanguage,
  });

  Future<Either<Failure, List<TranslationEntity>>> getHistory();
  Future<Either<Failure, void>> deleteHistoryItem(String id);
  Future<Either<Failure, void>> clearHistory();

  Future<Either<Failure, List<TranslationEntity>>> getFavorites();
  Future<Either<Failure, void>> saveFavorite(TranslationEntity translation);
  Future<Either<Failure, void>> removeFavorite(String id);
}
