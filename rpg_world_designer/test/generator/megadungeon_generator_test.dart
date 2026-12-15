// Tests für den Megadungeon-Generator.

import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:rpg_world_designer/data/card_catalog.dart';
import 'package:rpg_world_designer/data/tremor_table.dart';
import 'package:rpg_world_designer/generator/generator_config.dart';
import 'package:rpg_world_designer/generator/megadungeon_generator.dart';
import 'package:rpg_world_designer/models/models.dart';
import 'package:rpg_world_designer/rules/dungeon_math.dart';

CardCatalog loadCatalog() => CardCatalog.fromJsonString(
  File('assets/data/cards.json').readAsStringSync(),
);

TremorTable loadTremorTable() => TremorTable.fromJsonString(
  File('assets/data/tremor_table.json').readAsStringSync(),
);

MegadungeonGenerator generatorWithSeed(int seed) => MegadungeonGenerator(
  random: Random(seed),
  clock: () => DateTime(2026, 12, 13),
);

void main() {
  final catalog = loadCatalog();
  final tremorTable = loadTremorTable();

  test('X = 3 → 3 Ebenen, 1 Eingang, tiefste = höchste Wertigkeit', () {
    final d = generatorWithSeed(
      1,
    ).generate(catalog, const MegadungeonConfig(name: 'Test', drawCountX: 3), tremorTable: tremorTable);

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
    ).generate(
      catalog,
      const MegadungeonConfig(name: 'A', drawCountX: 12),
      tremorTable: tremorTable,
    );
    final b = generatorWithSeed(
      42,
    ).generate(
      catalog,
      const MegadungeonConfig(name: 'A', drawCountX: 12),
      tremorTable: tremorTable,
    );
    expect(b.toJson(), a.toJson());
  });

  test('Deterministisch bei gleichem config.seed', () {
    Megadungeon generateSeeded(int seed) =>
        MegadungeonGenerator(clock: _fixedClock).generate(
          catalog,
          MegadungeonConfig(name: 'S', drawCountX: 10, seed: seed),
          tremorTable: tremorTable,
        );
    expect(generateSeeded(7).toJson(), generateSeeded(7).toJson());
  });

  test('X = 83 → 57 Ebenen, 27 Eingangskarten, keine Duplikate', () {
    final d = generatorWithSeed(
      3,
    ).generate(catalog, const MegadungeonConfig(name: 'Max', drawCountX: 83), tremorTable: tremorTable);

    expect(d.drawnCards.length, 83);
    expect(d.levels.length, maxLevelCount(83));
    expect(d.levels.first.subDungeons.length, entranceCardCount(83));
    expect(d.drawnCards.map((c) => c.value).toSet().length, 83);
  });

  test('E wählbar: levelCount verteilt Karten auf alle Ebenen', () {
    final d = generatorWithSeed(4).generate(
      catalog,
      const MegadungeonConfig(name: 'E', drawCountX: 83, levelCount: 10),
      tremorTable: tremorTable,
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
        tremorTable: tremorTable,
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
        tremorTable: tremorTable,
      ),
      throwsArgumentError,
    );
  });

  test('Ziehung ohne Zurücklegen, aufsteigend sortiert', () {
    final d = generatorWithSeed(
      5,
    ).generate(catalog, const MegadungeonConfig(name: 'T', drawCountX: 30), tremorTable: tremorTable);

    final values = d.drawnCards.map((c) => c.value).toList();
    final sorted = List<int>.of(values)..sort();
    expect(values.toSet().length, 30);
    expect(values, sorted);
  });

  test('Grundaspekte aus den Karten-Themen des Katalogs', () {
    final d = generatorWithSeed(
      11,
    ).generate(catalog, const MegadungeonConfig(name: 'Themen', drawCountX: 9), tremorTable: tremorTable);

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
    ).generate(catalog, const MegadungeonConfig(name: 'V', drawCountX: 9), tremorTable: tremorTable);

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
    ).generate(catalog, const MegadungeonConfig(name: 'RT', drawCountX: 8), tremorTable: tremorTable);
    final restored = Megadungeon.fromJsonString(d.toJsonString());
    expect(restored.toJson(), d.toJson());
  });

  test('Ungültiges X wird abgelehnt', () {
    final gen = generatorWithSeed(0);
    expect(
      () => gen.generate(
        catalog,
        const MegadungeonConfig(name: 'X', drawCountX: 2),
        tremorTable: tremorTable,
      ),
      throwsArgumentError,
    );
    expect(
      () => gen.generate(
        catalog,
        const MegadungeonConfig(name: 'X', drawCountX: 84),
        tremorTable: tremorTable,
      ),
      throwsArgumentError,
    );
  });
}

DateTime _fixedClock() => DateTime(2026, 12, 13);
