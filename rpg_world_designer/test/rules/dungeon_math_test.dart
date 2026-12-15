// Tests für die reinen Regel-Formeln (dungeon_math.dart).

import 'package:flutter_test/flutter_test.dart';
import 'package:rpg_world_designer/rules/dungeon_math.dart';

void main() {
  group('Ebenen-Regeln (0_Dungeon_Basic_Design_Rules.md)', () {
    test('Eingangskarten, Nebeneingänge, maximale Ebenen für X = 3, 6, 83', () {
      expect(entranceCardCount(3), 1);
      expect(secondaryEntranceCount(3), 0);
      expect(maxLevelCount(3), 3);

      expect(entranceCardCount(6), 2);
      expect(secondaryEntranceCount(6), 1);
      expect(maxLevelCount(6), 5);

      expect(entranceCardCount(83), 27);
      expect(secondaryEntranceCount(83), 26);
      expect(maxLevelCount(83), 57);
    });
  });

  group('Raum-Parameter (1_Dungeon_Room_Design_Rules.md)', () {
    test('Raum-/Tremor-/Aspekt-Anzahl', () {
      expect(roomCount(4), 8);
      expect(tremorCount(4), 1);
      expect(aspectCount(4), 4);

      expect(roomCount(2), 4);
      expect(tremorCount(2), 1);
      expect(aspectCount(2), 4);

      expect(roomCount(6), 12);
      expect(tremorCount(6), 2);
      expect(aspectCount(6), 5);

      expect(roomCount(12), 24);
      expect(tremorCount(12), 3);
      expect(aspectCount(12), 6);
    });

    test('Aspektanzahl inkl. Grundaspekte (totalAspectCount)', () {
      // Minimum greift, wenn die Karte wenige Themen hat.
      expect(totalAspectCount(4, 3), 4);
      expect(totalAspectCount(12, 4), 6);
      // Themenanzahl greift, wenn die Karte mehr Themen liefert.
      expect(totalAspectCount(4, 5), 5);
      expect(totalAspectCount(6, 6), 6);
      expect(totalAspectCount(2, 6), 6);
    });

    test('Token-Pools gemäß Beispieltabelle', () {
      // G=4, S=2
      expect(dungeonThreatTokens(4, 2), 8);
      expect(dungeonRewardTokens(4, 2), 4);
      expect(heartThreatTokens(2), 4);
      expect(heartRewardTokens(2), 2);

      // G=2, S=1
      expect(dungeonThreatTokens(2, 1), 2);
      expect(dungeonRewardTokens(2, 1), 1);
      expect(heartThreatTokens(1), 3);
      expect(heartRewardTokens(1), 2);

      // G=6, S=2
      expect(dungeonThreatTokens(6, 2), 12);
      expect(dungeonRewardTokens(6, 2), 6);

      // G=12, S=4
      expect(dungeonThreatTokens(12, 4), 48);
      expect(dungeonRewardTokens(12, 4), 24);
      expect(heartThreatTokens(4), 6);
      expect(heartRewardTokens(4), 3);
    });

    test('Tremor-Züge (G = 7 → 5, 10)', () {
      expect(tremorTurns(7), [5, 10]);
      expect(tremorTurns(4), [4]);
      expect(tremorTurns(6), [4, 8]);
    });

    test('Zusatzaspekte und Features je Raum (Konstanten)', () {
      expect(cardAspectCount, 3);
      expect(maxFeaturesPerRoom, 3);
    });
  });
}
