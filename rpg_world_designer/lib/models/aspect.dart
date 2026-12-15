// Aspekt eines Unterdungeons.

import 'dungeon_card.dart';
import 'enums.dart';

/// Übergreifende Gefahrenquelle eines Unterdungeons.
class Aspect {
  const Aspect({
    required this.text,
    this.source = AspectSource.manual,
    this.dungeonCard,
  });

  /// Beschreibung/Name des Aspekts.
  final String text;

  /// Herkunft des Aspekts (Tarotkarte, Dungeonkarte oder manuell).
  final AspectSource source;

  /// Zugehörige Ex-Umbra-Dungeonkarte, falls der Aspekt daraus abgeleitet ist.
  final DungeonCardRef? dungeonCard;

  /// true, wenn der Aspekt durch die Tarotkarte des Unterdungeons
  /// vorgegeben ist.
  bool get fromTarotCard => source == AspectSource.tarotCard;

  Map<String, dynamic> toJson() => {
        'text': text,
        'source': source.name,
        'dungeonCard': dungeonCard?.toJson(),
      };

  factory Aspect.fromJson(Map<String, dynamic> json) => Aspect(
        text: json['text'] as String,
        source: json['source'] != null
            ? AspectSource.values.byName(json['source'] as String)
            : (json['fromTarotCard'] as bool? ?? false
                ? AspectSource.tarotCard
                : AspectSource.manual),
        dungeonCard: json['dungeonCard'] == null
            ? null
            : DungeonCardRef.fromJson(
                json['dungeonCard'] as Map<String, dynamic>),
      );

  @override
  String toString() => text;
}
