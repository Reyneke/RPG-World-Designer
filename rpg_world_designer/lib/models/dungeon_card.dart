// Referenz auf eine Ex-Umbra-Dungeonkarte.

import 'enums.dart';

/// Referenz auf eine Ex-Umbra-Dungeonkarte (Prompt), identifiziert über
/// Kategorie + Index innerhalb der Kategorie.
class DungeonCardRef {
  const DungeonCardRef({
    required this.category,
    required this.index,
    required this.name,
  });

  /// Kategorie der Karte (1–4).
  final DungeonCardCategory category;

  /// Index innerhalb der Kategorie (1–20).
  final int index;

  /// Name/Prompt der Karte.
  final String name;

  Map<String, dynamic> toJson() => {
        'category': category.name,
        'index': index,
        'name': name,
      };

  factory DungeonCardRef.fromJson(Map<String, dynamic> json) => DungeonCardRef(
        category:
            DungeonCardCategory.values.byName(json['category'] as String),
        index: json['index'] as int,
        name: json['name'] as String,
      );

  @override
  bool operator ==(Object other) =>
      other is DungeonCardRef &&
      other.category == category &&
      other.index == index;

  @override
  int get hashCode => Object.hash(category, index);

  @override
  String toString() => '$name (${category.labelDe} $index)';
}
