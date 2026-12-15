// Tests für die Ebenen-Zuweisung (level_assigner.dart).

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:rpg_world_designer/generator/level_assigner.dart';
import 'package:rpg_world_designer/models/tarot_card.dart';
import 'package:rpg_world_designer/rules/dungeon_math.dart';

TarotCardRef card(int value) => TarotCardRef(value: value, name: 'K$value');

List<int> valuesOf(LevelPlan plan) =>
    plan.cardsPerLevel.expand((e) => e).map((c) => c.value).toList();

void main() {
  test('X = 3, E = 3 → 3 Ebenen (Eingang, mittel, tiefste)', () {
    final plan =
        planLevels([card(2), card(30), card(83)], Random(1), levelCount: 3);

    expect(plan.levelCount, 3);
    expect(plan.cardsPerLevel[0].single.value, 2);
    expect(plan.cardsPerLevel[1].single.value, 30);
    expect(plan.cardsPerLevel[2].single.value, 83);
    expect(plan.levelByValue, {2: 1, 30: 2, 83: 3});
  });

  test('X = 6, E = 5 → je 1 Karte pro mittlerer Ebene (Modell A)', () {
    final sorted = [card(1), card(5), card(9), card(20), card(40), card(80)];
    final plan = planLevels(sorted, Random(1), levelCount: 5);

    expect(plan.levelCount, 5);
    expect(plan.cardsPerLevel[0].map((c) => c.value).toList(), [1, 5]);
    expect(plan.cardsPerLevel[4].single.value, 80);
    expect(plan.levelByValue[1], 1);
    expect(plan.levelByValue[80], 5);
  });

  test('X = 6, E = 3 → mittlere Ebene enthält alle übrigen Karten', () {
    final sorted = [card(1), card(5), card(9), card(20), card(40), card(80)];
    final plan = planLevels(sorted, Random(1), levelCount: 3);

    expect(plan.levelCount, 3);
    expect(plan.cardsPerLevel[0].map((c) => c.value).toList(), [1, 5]);
    expect(plan.cardsPerLevel[1].map((c) => c.value).toSet(), {9, 20, 40});
    expect(plan.cardsPerLevel[2].single.value, 80);
  });

  test('jede Zwischenebene ≥ 1 Karte, alle Werte genau einmal zugeordnet', () {
    final sorted = [for (var i = 1; i <= 12; i++) card(i)];
    final plan = planLevels(sorted, Random(7), levelCount: 6);

    expect(plan.levelCount, 6);
    expect(plan.cardsPerLevel.expand((e) => e).length, 12);
    for (var i = 1; i < plan.levelCount - 1; i++) {
      expect(plan.cardsPerLevel[i].length, greaterThanOrEqualTo(1));
    }
    expect(plan.cardsPerLevel.last.single.value, 12);
    expect(plan.levelByValue.keys.toSet(), sorted.map((c) => c.value).toSet());
  });

  test('deterministisch bei gleichem Seed', () {
    final sorted = [for (var i = 1; i <= 12; i++) card(i)];
    final a = planLevels(sorted, Random(9), levelCount: 5);
    final b = planLevels(sorted, Random(9), levelCount: 5);
    expect(valuesOf(a), valuesOf(b));
    expect(a.levelByValue, b.levelByValue);
  });

  test('ungültige Ebenenanzahl wird abgelehnt', () {
    final sorted = [for (var i = 1; i <= 6; i++) card(i)];
    expect(() => planLevels(sorted, Random(1), levelCount: 2),
        throwsArgumentError);
    expect(
        () => planLevels(
            sorted, Random(1), levelCount: maxLevelCount(6) + 1),
        throwsArgumentError);
  });
}
