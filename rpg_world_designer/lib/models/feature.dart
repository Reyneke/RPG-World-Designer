// Feature eines Raums.

import 'dungeon_card.dart';
import 'enums.dart';

/// Erwähnenswertes Element in einem Raum (Bauwerk, schwacher Gegner,
/// einfache Falle, ...), abgeleitet aus Dungeonkarte + Aspekt.
class Feature {
  const Feature({
    required this.description,
    this.kind = FeatureKind.other,
    this.dungeonCard,
    this.aspect,
  });

  /// Kurzbeschreibung des Features.
  final String description;

  /// Art des Features.
  final FeatureKind kind;

  /// Zugehörige Dungeonkarte (Prompt), falls vorhanden.
  final DungeonCardRef? dungeonCard;

  /// Zugehöriger Aspekt (Text), falls vorhanden.
  final String? aspect;

  Map<String, dynamic> toJson() => {
        'description': description,
        'kind': kind.name,
        'dungeonCard': dungeonCard?.toJson(),
        'aspect': aspect,
      };

  factory Feature.fromJson(Map<String, dynamic> json) => Feature(
        description: json['description'] as String,
        kind: FeatureKind.values.byName(json['kind'] as String? ?? 'other'),
        dungeonCard: json['dungeonCard'] == null
            ? null
            : DungeonCardRef.fromJson(
                json['dungeonCard'] as Map<String, dynamic>),
        aspect: json['aspect'] as String?,
      );
}
