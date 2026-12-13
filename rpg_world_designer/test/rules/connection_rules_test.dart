// Tests für die Verbindungsregeln (connection_rules.dart).

import 'package:flutter_test/flutter_test.dart';
import 'package:rpg_world_designer/models/enums.dart';
import 'package:rpg_world_designer/models/tarot_card.dart';
import 'package:rpg_world_designer/rules/connection_rules.dart';

TarotCardRef c(int value) => TarotCardRef(value: value, name: 'K$value');

void main() {
  group('Verbindungsregeln', () {
    test('Gleiche Ebene: vollständiger Graph', () {
      final edges = computeEdges(
        sortedDrawn: [c(2), c(3), c(5)],
        levelByValue: {2: 1, 3: 1, 5: 1},
      );
      expect(
          edges.map((e) => '${e.fromValue}-${e.toValue}').toSet(),
          {'2-3', '2-5', '3-5'});
      expect(edges.every((e) => e.rule == ConnectionRule.sameLevel), isTrue);
    });

    test('Wertigkeitskette: direkte Nachbarn verbunden', () {
      final edges = computeEdges(
        sortedDrawn: [c(2), c(4), c(6)],
        levelByValue: {2: 1, 4: 2, 6: 3},
      );
      expect(
          edges.any((e) =>
              e.fromValue == 2 &&
              e.toValue == 4 &&
              e.rule == ConnectionRule.valueChain),
          isTrue);
      expect(
          edges.any((e) =>
              e.fromValue == 4 &&
              e.toValue == 6 &&
              e.rule == ConnectionRule.valueChain),
          isTrue);
      // 2 und 6 sind keine direkten Nachbarn → keine Kette.
      expect(edges.any((e) => e.fromValue == 2 && e.toValue == 6), isFalse);
    });

    test('Teilbarkeit: nur benachbarte Ebenen', () {
      final edges = computeEdges(
        sortedDrawn: [c(2), c(5), c(10)],
        levelByValue: {2: 1, 5: 2, 10: 2},
      );
      // 2 teilt 10, Ebenen 1 und 2 sind benachbart → Teilbarkeit.
      expect(
          edges.any((e) =>
              e.fromValue == 2 &&
              e.toValue == 10 &&
              e.rule == ConnectionRule.divisibility),
          isTrue);
    });

    test('Teilbarkeit: Wert 1 als Divisor ausgeschlossen', () {
      final edges = computeEdges(
        sortedDrawn: [c(1), c(2), c(3)],
        levelByValue: {1: 1, 2: 2, 3: 3},
      );
      expect(edges.where((e) => e.rule == ConnectionRule.divisibility),
          isEmpty);
    });
  });
}
