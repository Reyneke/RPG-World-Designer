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

/// Verteilt die aufsteigend sortierte Ziehung auf Ebenen (Modell A):
/// - unterste ⌊X/3⌋ Karten → Ebene 1 (Eingang, Haupteingang = niedrigste),
/// - höchste Karte → tiefste Ebene,
/// - übrige Karten gemischt, je 1 auf die Ebenen dazwischen.
LevelPlan planLevels(List<TarotCardRef> sortedAsc, math.Random random) {
  final x = sortedAsc.length;
  if (x < 3) {
    throw ArgumentError.value(
        x, 'sortedAsc', 'Mindestens 3 Karten erforderlich');
  }

  final entrance = entranceCardCount(x);
  final levels = levelCount(x);

  final cardsPerLevel = <List<TarotCardRef>>[];
  final levelByValue = <int, int>{};

  // Ebene 1: Eingangskarten.
  final entranceCards = sortedAsc.sublist(0, entrance);
  cardsPerLevel.add(entranceCards);
  for (final card in entranceCards) {
    levelByValue[card.value] = 1;
  }

  // Mittlere Ebenen (2 … levels-1): je 1 Karte, gemischt.
  final middle = sortedAsc.sublist(entrance, x - 1)..shuffle(random);
  for (var i = 0; i < middle.length; i++) {
    final level = 2 + i;
    cardsPerLevel.add([middle[i]]);
    levelByValue[middle[i].value] = level;
  }

  // Tiefste Ebene: höchste Wertigkeit.
  final deepest = sortedAsc[x - 1];
  cardsPerLevel.add([deepest]);
  levelByValue[deepest.value] = levels;

  return LevelPlan(cardsPerLevel: cardsPerLevel, levelByValue: levelByValue);
}
