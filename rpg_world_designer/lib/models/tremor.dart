// Tremor-Ereignis eines Unterdungeons.

/// Dungeonmodifikation, ausgelöst über die W20-Tabelle.
class TremorEvent {
  const TremorEvent({
    required this.turn,
    this.roll,
    this.key,
    this.title,
    this.description = '',
  });

  /// Zug, in dem der Tremor ausgelöst wurde.
  final int turn;

  /// W20-Ergebnis (falls gewürfelt).
  final int? roll;

  /// Stabiler Schlüssel des Tabelleneintrags (z. B. `defeated`).
  final String? key;

  /// Deutscher Titel des Tabelleneintrags.
  final String? title;

  /// Beschreibung/Anweisung der Modifikation.
  final String description;

  Map<String, dynamic> toJson() => {
        'turn': turn,
        'roll': roll,
        'key': key,
        'title': title,
        'description': description,
      };

  factory TremorEvent.fromJson(Map<String, dynamic> json) => TremorEvent(
        turn: json['turn'] as int,
        roll: json['roll'] as int?,
        key: json['key'] as String?,
        title: json['title'] as String?,
        description: json['description'] as String? ?? '',
      );
}
