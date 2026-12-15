// Reine, ableitende Regeln für das Dungeon-Design.

import 'dart:math' as math;

/// Anzahl der Eingangskarten = ⌊X / 3⌋.
int entranceCardCount(int drawCount) => drawCount ~/ 3;

/// Anzahl der Nebeneingänge = ⌊X / 3⌋ − 1 (mindestens 0).
int secondaryEntranceCount(int drawCount) => math.max(0, (drawCount ~/ 3) - 1);

/// Maximale Ebenenanzahl = X − ⌊X / 3⌋ + 1 (Modell A: je Karte eine Ebene).
///
/// Die tatsächliche Ebenenanzahl E wird vom Nutzer gewählt und liegt in
/// 3 ≤ E ≤ [maxLevelCount]. Bei E = [maxLevelCount] erhält jede Zwischenebene
/// genau eine Karte.
int maxLevelCount(int drawCount) => drawCount - (drawCount ~/ 3) + 1;

/// Anzahl der Räume = 2G.
int roomCount(int size) => 2 * size;

/// Anzahl der Tremors = 1 + ⌊G / 6⌋.
int tremorCount(int size) => 1 + (size ~/ 6);

/// Anzahl der Aspekte = 4 + ⌊G / 6⌋ (inkl. Tarotkarten-Aspekt).
///
/// Bildet das Minimum; die tatsächliche Anzahl liegt bei
/// [totalAspectCount], wenn die Karte mehr Themen als Aspekte liefert.
int aspectCount(int size) => 4 + (size ~/ 6);

/// Anzahl der Aspekte inkl. Grundaspekte = max(4 + ⌊G / 6⌋, Themenanzahl).
///
/// Die Influence-Themen der Tarotkarte bilden die Grundaspekte des
/// Unterdungeons; [aspectCount] ist das Minimum.
int totalAspectCount(int size, int themeCount) =>
    math.max(aspectCount(size), themeCount);

/// Zusätzliche Aspekte, die aus gezogenen Ex-Umbra-Dungeonkarten abgeleitet
/// werden (kommen zu den Grundaspekten hinzu).
const int cardAspectCount = 3;

/// Maximale Anzahl Features (Dungeonkarte + Aspekt) je Raum.
const int maxFeaturesPerRoom = 3;

/// Gefahrentokens im Dungeonpool = G × S.
int dungeonThreatTokens(int size, int difficulty) => size * difficulty;

/// Schatztokens im Dungeonpool = ⌈G × S / 2⌉.
int dungeonRewardTokens(int size, int difficulty) =>
    (size * difficulty / 2).ceil();

/// Gefahrentokens im Herzpool = 2 + S.
int heartThreatTokens(int difficulty) => 2 + difficulty;

/// Schatztokens im Herzpool = ⌈(2 + S) / 2⌉.
int heartRewardTokens(int difficulty) => ((2 + difficulty) / 2).ceil();

/// Zug, auf dem der k-te Tremor liegt: ⌈k × 2G / (m + 1)⌉ mit m = 1 + ⌊G / 6⌋.
int tremorTurn(int k, int size, int tremors) =>
    (k * 2 * size / (tremors + 1)).ceil();

/// Alle Tremor-Züge für eine Dungeongröße G (aufsteigend).
List<int> tremorTurns(int size) {
  final m = tremorCount(size);
  return [for (var k = 1; k <= m; k++) tremorTurn(k, size, m)];
}
