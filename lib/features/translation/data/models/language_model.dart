import '../../../../core/constants/app_constants.dart';
import '../../domain/entities/language_entity.dart';

/// Language model for API serialization.
class LanguageModel extends LanguageEntity {
  const LanguageModel({
    required super.code,
    required super.name,
    required super.flag,
    super.nativeName,
  });

  factory LanguageModel.fromJson(Map<String, dynamic> json) {
    return LanguageModel(
      code: json['code'] as String,
      name: json['name'] as String,
      flag: json['flag'] as String? ?? '🌐',
      nativeName: json['nativeName'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'code': code,
    'name': name,
    'flag': flag,
    'nativeName': nativeName,
  };

  /// Build from fallback constants list.
  factory LanguageModel.fromConstant(Map<String, String> map) {
    return LanguageModel(
      code: map['code']!,
      name: map['name']!,
      flag: map['flag']!,
    );
  }

  static List<LanguageModel> get fallbackList => AppConstants.fallbackLanguages
      .map(LanguageModel.fromConstant)
      .toList();
}
