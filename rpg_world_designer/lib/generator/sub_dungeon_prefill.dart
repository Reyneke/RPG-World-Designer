// Vorbefüllt ein SubDungeon-Skelett mit kreativen Vorschlägen.

import 'dart:math' as math;

import '../data/card_catalog.dart';
import '../data/tremor_table.dart';
import '../models/models.dart';
import '../rules/dungeon_math.dart';

/// Füllt ein [SubDungeon]-Skelett mit deterministischen Vorschlägen:
/// - [cardAspectCount] zusätzliche Aspekte aus gezogenen Ex-Umbra-Karten,
/// - je Raum bis zu [maxFeaturesPerRoom] Features (Dungeonkarte + Aspekt),
/// - die Herz-Zuweisung (je nicht-leerem Aspekt eine zufällige Karte) und
/// - die Tremor-Ereignisse (W20, seed-deterministisch gewürfelt).
///
/// Das Dungeondeck wird je Unterdungeon frisch gemischt und ohne Zurücklegen
/// gezogen; bei Bedarf (G = 12) wird für die Herz-Zuweisung neu gemischt.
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

  // 3. Herz-Zuweisung (Entwurf): je nicht-leerem Aspekt eine zufällige Karte.
  final heartAssignments = _assignHeartCards(
    selectable,
    deck,
    nextCard,
    catalog,
    random,
  );
  final heartRoom = _heartRoomFrom(skeleton.heartRoom, heartAssignments);

  // 4. Tremor-Ereignisse: W20 je Tremorlinie würfeln.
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
    heartRoom: heartRoom,
    heartAssignments: heartAssignments,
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

/// Würfelt die Herz-Zuweisung für die aktuellen (nicht-leeren) Aspekte neu.
///
/// Nützlich, wenn Tremors Aspekte geändert/ergänzt haben: Die Zuordnung wird
/// aus dem aktuellen [SubDungeon] neu erzeugt und ersetzt die bisherige
/// Herz-Zuweisung sowie die Herz-Features. Bereits im Unterdungeon verwendete
/// Dungeonkarten (Aspekte + Raum-Features) werden nicht erneut gezogen, sofern
/// das Deck das zulässt. Die Eingabe wird nicht verändert.
SubDungeon prefillHeartTurn(
  SubDungeon subDungeon, {
  required CardCatalog catalog,
  required math.Random random,
}) {
  final aspects = subDungeon.aspects.where((a) => a.text.isNotEmpty).toList();

  final used = <String>{
    for (final a in subDungeon.aspects)
      if (a.dungeonCard != null) _cardKey(a.dungeonCard!),
    for (final room in subDungeon.rooms)
      for (final f in room.features)
        if (f.dungeonCard != null) _cardKey(f.dungeonCard!),
  };
  final pool =
      catalog.dungeon.where((e) => !used.contains(_entryKey(e))).toList()
        ..shuffle(random);

  final heartAssignments = _assignHeartCards(aspects, pool, 0, catalog, random);
  final heartRoom = _heartRoomFrom(subDungeon.heartRoom, heartAssignments);

  return SubDungeon(
    tarotCard: subDungeon.tarotCard,
    name: subDungeon.name,
    size: subDungeon.size,
    difficulty: subDungeon.difficulty,
    aspects: subDungeon.aspects,
    guideLineCount: subDungeon.guideLineCount,
    dungeonPool: subDungeon.dungeonPool,
    heartPool: subDungeon.heartPool,
    turnClock: subDungeon.turnClock,
    rooms: subDungeon.rooms,
    heartRoom: heartRoom,
    heartAssignments: heartAssignments,
    tremors: subDungeon.tremors,
    rumor: subDungeon.rumor,
  );
}

/// Zieht für jeden Aspekt eine Karte aus [pool] (ab Index [start], ohne
/// Zurücklegen). Ist der Pool erschöpft, wird das volle Deck aus [catalog] neu
/// gemischt und weitergezogen (deterministisch; Duplikate möglich).
List<HeartAssignment> _assignHeartCards(
  List<Aspect> aspects,
  List<DungeonCardEntry> pool,
  int start,
  CardCatalog catalog,
  math.Random random,
) {
  final result = <HeartAssignment>[];
  var available = pool;
  var i = start;
  for (final aspect in aspects) {
    if (i >= available.length) {
      available = catalog.dungeon.toList()..shuffle(random);
      i = 0;
    }
    result.add(HeartAssignment(
      aspect: aspect.text,
      dungeonCard: _cardRef(available[i++]),
    ));
  }
  return result;
}

Room? _heartRoomFrom(Room? heartRoom, List<HeartAssignment> assignments) {
  if (heartRoom == null && assignments.isEmpty) return null;
  return Room(
    label: heartRoom?.label ?? 'Herz',
    architecture: heartRoom?.architecture ?? '',
    isHeart: true,
    features: [for (final a in assignments) _heartFeature(a)],
  );
}

Feature _heartFeature(HeartAssignment a) => Feature(
      description: '',
      kind: FeatureKind.other,
      dungeonCard: a.dungeonCard,
      aspect: a.aspect,
    );

String _entryKey(DungeonCardEntry e) => '${e.category.value}-${e.index}';

String _cardKey(DungeonCardRef r) => '${r.category.value}-${r.index}';
