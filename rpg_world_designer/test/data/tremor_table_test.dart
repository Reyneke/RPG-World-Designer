// Tests für die Tremor-Tabelle (assets/data/tremor_table.json).

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rpg_world_designer/data/tremor_table.dart';

void main() {
  late TremorTable table;

  setUpAll(() {
    table = TremorTable.fromJsonString(
      File('assets/data/tremor_table.json').readAsStringSync(),
    );
  });

  test('20 Einträge mit eindeutigen Würfen 1–20', () {
    expect(table.entries.length, TremorTable.entryCount);
    final rolls = table.entries.map((e) => e.roll).toList();
    expect(rolls.toSet().length, TremorTable.entryCount);
    expect(rolls, List<int>.generate(TremorTable.entryCount, (i) => i + 1));
  });

  test('alle Einträge tragen Schlüssel, Titel und Anweisung (de)', () {
    for (final e in table.entries) {
      expect(e.key.trim(), isNotEmpty);
      expect(e.nameDe.trim(), isNotEmpty);
      expect(e.instructionDe.trim(), isNotEmpty);
    }
  });

  test('validate() akzeptiert die echte Tabelle', () {
    expect(() => table.validate(), returnsNormally);
  });

  test('entryForRoll liefert passende Einträge und lehnt Grenzfälle ab', () {
    expect(table.entryForRoll(1).key, 'defeated');
    expect(table.entryForRoll(20).key, 'additional-heart');
    expect(() => table.entryForRoll(0), throwsArgumentError);
    expect(() => table.entryForRoll(21), throwsArgumentError);
  });

  test('validate() lehnt fehlerhafte Tabellen ab', () {
    expect(() => const TremorTable(entries: []).validate(), throwsStateError);
    expect(
      () => TremorTable(
        entries: const [
          TremorTableEntry(
            roll: 1,
            key: 'a',
            name: 'A',
            nameDe: 'A',
            instruction: 'I',
            instructionDe: 'I',
          ),
        ],
      ).validate(),
      throwsStateError,
    );
  });
}