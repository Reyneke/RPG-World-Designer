// Kreative Vorbefüllung der Eingabemaske.

import 'dart:math';

import '../data/card_catalog.dart';
import '../models/enums.dart';
import '../rules/dungeon_math.dart';
import 'generator_config.dart';

/// Ergebnis der kreativen Vorbefüllung (alle Formularfelder).
class CreativePrefill {
  const CreativePrefill({
    required this.name,
    required this.drawCountX,
    required this.levelCount,
    required this.sizeMode,
    required this.fixedSize,
    required this.difficulty,
    required this.seed,
  });

  final String name;
  final int drawCountX;
  final int levelCount;
  final SizeMode sizeMode;
  final int fixedSize;
  final Difficulty difficulty;
  final int seed;
}

/// Erzeugt ansprechende, zufällige Vorschläge für die Eingabemaske.
class CreativePrefillGenerator {
  const CreativePrefillGenerator();

  static const List<String> _adjectives = [
    'Flüsternde',
    'Uralte',
    'Versunkene',
    'Vergessene',
    'Blutige',
    'Eiserne',
    'Kristallene',
    'Brennende',
    'Schattenhafte',
    'Stille',
    'Ewige',
    'Gefallene',
  ];

  static const List<String> _nouns = [
    'Katakomben',
    'Hallen',
    'Tiefen',
    'Kavernen',
    'Gewölbe',
    'Ruinen',
    'Krypten',
    'Labyrinthe',
    'Schluchten',
    'Verliese',
    'Zitadellen',
  ];

  static const List<String> _places = [
    'Ashenfall',
    'Morgenröte',
    'Dornwald',
    'Schattenmoor',
    'Silberberg',
    'Nachtsee',
    'Aschenweite',
    'Grauenfurt',
  ];

  CreativePrefill generate({
    Random? random,
    int maxDrawCount = CardCatalog.tarotCardCount,
  }) {
    final rng = random ?? Random();
    final maxX = maxDrawCount < 3 ? 3 : maxDrawCount;
    final upperX = min(maxX, 15);
    final drawCountX = 3 + rng.nextInt(upperX - 2);
    final maxLevels = maxLevelCount(drawCountX);
    return CreativePrefill(
      name: _buildName(rng),
      drawCountX: drawCountX,
      levelCount: 3 + rng.nextInt(maxLevels - 2),
      sizeMode: SizeMode.values[rng.nextInt(SizeMode.values.length)],
      fixedSize: 2 + rng.nextInt(11),
      difficulty: Difficulty.values[rng.nextInt(Difficulty.values.length)],
      seed: rng.nextInt(1 << 31),
    );
  }

  String _buildName(Random rng) {
    final adjective = _adjectives[rng.nextInt(_adjectives.length)];
    final noun = _nouns[rng.nextInt(_nouns.length)];
    final place = _places[rng.nextInt(_places.length)];
    return rng.nextBool() ? '$adjective $noun' : '$noun von $place';
  }
}
