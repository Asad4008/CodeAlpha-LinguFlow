import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/translation_entity.dart';

/// Translation model for Firestore and API serialization.
class TranslationModel extends TranslationEntity {
  const TranslationModel({
    required super.id,
    required super.sourceText,
    required super.translatedText,
    required super.sourceLanguage,
    required super.targetLanguage,
    super.sourceLanguageName,
    super.targetLanguageName,
    required super.createdAt,
    super.isFavorite,
  });

  factory TranslationModel.fromJson(Map<String, dynamic> json, {String? id}) {
    return TranslationModel(
      id: id ?? json['id'] as String? ?? '',
      sourceText: json['sourceText'] as String? ?? '',
      translatedText: json['translatedText'] as String? ?? '',
      sourceLanguage: json['sourceLanguage'] as String? ?? 'en',
      targetLanguage: json['targetLanguage'] as String? ?? 'ur',
      sourceLanguageName: json['sourceLanguageName'] as String? ?? '',
      targetLanguageName: json['targetLanguageName'] as String? ?? '',
      createdAt: json['createdAt'] is String
          ? DateTime.parse(json['createdAt'] as String)
          : (json['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isFavorite: json['isFavorite'] as bool? ?? false,
    );
  }

  factory TranslationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TranslationModel.fromJson(data, id: doc.id);
  }

  Map<String, dynamic> toFirestore() => {
    'sourceText': sourceText,
    'translatedText': translatedText,
    'sourceLanguage': sourceLanguage,
    'targetLanguage': targetLanguage,
    'sourceLanguageName': sourceLanguageName,
    'targetLanguageName': targetLanguageName,
    'createdAt': Timestamp.fromDate(createdAt),
    'isFavorite': isFavorite,
  };

  factory TranslationModel.fromEntity(TranslationEntity entity) {
    return TranslationModel(
      id: entity.id,
      sourceText: entity.sourceText,
      translatedText: entity.translatedText,
      sourceLanguage: entity.sourceLanguage,
      targetLanguage: entity.targetLanguage,
      sourceLanguageName: entity.sourceLanguageName,
      targetLanguageName: entity.targetLanguageName,
      createdAt: entity.createdAt,
      isFavorite: entity.isFavorite,
    );
  }
}
