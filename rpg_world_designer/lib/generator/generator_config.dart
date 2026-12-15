// Konfiguration des Megadungeon-Generators.

import '../models/enums.dart';

/// Legt fest, wie die Dungeongröße G der Unterdungeons bestimmt wird.
enum SizeMode {
  /// Feste Größe aus [MegadungeonConfig.fixedSize].
  fixed('Fest'),

  /// Zufällig im empfohlenen Bereich 3–5.
  recommendedRange('Empfohlen (3–5)'),

  /// Zufällig im vollen Bereich 2–12.
  fullRange('Voll (2–12)');

  const SizeMode(this.label);

  /// Deutsche Bezeichnung.
  final String label;
}

/// Eingaben für die Erzeugung eines Megadungeons.
class MegadungeonConfig {
  const MegadungeonConfig({
    required this.name,
    required this.drawCountX,
    this.levelCount,
    this.sizeMode = SizeMode.fixed,
    this.fixedSize = 3,
    this.difficulty = Difficulty.risky,
    this.seed,
  });

  /// Name des Megadungeons.
  final String name;

  /// Anzahl der zu ziehenden Tarotkarten X (3–83).
  final int drawCountX;

  /// Gewählte Ebenenanzahl E (3 ≤ E ≤ X − ⌊X / 3⌋ + 1).
  ///
  /// `null` bedeutet: Maximum verwenden (Modell A, je Karte eine Ebene).
  final int? levelCount;

  /// Wie G je Unterdungeon bestimmt wird.
  final SizeMode sizeMode;

  /// Feste Dungeongröße G bei [SizeMode.fixed] (2–12).
  final int fixedSize;

  /// Schwierigkeit S (Standard: 2 = Riskant).
  final Difficulty difficulty;

  /// Optionaler Startwert für reproduzierbare Ziehungen.
  final int? seed;
}
