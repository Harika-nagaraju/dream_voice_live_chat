// lib/models/gift_model.dart
import 'package:flutter/foundation.dart';

enum GiftType { big, mini, special }

@immutable
class Gift {
  final String id;
  final String name;
  final String category; // premium, mini, special
  final int priceCoins;
  final String? iconAsset;
  final String? lottieAsset;

  const Gift({
    required this.id,
    required this.name,
    required this.category,
    required this.priceCoins,
    this.iconAsset,
    this.lottieAsset,
  });

  Gift copyWith({
    String? id,
    String? name,
    String? category,
    int? priceCoins,
    String? iconAsset,
    String? lottieAsset,
  }) {
    return Gift(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      priceCoins: priceCoins ?? this.priceCoins,
      iconAsset: iconAsset ?? this.iconAsset,
      lottieAsset: lottieAsset ?? this.lottieAsset,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Gift &&
        other.id == id &&
        other.name == name &&
        other.category == category &&
        other.priceCoins == priceCoins;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        category.hashCode ^
        priceCoins.hashCode;
  }

  @override
  String toString() {
    return 'Gift(id: $id, name: $name, category: $category, priceCoins: $priceCoins)';
  }
}
