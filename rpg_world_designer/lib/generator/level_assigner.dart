// Zuweisung der gezogenen Karten zu Ebenen.

import 'dart:math' as math;

import '../models/tarot_card.dart';
import '../rules/dungeon_math.dart';

/// Ergebnis der Ebenen-Zuweisung.
class LevelPlan {
  const LevelPlan({required this.cardsPerLevel, required this.levelByValue});

  /// Karten je Ebene; Index 0 = Ebene 1.
  final List<List<TarotCardRef>> cardsPerLevel;

  /// Wertigkeit → Ebenennummer (1-basiert).
  final Map<int, int> levelByValue;

  /// Anzahl der Ebenen.
  int get levelCount => cardsPerLevel.length;
}

/// Verteilt die aufsteigend sortierte Ziehung auf [levelCount] Ebenen
/// (Modell B: Ebenenanzahl E wählbar):
/// - unterste ⌊X/3⌋ Karten → Ebene 1 (Eingang, Haupteingang = niedrigste),
/// - höchste Karte → tiefste Ebene,
/// - übrige Karten gemischt auf die E−2 Zwischenebenen; jede Zwischenebene
///   erhält mindestens eine Karte, die restlichen werden zufällig verteilt.
LevelPlan planLevels(
  List<TarotCardRef> sortedAsc,
  math.Random random, {
  required int levelCount,
}) {
  final x = sortedAsc.length;
  if (x < 3) {
    throw ArgumentError.value(
        x, 'sortedAsc', 'Mindestens 3 Karten erforderlich');
  }

  final entrance = entranceCardCount(x);
  final maxLevels = maxLevelCount(x);
  if (levelCount < 3 || levelCount > maxLevels) {
    throw ArgumentError.value(
        levelCount, 'levelCount', 'Muss zwischen 3 und $maxLevels liegen');
  }

  final cardsPerLevel = <List<TarotCardRef>>[];
  final levelByValue = <int, int>{};

  // Ebene 1: Eingangskarten.
  final entranceCards = sortedAsc.sublist(0, entrance);
  cardsPerLevel.add(entranceCards);
  for (final card in entranceCards) {
    levelByValue[card.value] = 1;
  }

  // Mittlere Ebenen (2 … levelCount-1): übrige Karten bis auf die höchste,
  // gemischt; je Zwischenebene mindestens eine Karte, Rest zufällig verteilt.
  final middleCards = sortedAsc.sublist(entrance, x - 1)..shuffle(random);
  final middleLevels = levelCount - 2;
  final buckets = <List<TarotCardRef>>[
    for (var i = 0; i < middleLevels; i++) <TarotCardRef>[],
  ];
  for (var i = 0; i < middleLevels; i++) {
    buckets[i].add(middleCards[i]);
  }
  for (var i = middleLevels; i < middleCards.length; i++) {
    buckets[random.nextInt(middleLevels)].add(middleCards[i]);
  }
  for (var i = 0; i < middleLevels; i++) {
    final level = 2 + i;
    cardsPerLevel.add(buckets[i]);
    for (final card in buckets[i]) {
      levelByValue[card.value] = level;
    }
  }

  // Tiefste Ebene: höchste Wertigkeit.
  final deepest = sortedAsc[x - 1];
  cardsPerLevel.add([deepest]);
  levelByValue[deepest.value] = levelCount;

  return LevelPlan(cardsPerLevel: cardsPerLevel, levelByValue: levelByValue);
}
