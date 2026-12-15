// Tremor-Tabelle (W20) aus `assets/data/tremor_table.json`.

import 'dart:convert';

/// Ein Eintrag der Tremor-Tabelle (Ergebnis 1–20).
class TremorTableEntry {
  const TremorTableEntry({
    required this.roll,
    required this.key,
    required this.name,
    required this.nameDe,
    required this.instruction,
    required this.instructionDe,
  });

  /// W20-Ergebnis (1–20).
  final int roll;

  /// Stabiler Schlüssel (z. B. `defeated`).
  final String key;

  /// Englischer Originaltitel.
  final String name;

  /// Deutscher Titel.
  final String nameDe;

  /// Englische Original-Anweisung.
  final String instruction;

  /// Deutsche Anweisung.
  final String instructionDe;

  factory TremorTableEntry.fromJson(Map<String, dynamic> json) =>
      TremorTableEntry(
        roll: json['roll'] as int,
        key: json['key'] as String,
        name: json['name'] as String,
        nameDe: json['nameDe'] as String,
        instruction: json['instruction'] as String,
        instructionDe: json['instructionDe'] as String,
      );
}

/// Die vollständige Tremor-Tabelle (20 Einträge, W20 1–20).
class TremorTable {
  const TremorTable({required this.entries});

  /// Anzahl der Einträge (W20-Seiten 1–20).
  static const int entryCount = 20;

  /// Einträge der Tabelle.
  final List<TremorTableEntry> entries;

  /// Liefert den Eintrag zu einem W20-Ergebnis [roll].
  TremorTableEntry entryForRoll(int roll) => entries.firstWhere(
        (e) => e.roll == roll,
        orElse: () => throw ArgumentError.value(
            roll, 'roll', 'Kein Tremor-Eintrag für Wurf $roll'),
      );

  /// Parst die Tabelle aus einem JSON-String.
  static TremorTable fromJsonString(String source) {
    final json = jsonDecode(source) as Map<String, dynamic>;
    final entries = (json['entries'] as List)
        .map((e) => TremorTableEntry.fromJson(e as Map<String, dynamic>))
        .toList();
    return TremorTable(entries: entries);
  }

  /// Prüft die Integrität der Tabelle und wirft bei Verstößen eine
  /// [StateError].
  void validate() {
    if (entries.length != entryCount) {
      throw StateError(
        'Erwartet $entryCount Tremor-Einträge, gefunden ${entries.length}.',
      );
    }
    final rolls = entries.map((e) => e.roll).toList();
    if (rolls.toSet().length != entryCount) {
      throw StateError('Tremor-Würfe sind nicht eindeutig.');
    }
    if (entries.any((e) => e.roll < 1 || e.roll > entryCount)) {
      throw StateError('Tremor-Wurf außerhalb 1–$entryCount.');
    }
    if (entries.any((e) =>
        e.key.trim().isEmpty ||
        e.nameDe.trim().isEmpty ||
        e.instructionDe.trim().isEmpty)) {
      throw StateError('Tremor-Einträge müssen Schlüssel, Titel und Anweisung '
          'haben.');
    }
  }
}
