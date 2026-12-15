// Orchestriert die Erzeugung eines Megadungeons.

import 'dart:math' as math;

import '../data/card_catalog.dart';
import '../data/tremor_table.dart';
import '../models/models.dart';
import '../rules/connection_rules.dart';
import '../rules/dungeon_math.dart';
import 'generator_config.dart';
import 'level_assigner.dart';
import 'sub_dungeon_builder.dart';
import 'sub_dungeon_prefill.dart';

/// Erzeugt aus dem Kartenkatalog und einer Konfiguration einen vollständigen
/// Megadungeon (Ziehung → Ebenen → Verbindungen → Unterdungeons).
class MegadungeonGenerator {
  MegadungeonGenerator({math.Random? random, DateTime Function()? clock})
    : _randomOverride = random,
      _clock = clock ?? DateTime.now;

  /// Optional injizierter Zufallsgenerator (überschreibt
  /// [MegadungeonConfig.seed]).
  final math.Random? _randomOverride;

  /// Zeitquelle für `createdAt`.
  final DateTime Function() _clock;

  /// Erzeugt den Megadungeon gemäß [config].
  Megadungeon generate(
    CardCatalog catalog,
    MegadungeonConfig config, {
    required TremorTable tremorTable,
  }) {
    final x = config.drawCountX;
    if (x < 3 || x > catalog.tarot.length) {
      throw ArgumentError.value(
        x,
        'drawCountX',
        'Muss zwischen 3 und ${catalog.tarot.length} liegen',
      );
    }
    if (config.sizeMode == SizeMode.fixed &&
        (config.fixedSize < 2 || config.fixedSize > 12)) {
      throw ArgumentError.value(
        config.fixedSize,
        'fixedSize',
        'Dungeongröße G muss 2–12 sein',
      );
    }
    final levelCount = config.levelCount ?? maxLevelCount(x);
    if (levelCount < 3 || levelCount > maxLevelCount(x)) {
      throw ArgumentError.value(
        levelCount,
        'levelCount',
        'Muss zwischen 3 und ${maxLevelCount(x)} liegen',
      );
    }

    final random =
        _randomOverride ??
        (config.seed == null ? math.Random() : math.Random(config.seed!));

    // 1. Ziehung ohne Zurücklegen, aufsteigend nach Wertigkeit sortiert.
    final pool = catalog.tarot.toList()..shuffle(random);
    final drawn = pool.take(x).toList()
      ..sort((a, b) => a.value.compareTo(b.value));
    final sortedDrawn = [
      for (final entry in drawn)
        TarotCardRef(
          value: entry.value,
          name: entry.name,
          themes: entry.themes,
        ),
    ];

    // 2. Ebenen-Zuweisung.
    final plan = planLevels(sortedDrawn, random, levelCount: levelCount);

    // 3. Unterdungeons je Karte.
    final levels = <Level>[];
    for (var i = 0; i < plan.levelCount; i++) {
      final subDungeons = [
        for (final card in plan.cardsPerLevel[i])
          prefillSubDungeon(
            buildSubDungeonSkeleton(
              card,
              size: _nextSize(config, random),
              difficulty: config.difficulty,
            ),
            catalog: catalog,
            tremorTable: tremorTable,
            random: random,
          ),
      ];
      levels.add(
        Level(
          index: i + 1,
          isEntrance: i == 0,
          isDeepest: i == plan.levelCount - 1,
          subDungeons: subDungeons,
        ),
      );
    }

    // 4. Verbindungen.
    final connections = computeEdges(
      sortedDrawn: sortedDrawn,
      levelByValue: plan.levelByValue,
    );

    return Megadungeon(
      name: config.name,
      drawCountX: x,
      drawnCards: sortedDrawn,
      levels: levels,
      connections: connections,
      createdAt: _clock(),
    );
  }

  int _nextSize(MegadungeonConfig config, math.Random random) {
    switch (config.sizeMode) {
      case SizeMode.fixed:
        return config.fixedSize;
      case SizeMode.recommendedRange:
        return 3 + random.nextInt(3); // 3–5
      case SizeMode.fullRange:
        return 2 + random.nextInt(11); // 2–12
    }
  }
}
