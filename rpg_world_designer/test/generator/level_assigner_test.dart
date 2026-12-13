// Tests für die Ebenen-Zuweisung (level_assigner.dart).

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:rpg_world_designer/generator/level_assigner.dart';
import 'package:rpg_world_designer/models/tarot_card.dart';
import 'package:rpg_world_designer/rules/dungeon_math.dart';

TarotCardRef card(int value) => TarotCardRef(value: value, name: 'K$value');

void main() {
  test('X = 3 → 3 Ebenen (Eingang, mittel, tiefste)', () {
    final plan = planLevels([card(2), card(30), card(83)], Random(1));

    expect(plan.levelCount, 3);
    expect(plan.cardsPerLevel[0].single.value, 2);
    expect(plan.cardsPerLevel[1].single.value, 30);
    expect(plan.cardsPerLevel[2].single.value, 83);
    expect(plan.levelByValue, {2: 1, 30: 2, 83: 3});
  });

  test('X = 6 → 5 Ebenen, Ebene 1 mit ⌊6/3⌋ = 2 Karten', () {
    final sorted = [card(1), card(5), card(9), card(20), card(40), card(80)];
    final plan = planLevels(sorted, Random(1));

    expect(plan.levelCount, 5);
    expect(plan.cardsPerLevel[0].map((c) => c.value).toList(), [1, 5]);
    expect(plan.cardsPerLevel[4].single.value, 80);
    expect(plan.levelByValue[1], 1);
    expect(plan.levelByValue[80], 5);
  });

  test('Je 1 Karte pro mittlerer Ebene, alle Werte genau einmal zugeordnet', () {
    final sorted = [for (var i = 1; i <= 12; i++) card(i)];
    final plan = planLevels(sorted, Random(7));

    expect(plan.levelCount, levelCount(12));
    expect(plan.cardsPerLevel.expand((e) => e).length, 12);
    for (var i = 1; i < plan.levelCount; i++) {
      expect(plan.cardsPerLevel[i].length, 1);
    }
    expect(plan.levelByValue.keys.toSet(), sorted.map((c) => c.value).toSet());
  });
}
