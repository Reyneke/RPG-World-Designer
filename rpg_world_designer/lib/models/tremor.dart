// Tremor-Ereignis eines Unterdungeons.

/// Dungeonmodifikation, ausgelöst über die W20-Tabelle.
class TremorEvent {
  const TremorEvent({required this.turn, this.roll, this.description = ''});

  /// Zug, in dem der Tremor ausgelöst wurde.
  final int turn;

  /// W20-Ergebnis (falls gewürfelt).
  final int? roll;

  /// Beschreibung der Modifikation / des Tabellen-Ergebnisses.
  final String description;

  Map<String, dynamic> toJson() => {
        'turn': turn,
        'roll': roll,
        'description': description,
      };

  factory TremorEvent.fromJson(Map<String, dynamic> json) => TremorEvent(
        turn: json['turn'] as int,
        roll: json['roll'] as int?,
        description: json['description'] as String? ?? '',
      );
}
