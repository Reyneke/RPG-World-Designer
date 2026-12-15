// Zuweisung einer Dungeonkarte zu einem Aspekt im Herz-Turn.

import 'dungeon_card.dart';

/// Zuweisung einer zufällig gezogenen Dungeonkarte zu einem Aspekt im
/// Herz-Turn (Ex Umbra: „for each aspect, play a random card“).
class HeartAssignment {
  const HeartAssignment({required this.aspect, required this.dungeonCard});

  /// Text des zugeordneten Aspekts (nicht leer).
  final String aspect;

  /// Zufällig zugeordnete Dungeonkarte.
  final DungeonCardRef dungeonCard;

  Map<String, dynamic> toJson() => {
        'aspect': aspect,
        'dungeonCard': dungeonCard.toJson(),
      };

  factory HeartAssignment.fromJson(Map<String, dynamic> json) =>
      HeartAssignment(
        aspect: json['aspect'] as String,
        dungeonCard: DungeonCardRef.fromJson(
          json['dungeonCard'] as Map<String, dynamic>,
        ),
      );
}
