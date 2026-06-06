import 'package:dartz/dartz.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/language_entity.dart';
import '../../domain/entities/translation_entity.dart';
import '../../domain/repositories/translation_repository.dart';
import '../datasources/translation_remote_datasource.dart';
import '../models/translation_model.dart';

class TranslationRepositoryImpl implements TranslationRepository {
  final TranslationRemoteDataSource _dataSource;

  TranslationRepositoryImpl(this._dataSource);

  @override
  Future<Either<Failure, List<LanguageEntity>>> getSupportedLanguages() async {
    try {
      final languages = await _dataSource.getSupportedLanguages();
      return Right(languages);
    } catch (e) {
      return Left(NetworkFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, TranslationEntity>> translateText({
    required String text,
    required String sourceLanguage,
    required String targetLanguage,
  }) async {
    try {
      final translation = await _dataSource.translateText(
        text: text,
        sourceLanguage: sourceLanguage,
        targetLanguage: targetLanguage,
      );
      return Right(translation);
    } on TranslationException catch (e) {
      return Left(TranslationFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<TranslationEntity>>> getHistory() async {
    try {
      final items = await _dataSource.getHistory();
      return Right(items);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteHistoryItem(String id) async {
    try {
      await _dataSource.deleteHistoryItem(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> clearHistory() async {
    try {
      await _dataSource.clearHistory();
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<TranslationEntity>>> getFavorites() async {
    try {
      final items = await _dataSource.getFavorites();
      return Right(items);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> saveFavorite(
    TranslationEntity translation,
  ) async {
    try {
      await _dataSource.saveFavorite(
        TranslationModel.fromEntity(translation),
      );
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> removeFavorite(String id) async {
    try {
      await _dataSource.removeFavorite(id);
      return const Right(null);
    } catch (e) {
      return Left(DatabaseFailure(e.toString()));
    }
  }
}
