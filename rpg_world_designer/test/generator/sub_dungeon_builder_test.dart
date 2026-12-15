// Tests für das SubDungeon-Skelett (sub_dungeon_builder.dart).

import 'package:flutter_test/flutter_test.dart';
import 'package:rpg_world_designer/generator/sub_dungeon_builder.dart';
import 'package:rpg_world_designer/models/models.dart';
import 'package:rpg_world_designer/rules/dungeon_math.dart';

void main() {
  test('Pools, Turn Clock und Räume folgen den Regeln (G = 4, S = 2)', () {
    const card = TarotCardRef(value: 3, name: 'Sphinx');
    final sd = buildSubDungeonSkeleton(
      card,
      size: 4,
      difficulty: Difficulty.risky,
    );

    expect(sd.size, 4);
    expect(sd.difficulty, Difficulty.risky);
    expect(sd.guideLineCount, 4);
    expect(sd.dungeonPool, const TokenPool(threat: 8, reward: 4));
    expect(sd.heartPool, const TokenPool(threat: 4, reward: 2));
    expect(sd.turnClock.totalTurns, roomCount(4));
    expect(sd.turnClock.tremorTurns, tremorTurns(4));
    expect(sd.rooms.length, roomCount(4));
    expect(sd.heartRoom?.isHeart, isTrue);
  });

  test('Aspekt-Anzahl = 4 + ⌊G/6⌋; erster Aspekt aus Tarotkarte', () {
    const card = TarotCardRef(value: 62, name: 'Dragon');
    final sd = buildSubDungeonSkeleton(
      card,
      size: 6,
      difficulty: Difficulty.risky,
    );

    expect(sd.aspects.length, aspectCount(6));
    expect(sd.aspects.first.fromTarotCard, isTrue);
    expect(sd.aspects.first.text, 'Dragon');
    expect(sd.aspects.skip(1).every((a) => a.text.isEmpty), isTrue);
  });

  test('Grundaspekte aus den Karten-Themen (mehr Themen als Regelwert)', () {
    const card = TarotCardRef(
      value: 4,
      name: 'Dolphin',
      themes: ['Intelligence', 'Family', 'Community', 'Compassion', 'Journey'],
    );
    final sd = buildSubDungeonSkeleton(
      card,
      size: 4,
      difficulty: Difficulty.risky,
    );

    expect(sd.aspects.length, totalAspectCount(4, 5));
    expect(sd.aspects.map((a) => a.text).toList(), [
      'Intelligence',
      'Family',
      'Community',
      'Compassion',
      'Journey',
    ]);
    expect(sd.aspects.every((a) => a.fromTarotCard), isTrue);
  });

  test('Themen + offene Platzhalter bis zur Regelzahl', () {
    const card = TarotCardRef(
      value: 3,
      name: 'Sphinx',
      themes: ['Cunning', 'Strength', 'Guardianship', 'Versatility'],
    );
    final sd = buildSubDungeonSkeleton(
      card,
      size: 12,
      difficulty: Difficulty.risky,
    );

    expect(sd.aspects.length, totalAspectCount(12, 4));
    expect(sd.aspects.take(4).map((a) => a.text).toList(), [
      'Cunning',
      'Strength',
      'Guardianship',
      'Versatility',
    ]);
    expect(sd.aspects.take(4).every((a) => a.fromTarotCard), isTrue);
    expect(sd.aspects.skip(4).every((a) => a.text.isEmpty), isTrue);
  });

  test('Räume sind nummerierte Skelette ohne Features', () {
    const card = TarotCardRef(value: 10, name: 'Lion');
    final sd = buildSubDungeonSkeleton(
      card,
      size: 3,
      difficulty: Difficulty.safe,
    );

    expect(sd.rooms.map((r) => r.label).toList(), [
      'Raum 1',
      'Raum 2',
      'Raum 3',
      'Raum 4',
      'Raum 5',
      'Raum 6',
    ]);
    expect(sd.rooms.every((r) => r.features.isEmpty), isTrue);
  });
}
