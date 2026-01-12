// lib/models/user_model.dart
import 'package:flutter/foundation.dart';

@immutable
class UserModel {
  final String id;
  final String displayName;
  final String avatarUrl;
  final bool isOnline;
  final String? bio;

  const UserModel({
    required this.id,
    required this.displayName,
    required this.avatarUrl,
    this.isOnline = false,
    this.bio,
  });

  UserModel copyWith({
    String? id,
    String? displayName,
    String? avatarUrl,
    bool? isOnline,
    String? bio,
  }) {
    return UserModel(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isOnline: isOnline ?? this.isOnline,
      bio: bio ?? this.bio,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserModel &&
        other.id == id &&
        other.displayName == displayName &&
        other.avatarUrl == avatarUrl &&
        other.isOnline == isOnline &&
        other.bio == bio;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        displayName.hashCode ^
        avatarUrl.hashCode ^
        isOnline.hashCode ^
        bio.hashCode;
  }

  @override
  String toString() {
    return 'UserModel(id: $id, displayName: $displayName, avatarUrl: $avatarUrl, isOnline: $isOnline, bio: $bio)';
  }
}
