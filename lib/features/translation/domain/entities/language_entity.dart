import 'package:equatable/equatable.dart';

/// Domain entity representing a supported language.
class LanguageEntity extends Equatable {
  final String code;
  final String name;
  final String flag;
  final String nativeName;

  const LanguageEntity({
    required this.code,
    required this.name,
    required this.flag,
    this.nativeName = '',
  });

  @override
  List<Object> get props => [code, name];

  @override
  String toString() => '$flag $name';
}
