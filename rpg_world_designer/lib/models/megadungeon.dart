// Megadungeon: das Endergebnis des Generators.

import 'dart:convert';

import 'connection.dart';
import 'level.dart';
import 'tarot_card.dart';

/// Gesamter Megadungeon: das Endergebnis des Generators.
class Megadungeon {
  const Megadungeon({
    required this.name,
    required this.drawCountX,
    this.drawnCards = const [],
    this.levels = const [],
    this.connections = const [],
    this.createdAt,
  });

  /// Name des Megadungeons.
  final String name;

  /// Anzahl der gezogenen Tarotkarten X (3–83).
  final int drawCountX;

  /// Gezogene Tarotkarten, aufsteigend nach Wertigkeit sortiert.
  final List<TarotCardRef> drawnCards;

  /// Ebenen (Ebene 1 = Eingangsebene).
  final List<Level> levels;

  /// Verbindungen zwischen Karten/Unterdungeons.
  final List<Connection> connections;

  /// Erstellungszeitpunkt (optional).
  final DateTime? createdAt;

  Map<String, dynamic> toJson() => {
        'name': name,
        'drawCountX': drawCountX,
        'drawnCards': drawnCards.map((c) => c.toJson()).toList(),
        'levels': levels.map((l) => l.toJson()).toList(),
        'connections': connections.map((c) => c.toJson()).toList(),
        'createdAt': createdAt?.toIso8601String(),
      };

  factory Megadungeon.fromJson(Map<String, dynamic> json) => Megadungeon(
        name: json['name'] as String,
        drawCountX: json['drawCountX'] as int,
        drawnCards: (json['drawnCards'] as List? ?? const [])
            .map((e) => TarotCardRef.fromJson(e as Map<String, dynamic>))
            .toList(),
        levels: (json['levels'] as List? ?? const [])
            .map((e) => Level.fromJson(e as Map<String, dynamic>))
            .toList(),
        connections: (json['connections'] as List? ?? const [])
            .map((e) => Connection.fromJson(e as Map<String, dynamic>))
            .toList(),
        createdAt: json['createdAt'] == null
            ? null
            : DateTime.parse(json['createdAt'] as String),
      );

  /// Serialisiert den Megadungeon als eingerückten JSON-String.
  String toJsonString() => const JsonEncoder.withIndent('  ').convert(toJson());

  /// Rekonstruiert einen Megadungeon aus einem JSON-String.
  static Megadungeon fromJsonString(String source) =>
      Megadungeon.fromJson(jsonDecode(source) as Map<String, dynamic>);
}
