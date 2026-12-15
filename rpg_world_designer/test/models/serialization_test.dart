// Tests für Serialisierung und Markdown-Export des Datenmodells.

import 'package:flutter_test/flutter_test.dart';
import 'package:rpg_world_designer/export/markdown_exporter.dart';
import 'package:rpg_world_designer/models/models.dart';

Megadungeon buildSample() {
  const sphinx = TarotCardRef(
    value: 3,
    name: 'Sphinx',
    themes: ['Cunning', 'Strength', 'Guardianship', 'Versatility'],
  );
  const dolphin = TarotCardRef(
    value: 4,
    name: 'Dolphin',
    themes: ['Intelligence', 'Family', 'Community', 'Compassion', 'Journey'],
  );
  const wolf = TarotCardRef(
    value: 30,
    name: 'Wolf',
    themes: ['Pathfinder', 'Freedom', 'Camaraderie', 'Decisiveness'],
  );

  return const Megadungeon(
    name: 'Die Verlorenen Katakomben',
    drawCountX: 3,
    drawnCards: [sphinx, dolphin, wolf],
    levels: [
      Level(
        index: 1,
        isEntrance: true,
        subDungeons: [
          SubDungeon(
            tarotCard: sphinx,
            name: 'Sphinxhöhle',
            size: 4,
            difficulty: Difficulty.risky,
            aspects: [
              Aspect(text: 'Sandstürme', source: AspectSource.tarotCard),
              Aspect(text: 'Skorpione'),
            ],
            guideLineCount: 4,
            dungeonPool: TokenPool(threat: 8, reward: 4),
            heartPool: TokenPool(threat: 4, reward: 2),
            turnClock: TurnClock(totalTurns: 8, tremorTurns: [4]),
            rooms: [
              Room(label: 'Eingangshalle', architecture: 'hoher Sandboden'),
              Room(
                label: 'Herz',
                isHeart: true,
                features: [
                  Feature(
                    description: 'eingestürzte Säulenreihe',
                    kind: FeatureKind.building,
                    dungeonCard: DungeonCardRef(
                      category: DungeonCardCategory.architecture,
                      index: 11,
                      name: 'Columns & Arches',
                    ),
                    aspect: 'Sandstürme',
                  ),
                ],
              ),
            ],
            heartRoom: Room(label: 'Herz', isHeart: true),
            tremors: [
              TremorEvent(
                turn: 4,
                roll: 12,
                description: 'Verstärkte Bedrohung',
              ),
            ],
            rumor: 'Hier lebt eine alte Sphinx.',
          ),
        ],
      ),
      Level(index: 2, subDungeons: [SubDungeon(tarotCard: dolphin)]),
      Level(
        index: 3,
        isDeepest: true,
        subDungeons: [SubDungeon(tarotCard: wolf)],
      ),
    ],
    connections: [
      Connection(fromValue: 3, toValue: 4, rule: ConnectionRule.valueChain),
      Connection(fromValue: 4, toValue: 30, rule: ConnectionRule.valueChain),
    ],
  );
}

void main() {
  test('JSON-Roundtrip (toJson/fromJson) erhält den Megadungeon', () {
    final json = buildSample().toJson();
    final restored = Megadungeon.fromJson(json);
    expect(restored.toJson(), json);
  });

  test('JSON-String-Roundtrip (toJsonString/fromJsonString)', () {
    final dungeon = buildSample();
    final restored = Megadungeon.fromJsonString(dungeon.toJsonString());
    expect(restored.toJson(), dungeon.toJson());
  });

  test('TarotCardRef serialisiert die Themes', () {
    final restored = Megadungeon.fromJson(buildSample().toJson());
    expect(restored.drawnCards.map((c) => c.themes).toList(), [
      ['Cunning', 'Strength', 'Guardianship', 'Versatility'],
      ['Intelligence', 'Family', 'Community', 'Compassion', 'Journey'],
      ['Pathfinder', 'Freedom', 'Camaraderie', 'Decisiveness'],
    ]);
  });

  test('Markdown-Export enthält die wichtigsten Abschnitte', () {
    final md = const MarkdownExporter().export(buildSample());
    expect(md, contains('# Die Verlorenen Katakomben'));
    expect(md, contains('## Ebenen'));
    expect(md, contains('## Verbindungen'));
    expect(md, contains('## Unterdungeons und Räume'));
    expect(md, contains('Sphinxhöhle'));
    expect(md, contains('Columns & Arches'));
    expect(md, contains('Sandstürme'));
  });

  test('Aspect.fromJson unterstützt Legacy-Format (fromTarotCard)', () {
    final aspect = Aspect.fromJson(
      const {'text': 'Eis', 'fromTarotCard': true},
    );
    expect(aspect.fromTarotCard, isTrue);
    expect(aspect.source, AspectSource.tarotCard);
    expect(aspect.dungeonCard, isNull);
  });

  test('HeartAssignment serialisiert/deserialisiert', () {
    final assignment = HeartAssignment(
      aspect: 'Eis',
      dungeonCard: const DungeonCardRef(
        category: DungeonCardCategory.nature,
        index: 4,
        name: 'Fire & Heat',
      ),
    );
    final restored = HeartAssignment.fromJson(assignment.toJson());
    expect(restored.toJson(), assignment.toJson());
    expect(restored.aspect, 'Eis');
    expect(restored.dungeonCard.name, 'Fire & Heat');
  });
}
