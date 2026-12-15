// Tests für den Megadungeon-Generator.

import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:rpg_world_designer/data/card_catalog.dart';
import 'package:rpg_world_designer/generator/generator_config.dart';
import 'package:rpg_world_designer/generator/megadungeon_generator.dart';
import 'package:rpg_world_designer/models/models.dart';
import 'package:rpg_world_designer/rules/dungeon_math.dart';

CardCatalog loadCatalog() => CardCatalog.fromJsonString(
  File('assets/data/cards.json').readAsStringSync(),
);

MegadungeonGenerator generatorWithSeed(int seed) => MegadungeonGenerator(
  random: Random(seed),
  clock: () => DateTime(2026, 12, 13),
);

void main() {
  final catalog = loadCatalog();

  test('X = 3 → 3 Ebenen, 1 Eingang, tiefste = höchste Wertigkeit', () {
    final d = generatorWithSeed(
      1,
    ).generate(catalog, const MegadungeonConfig(name: 'Test', drawCountX: 3));

    expect(d.drawCountX, 3);
    expect(d.drawnCards.length, 3);
    expect(d.levels.length, maxLevelCount(3));
    expect(d.levels.first.isEntrance, isTrue);
    expect(d.levels.first.subDungeons.length, entranceCardCount(3));
    expect(d.levels.last.isDeepest, isTrue);
    expect(
      d.levels.last.subDungeons.single.tarotCard.value,
      d.drawnCards.last.value,
    );
  });

  test('Deterministisch bei gleichem Seed (injiziert)', () {
    final a = generatorWithSeed(
      42,
    ).generate(catalog, const MegadungeonConfig(name: 'A', drawCountX: 12));
    final b = generatorWithSeed(
      42,
    ).generate(catalog, const MegadungeonConfig(name: 'A', drawCountX: 12));
    expect(b.toJson(), a.toJson());
  });

  test('Deterministisch bei gleichem config.seed', () {
    Megadungeon generateSeeded(int seed) =>
        MegadungeonGenerator(clock: _fixedClock).generate(
          catalog,
          MegadungeonConfig(name: 'S', drawCountX: 10, seed: seed),
        );
    expect(generateSeeded(7).toJson(), generateSeeded(7).toJson());
  });

  test('X = 83 → 57 Ebenen, 27 Eingangskarten, keine Duplikate', () {
    final d = generatorWithSeed(
      3,
    ).generate(catalog, const MegadungeonConfig(name: 'Max', drawCountX: 83));

    expect(d.drawnCards.length, 83);
    expect(d.levels.length, maxLevelCount(83));
    expect(d.levels.first.subDungeons.length, entranceCardCount(83));
    expect(d.drawnCards.map((c) => c.value).toSet().length, 83);
  });

  test('E wählbar: levelCount verteilt Karten auf alle Ebenen', () {
    final d = generatorWithSeed(4).generate(
      catalog,
      const MegadungeonConfig(name: 'E', drawCountX: 83, levelCount: 10),
    );

    expect(d.levels.length, 10);
    expect(d.levels.first.subDungeons.length, entranceCardCount(83));
    expect(d.levels.last.subDungeons.length, 1);
    expect(
      d.levels.last.subDungeons.single.tarotCard.value,
      d.drawnCards.last.value,
    );
    for (final level in d.levels) {
      expect(level.subDungeons, isNotEmpty);
    }
    final total = d.levels.fold<int>(
      0,
      (sum, level) => sum + level.subDungeons.length,
    );
    expect(total, 83);
  });

  test('ungültiges E wird abgelehnt', () {
    final gen = generatorWithSeed(0);
    expect(
      () => gen.generate(
        catalog,
        const MegadungeonConfig(name: 'X', drawCountX: 10, levelCount: 2),
      ),
      throwsArgumentError,
    );
    expect(
      () => gen.generate(
        catalog,
        MegadungeonConfig(
          name: 'X',
          drawCountX: 10,
          levelCount: maxLevelCount(10) + 1,
        ),
      ),
      throwsArgumentError,
    );
  });

  test('Ziehung ohne Zurücklegen, aufsteigend sortiert', () {
    final d = generatorWithSeed(
      5,
    ).generate(catalog, const MegadungeonConfig(name: 'T', drawCountX: 30));

    final values = d.drawnCards.map((c) => c.value).toList();
    final sorted = List<int>.of(values)..sort();
    expect(values.toSet().length, 30);
    expect(values, sorted);
  });

  test('Grundaspekte aus den Karten-Themen des Katalogs', () {
    final d = generatorWithSeed(
      11,
    ).generate(catalog, const MegadungeonConfig(name: 'Themen', drawCountX: 9));

    for (final level in d.levels) {
      for (final sd in level.subDungeons) {
        final entry = catalog.tarot.firstWhere(
          (c) => c.value == sd.tarotCard.value,
        );
        expect(sd.tarotCard.themes, entry.themes);
        for (final theme in entry.themes) {
          expect(
            sd.aspects.any((a) => a.fromTarotCard && a.text == theme),
            isTrue,
            reason:
                'Thema "$theme" fehlt als Grundaspekt bei '
                'Karte ${sd.tarotCard.value}',
          );
        }
      }
    }
  });

  test('Ebene 1 = vollständiger Graph (Verbindungen)', () {
    final d = generatorWithSeed(
      9,
    ).generate(catalog, const MegadungeonConfig(name: 'V', drawCountX: 9));

    final entranceValues = d.levels.first.subDungeons
        .map((s) => s.tarotCard.value)
        .toSet();
    final levelEdges = d.connections
        .where(
          (c) =>
              entranceValues.contains(c.fromValue) &&
              entranceValues.contains(c.toValue),
        )
        .toList();
    final n = entranceValues.length;
    expect(levelEdges.length, n * (n - 1) ~/ 2);
  });

  test('JSON-Roundtrip des generierten Megadungeons', () {
    final d = generatorWithSeed(
      2,
    ).generate(catalog, const MegadungeonConfig(name: 'RT', drawCountX: 8));
    final restored = Megadungeon.fromJsonString(d.toJsonString());
    expect(restored.toJson(), d.toJson());
  });

  test('Ungültiges X wird abgelehnt', () {
    final gen = generatorWithSeed(0);
    expect(
      () => gen.generate(
        catalog,
        const MegadungeonConfig(name: 'X', drawCountX: 2),
      ),
      throwsArgumentError,
    );
    expect(
      () => gen.generate(
        catalog,
        const MegadungeonConfig(name: 'X', drawCountX: 84),
      ),
      throwsArgumentError,
    );
  });
}

DateTime _fixedClock() => DateTime(2026, 12, 13);
