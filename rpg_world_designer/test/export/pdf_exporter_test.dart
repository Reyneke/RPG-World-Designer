import 'package:flutter_test/flutter_test.dart';
import 'package:rpg_world_designer/export/pdf_exporter.dart';
import 'package:rpg_world_designer/models/models.dart';

Megadungeon _fixture() => Megadungeon(
      name: 'Testdungeon äöü',
      drawCountX: 3,
      levels: [
        Level(
          index: 1,
          isEntrance: true,
          subDungeons: [
            SubDungeon(
              tarotCard: const TarotCardRef(value: 1, name: 'The Fool'),
              name: 'Uralte Hallen',
              size: 3,
              difficulty: Difficulty.risky,
              guideLineCount: 3,
              dungeonPool: const TokenPool(threat: 2, reward: 3),
              heartPool: const TokenPool(threat: 1, reward: 1),
              turnClock: const TurnClock(totalTurns: 6, tremorTurns: [3]),
              aspects: const [
                Aspect(
                  text: 'Flüsternde Schatten',
                  source: AspectSource.tarotCard,
                ),
              ],
              rooms: const [
                Room(label: 'Raum 1', architecture: 'Verwinkelter Gang'),
                Room(
                  label: 'Raum 2',
                  isHeart: true,
                  features: [
                    Feature(
                      description: 'Ein Altar',
                      kind: FeatureKind.building,
                      dungeonCard: DungeonCardRef(
                        category: DungeonCardCategory.architecture,
                        index: 1,
                        name: 'Fallen Chapel',
                      ),
                      aspect: 'Unheimlich',
                    ),
                  ],
                ),
              ],
              heartRoom: const Room(label: 'Raum 2', isHeart: true),
            ),
          ],
        ),
      ],
      connections: const [
        Connection(fromValue: 1, toValue: 2, rule: ConnectionRule.sameLevel),
      ],
    );

void main() {
  test('PDF-Export liefert gültige Bytes (inkl. Umlauten)', () async {
    final bytes = await const PdfExporter().export(_fixture(), seed: 42);
    expect(bytes, isNotEmpty);
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
  });
}
