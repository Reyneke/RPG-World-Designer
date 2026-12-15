import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:rpg_world_designer/generator/creative_prefill.dart';
import 'package:rpg_world_designer/generator/generator_config.dart';
import 'package:rpg_world_designer/models/enums.dart';
import 'package:rpg_world_designer/rules/dungeon_math.dart';

void main() {
  const gen = CreativePrefillGenerator();

  test('deterministisch bei gleichem Random', () {
    final a = gen.generate(random: Random(42));
    final b = gen.generate(random: Random(42));
    expect(a.name, b.name);
    expect(a.drawCountX, b.drawCountX);
    expect(a.levelCount, b.levelCount);
    expect(a.seed, b.seed);
  });

  test('Werte liegen in gültigen Bereichen', () {
    final rng = Random(7);
    for (var i = 0; i < 100; i++) {
      final p = gen.generate(random: rng);
      expect(p.name, isNotEmpty);
      expect(p.name, matches(RegExp(r'^[A-ZÄÖÜ]')));
      expect(p.drawCountX, inInclusiveRange(3, 15));
      expect(p.levelCount, inInclusiveRange(3, maxLevelCount(p.drawCountX)));
      expect(p.fixedSize, inInclusiveRange(2, 12));
      expect(SizeMode.values, contains(p.sizeMode));
      expect(Difficulty.values, contains(p.difficulty));
      expect(p.seed, inInclusiveRange(0, (1 << 31) - 1));
    }
  });

  test('respektiert maxDrawCount', () {
    final p = gen.generate(random: Random(3), maxDrawCount: 5);
    expect(p.drawCountX, inInclusiveRange(3, 5));
  });
}
