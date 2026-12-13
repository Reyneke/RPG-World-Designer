// Turn Clock eines Unterdungeons.

/// Zählwerk der Entdeckungszüge eines Unterdungeons inkl. Tremorlinien.
class TurnClock {
  const TurnClock({
    required this.totalTurns,
    this.tremorTurns = const [],
    this.heartTurnDone = false,
  });

  /// Gesamtzahl der Entdeckungszüge (2G).
  final int totalTurns;

  /// Züge, auf denen eine Tremorlinie liegt (aufsteigend).
  final List<int> tremorTurns;

  /// true, sobald der Herz-Turn durchgeführt wurde.
  final bool heartTurnDone;

  Map<String, dynamic> toJson() => {
        'totalTurns': totalTurns,
        'tremorTurns': tremorTurns,
        'heartTurnDone': heartTurnDone,
      };

  factory TurnClock.fromJson(Map<String, dynamic> json) => TurnClock(
        totalTurns: json['totalTurns'] as int,
        tremorTurns: (json['tremorTurns'] as List? ?? const [])
            .map((e) => e as int)
            .toList(),
        heartTurnDone: json['heartTurnDone'] as bool? ?? false,
      );
}
