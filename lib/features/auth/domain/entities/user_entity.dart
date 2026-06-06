import 'package:equatable/equatable.dart';

/// Domain entity representing the authenticated user.
class UserEntity extends Equatable {
  final String uid;
  final String email;
  final String displayName;
  final String? photoUrl;
  final int totalTranslations;
  final int totalFavorites;
  final DateTime createdAt;

  const UserEntity({
    required this.uid,
    required this.email,
    required this.displayName,
    this.photoUrl,
    this.totalTranslations = 0,
    this.totalFavorites = 0,
    required this.createdAt,
  });

  UserEntity copyWith({
    String? displayName,
    String? photoUrl,
    int? totalTranslations,
    int? totalFavorites,
  }) {
    return UserEntity(
      uid: uid,
      email: email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      totalTranslations: totalTranslations ?? this.totalTranslations,
      totalFavorites: totalFavorites ?? this.totalFavorites,
      createdAt: createdAt,
    );
  }

  @override
  List<Object?> get props => [uid, email, displayName, photoUrl, totalTranslations, totalFavorites];
}
