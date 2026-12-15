// Tests für die Vorbefüllung eines SubDungeons (sub_dungeon_prefill.dart).

import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:rpg_world_designer/data/card_catalog.dart';
import 'package:rpg_world_designer/data/tremor_table.dart';
import 'package:rpg_world_designer/generator/sub_dungeon_builder.dart';
import 'package:rpg_world_designer/generator/sub_dungeon_prefill.dart';
import 'package:rpg_world_designer/models/models.dart';
import 'package:rpg_world_designer/rules/dungeon_math.dart';

void main() {
  final catalog = CardCatalog.fromJsonString(
    File('assets/data/cards.json').readAsStringSync(),
  );
  final tremorTable = TremorTable.fromJsonString(
    File('assets/data/tremor_table.json').readAsStringSync(),
  );

  test('fügt 3 Karten-Aspekte hinzu (zusätzlich zu Themen/Platzhaltern)', () {
    const card = TarotCardRef(value: 62, name: 'Dragon');
    final skeleton = buildSubDungeonSkeleton(
      card,
      size: 4,
      difficulty: Difficulty.risky,
    );
    final sd = prefillSubDungeon(
      skeleton,
      catalog: catalog,
      tremorTable: tremorTable,
      random: Random(1),
    );

    expect(sd.aspects.length, totalAspectCount(4, 1) + cardAspectCount);
    final cardAspects =
        sd.aspects.where((a) => a.source == AspectSource.dungeonCard).toList();
    expect(cardAspects.length, cardAspectCount);
    for (final a in cardAspects) {
      expect(a.text, isNotEmpty);
      expect(a.dungeonCard, isNotNull);
    }
    expect(sd.aspects.first.text, 'Dragon');
    expect(sd.aspects.first.fromTarotCard, isTrue);
  });

  test('je Raum bis zu 3 Features mit Karte + verschiedenem Aspekt', () {
    const card = TarotCardRef(
      value: 3,
      name: 'Sphinx',
      themes: ['Cunning', 'Strength', 'Guardianship', 'Versatility'],
    );
    final skeleton = buildSubDungeonSkeleton(
      card,
      size: 4,
      difficulty: Difficulty.risky,
    );
    final sd = prefillSubDungeon(
      skeleton,
      catalog: catalog,
      tremorTable: tremorTable,
      random: Random(2),
    );

    for (final room in sd.rooms) {
      expect(room.features.length, lessThanOrEqualTo(maxFeaturesPerRoom));
      for (final f in room.features) {
        expect(f.dungeonCard, isNotNull);
        expect(f.aspect, isNotNull);
        expect(f.aspect, isNotEmpty);
        expect(f.description, isEmpty);
      }
      final aspects = room.features.map((f) => f.aspect).toSet();
      expect(aspects.length, room.features.length);
    }
  });

  test('keine doppelten Dungeonkarten innerhalb eines Unterdungeons', () {
    const card = TarotCardRef(
      value: 10,
      name: 'Lion',
      themes: ['Courage', 'Pride', 'Sun'],
    );
    final skeleton = buildSubDungeonSkeleton(
      card,
      size: 6,
      difficulty: Difficulty.risky,
    );
    final sd = prefillSubDungeon(
      skeleton,
      catalog: catalog,
      tremorTable: tremorTable,
      random: Random(3),
    );

    final cardKeys = <String>{
      for (final a in sd.aspects)
        if (a.dungeonCard != null)
          '${a.dungeonCard!.category.name}-${a.dungeonCard!.index}',
      for (final room in sd.rooms)
        for (final f in room.features)
          if (f.dungeonCard != null)
            '${f.dungeonCard!.category.name}-${f.dungeonCard!.index}',
    };
    expect(
      cardKeys.length,
      cardAspectCount + roomCount(6) * maxFeaturesPerRoom,
    );
  });

  test('Tremors: Anzahl/Züge/Wurf passen zur Turn Clock', () {
    const card = TarotCardRef(value: 4, name: 'Dolphin');
    final skeleton = buildSubDungeonSkeleton(
      card,
      size: 7,
      difficulty: Difficulty.risky,
    );
    final sd = prefillSubDungeon(
      skeleton,
      catalog: catalog,
      tremorTable: tremorTable,
      random: Random(4),
    );

    expect(sd.tremors.length, tremorCount(7));
    expect(sd.tremors.map((t) => t.turn).toList(), tremorTurns(7));
    for (final t in sd.tremors) {
      expect(t.roll, inInclusiveRange(1, 20));
      expect(t.title, isNotEmpty);
      expect(t.description, isNotEmpty);
      expect(t.key, isNotEmpty);
    }
  });

  test('deterministisch bei gleichem Seed', () {
    const card = TarotCardRef(
      value: 30,
      name: 'Wolf',
      themes: ['Pathfinder', 'Freedom', 'Camaraderie', 'Decisiveness'],
    );
    final skeleton = buildSubDungeonSkeleton(
      card,
      size: 5,
      difficulty: Difficulty.dangerous,
    );
    final a = prefillSubDungeon(
      skeleton,
      catalog: catalog,
      tremorTable: tremorTable,
      random: Random(7),
    );
    final b = prefillSubDungeon(
      skeleton,
      catalog: catalog,
      tremorTable: tremorTable,
      random: Random(7),
    );
    expect(b.toJson(), a.toJson());
  });
}