// Referenz auf eine Tarotkarte des Pathfinders-Decks.

/// Referenz auf eine Tarotkarte (Wertigkeit + Name) aus dem
/// Pathfinders-Deck (`assets/pdf/PathFinder2Sided.doc.pdf`).
class TarotCardRef {
  const TarotCardRef({required this.value, required this.name});

  /// Eindeutige Wertigkeit der Karte (1–83).
  final int value;

  /// Name/Tier der Karte.
  final String name;

  Map<String, dynamic> toJson() => {'value': value, 'name': name};

  factory TarotCardRef.fromJson(Map<String, dynamic> json) => TarotCardRef(
        value: json['value'] as int,
        name: json['name'] as String,
      );

  @override
  bool operator ==(Object other) =>
      other is TarotCardRef && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => '$value $name';
}
