// Vorbefüllt ein SubDungeon-Skelett mit kreativen Vorschlägen.

import 'dart:math' as math;

import '../data/card_catalog.dart';
import '../data/tremor_table.dart';
import '../models/models.dart';
import '../rules/dungeon_math.dart';

/// Füllt ein [SubDungeon]-Skelett mit deterministischen Vorschlägen:
/// - [cardAspectCount] zusätzliche Aspekte aus gezogenen Ex-Umbra-Karten,
/// - je Raum bis zu [maxFeaturesPerRoom] Features (Dungeonkarte + Aspekt) und
/// - die Tremor-Ereignisse (W20, seed-deterministisch gewürfelt).
///
/// Das Dungeondeck wird je Unterdungeon frisch gemischt und ohne Zurücklegen
/// gezogen (maximal `3 + 3×2G` Karten; bei G = 12 also 75 ≤ 80).
SubDungeon prefillSubDungeon(
  SubDungeon skeleton, {
  required CardCatalog catalog,
  required TremorTable tremorTable,
  required math.Random random,
}) {
  final deck = catalog.dungeon.toList()..shuffle(random);

  // 1. Zusätzliche Aspekte aus Dungeonkarten.
  final cardAspects = <Aspect>[
    for (var i = 0; i < cardAspectCount && i < deck.length; i++)
      Aspect(
        text: deck[i].name,
        source: AspectSource.dungeonCard,
        dungeonCard: _cardRef(deck[i]),
      ),
  ];
  final aspects = <Aspect>[...skeleton.aspects, ...cardAspects];

  // Auswahl für Features: nicht-leere Aspekte (Tarot-Themen + Karten-Aspekte).
  final selectable = <Aspect>[
    for (final a in aspects)
      if (a.text.isNotEmpty) a,
  ];

  // 2. Features je Raum (bis zu 3, je verschiedene Aspekte).
  var nextCard = cardAspects.length;
  final rooms = <Room>[];
  for (final room in skeleton.rooms) {
    final features = <Feature>[];
    for (final aspect in _pickDistinct(selectable, maxFeaturesPerRoom, random)) {
      if (nextCard >= deck.length) break;
      features.add(
        Feature(
          description: '',
          kind: FeatureKind.other,
          dungeonCard: _cardRef(deck[nextCard++]),
          aspect: aspect.text,
        ),
      );
    }
    rooms.add(
      Room(
        label: room.label,
        architecture: room.architecture,
        isHeart: room.isHeart,
        features: features,
      ),
    );
  }

  // 3. Tremor-Ereignisse: W20 je Tremorlinie würfeln.
  final tremors = <TremorEvent>[
    for (final turn in skeleton.turnClock.tremorTurns)
      _rollTremor(turn, tremorTable, random),
  ];

  return SubDungeon(
    tarotCard: skeleton.tarotCard,
    name: skeleton.name,
    size: skeleton.size,
    difficulty: skeleton.difficulty,
    aspects: aspects,
    guideLineCount: skeleton.guideLineCount,
    dungeonPool: skeleton.dungeonPool,
    heartPool: skeleton.heartPool,
    turnClock: skeleton.turnClock,
    rooms: rooms,
    heartRoom: skeleton.heartRoom,
    tremors: tremors,
    rumor: skeleton.rumor,
  );
}

DungeonCardRef _cardRef(DungeonCardEntry entry) => DungeonCardRef(
      category: entry.category,
      index: entry.index,
      name: entry.name,
    );

/// Wählt bis zu [count] verschiedene Aspekte aus [pool] aus.
List<Aspect> _pickDistinct(
  List<Aspect> pool,
  int count,
  math.Random random,
) {
  if (pool.isEmpty || count <= 0) return const [];
  final indices = List<int>.generate(pool.length, (i) => i)..shuffle(random);
  final n = count < indices.length ? count : indices.length;
  return [for (var i = 0; i < n; i++) pool[indices[i]]];
}

TremorEvent _rollTremor(int turn, TremorTable table, math.Random random) {
  final roll = 1 + random.nextInt(TremorTable.entryCount);
  final entry = table.entryForRoll(roll);
  return TremorEvent(
    turn: turn,
    roll: roll,
    key: entry.key,
    title: entry.nameDe,
    description: entry.instructionDe,
  );
}
