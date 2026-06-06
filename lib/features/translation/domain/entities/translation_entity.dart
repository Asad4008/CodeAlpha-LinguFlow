import 'package:equatable/equatable.dart';

/// Domain entity representing a translation result.
class TranslationEntity extends Equatable {
  final String id;
  final String sourceText;
  final String translatedText;
  final String sourceLanguage;
  final String targetLanguage;
  final String sourceLanguageName;
  final String targetLanguageName;
  final DateTime createdAt;
  final bool isFavorite;

  const TranslationEntity({
    required this.id,
    required this.sourceText,
    required this.translatedText,
    required this.sourceLanguage,
    required this.targetLanguage,
    this.sourceLanguageName = '',
    this.targetLanguageName = '',
    required this.createdAt,
    this.isFavorite = false,
  });

  TranslationEntity copyWith({bool? isFavorite}) {
    return TranslationEntity(
      id: id,
      sourceText: sourceText,
      translatedText: translatedText,
      sourceLanguage: sourceLanguage,
      targetLanguage: targetLanguage,
      sourceLanguageName: sourceLanguageName,
      targetLanguageName: targetLanguageName,
      createdAt: createdAt,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  @override
  List<Object> get props => [id, sourceText, translatedText, sourceLanguage, targetLanguage];
}
