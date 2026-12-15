// Tests für den Kartenkatalog (assets/data/cards.json).

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rpg_world_designer/data/card_catalog.dart';
import 'package:rpg_world_designer/models/enums.dart';

void main() {
  late CardCatalog catalog;

  setUpAll(() {
    catalog = CardCatalog.fromJsonString(
      File('assets/data/cards.json').readAsStringSync(),
    );
  });

  test('83 Tarotkarten mit eindeutigen Wertigkeiten 1–83', () {
    expect(catalog.tarot.length, CardCatalog.tarotCardCount);
    final values = catalog.tarot.map((c) => c.value).toList();
    expect(values.toSet().length, CardCatalog.tarotCardCount);
    expect(
      values,
      List<int>.generate(CardCatalog.tarotCardCount, (i) => i + 1),
    );
  });

  test('80 Dungeonkarten in 4 Kategorien × 20', () {
    expect(catalog.dungeon.length, CardCatalog.dungeonCardCount);
    final counts = <DungeonCardCategory, int>{};
    for (final card in catalog.dungeon) {
      counts[card.category] = (counts[card.category] ?? 0) + 1;
    }
    expect(counts.keys.length, 4);
    for (final category in DungeonCardCategory.values) {
      expect(counts[category], 20);
    }
  });

  test('validate() akzeptiert den echten Katalog', () {
    expect(() => catalog.validate(), returnsNormally);
  });

  test('alle Tarotkarten tragen 3–6 nicht-leere Influence-Themen', () {
    for (final card in catalog.tarot) {
      expect(card.themes.length, inInclusiveRange(3, 6));
      expect(card.themes.every((t) => t.trim().isNotEmpty), isTrue);
    }
    final dolphin = catalog.tarot.firstWhere((c) => c.value == 4);
    expect(dolphin.themes, contains('Journey'));
    final whale = catalog.tarot.firstWhere((c) => c.value == 42);
    expect(whale.themes.length, 6);
  });
}
