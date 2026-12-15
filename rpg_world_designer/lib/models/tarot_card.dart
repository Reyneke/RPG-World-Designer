// Referenz auf eine Tarotkarte des Pathfinders-Decks.

/// Referenz auf eine Tarotkarte (Wertigkeit + Name) aus dem
/// Pathfinders-Deck (`assets/pdf/PathFinder2Sided.doc.pdf`).
class TarotCardRef {
  const TarotCardRef({
    required this.value,
    required this.name,
    this.themes = const [],
  });

  /// Eindeutige Wertigkeit der Karte (1–83).
  final int value;

  /// Name/Tier der Karte.
  final String name;

  /// Influence-Themen der Karte (Grundaspekte des Unterdungeons).
  final List<String> themes;

  Map<String, dynamic> toJson() => {
    'value': value,
    'name': name,
    'themes': themes,
  };

  factory TarotCardRef.fromJson(Map<String, dynamic> json) => TarotCardRef(
    value: json['value'] as int,
    name: json['name'] as String,
    themes: (json['themes'] as List?)?.cast<String>() ?? const [],
  );

  @override
  bool operator ==(Object other) =>
      other is TarotCardRef && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => '$value $name';
}
