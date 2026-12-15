// Kartenkatalog (Tarot + Dungeonkarten) aus `assets/data/cards.json`.

import 'dart:convert';

import '../models/enums.dart';

/// Eine Tarotkarte des Pathfinders-Decks (Wertigkeit + Name + Themen).
class TarotCardEntry {
  const TarotCardEntry({
    required this.value,
    required this.name,
    this.themes = const [],
  });

  /// Eindeutige Wertigkeit der Karte (1–83).
  final int value;

  /// Name/Tier der Karte.
  final String name;

  /// Influence-Themen der Karte (3–6 Begriffe). Bilden die Grundaspekte
  /// des zugehörigen Unterdungeons.
  final List<String> themes;

  factory TarotCardEntry.fromJson(Map<String, dynamic> json) => TarotCardEntry(
    value: json['value'] as int,
    name: json['name'] as String,
    themes: (json['themes'] as List?)?.cast<String>() ?? const [],
  );
}

/// Eine Ex-Umbra-Dungeonkarte (Kategorie + Index + Name).
class DungeonCardEntry {
  const DungeonCardEntry({
    required this.category,
    required this.index,
    required this.name,
  });

  /// Kategorie der Karte (1–4).
  final DungeonCardCategory category;

  /// Index innerhalb der Kategorie (1–20).
  final int index;

  /// Name/Prompt der Karte.
  final String name;

  factory DungeonCardEntry.fromJson(
    DungeonCardCategory category,
    Map<String, dynamic> json,
  ) => DungeonCardEntry(
    category: category,
    index: json['index'] as int,
    name: json['name'] as String,
  );
}

/// Der vollständige Kartenkatalog (Tarot- und Dungeondeck).
class CardCatalog {
  const CardCatalog({required this.tarot, required this.dungeon});

  /// Anzahl der Tarotkarten im vollständigen Deck.
  static const int tarotCardCount = 83;

  /// Anzahl der Dungeonkarten im vollständigen Deck.
  static const int dungeonCardCount = 80;

  /// Tarotkarten, aufsteigend nach Wertigkeit sortiert.
  final List<TarotCardEntry> tarot;

  /// Dungeonkarten (80, 4 Kategorien × 20).
  final List<DungeonCardEntry> dungeon;

  /// Parst den Katalog aus einem JSON-Objekt.
  factory CardCatalog.fromJson(Map<String, dynamic> json) {
    final tarotDeck = json['tarotDeck'] as Map<String, dynamic>;
    final tarot =
        (tarotDeck['cards'] as List)
            .map((e) => TarotCardEntry.fromJson(e as Map<String, dynamic>))
            .toList()
          ..sort((a, b) => a.value.compareTo(b.value));

    final dungeonDeck = json['dungeonDeck'] as Map<String, dynamic>;
    final dungeon = <DungeonCardEntry>[];
    for (final categoryJson
        in (dungeonDeck['categories'] as List).cast<Map<String, dynamic>>()) {
      final category = DungeonCardCategory.fromValue(categoryJson['id'] as int);
      for (final card
          in (categoryJson['cards'] as List).cast<Map<String, dynamic>>()) {
        dungeon.add(DungeonCardEntry.fromJson(category, card));
      }
    }

    return CardCatalog(tarot: tarot, dungeon: dungeon);
  }

  /// Parst den Katalog aus einem JSON-String.
  static CardCatalog fromJsonString(String source) =>
      CardCatalog.fromJson(jsonDecode(source) as Map<String, dynamic>);

  /// Prüft die Integrität des Katalogs und wirft bei Verstößen eine
  /// [StateError].
  void validate() {
    if (tarot.length != tarotCardCount) {
      throw StateError(
        'Erwartet $tarotCardCount Tarotkarten, gefunden ${tarot.length}.',
      );
    }
    if (tarot.map((c) => c.value).toSet().length != tarotCardCount) {
      throw StateError('Tarotkarten-Wertigkeiten sind nicht eindeutig.');
    }
    if (tarot.any((c) => c.value < 1 || c.value > tarotCardCount)) {
      throw StateError('Tarotkarten-Wertigkeit außerhalb 1–$tarotCardCount.');
    }
    if (tarot.any((c) => c.themes.isEmpty)) {
      throw StateError('Jede Tarotkarte muss mindestens ein Thema haben.');
    }
    if (tarot.any((c) => c.themes.any((t) => t.trim().isEmpty))) {
      throw StateError('Tarotkarten-Themen dürfen nicht leer sein.');
    }

    if (dungeon.length != dungeonCardCount) {
      throw StateError(
        'Erwartet $dungeonCardCount Dungeonkarten, gefunden ${dungeon.length}.',
      );
    }
    if (dungeon.map((c) => '${c.category.value}-${c.index}').toSet().length !=
        dungeonCardCount) {
      throw StateError('Dungeonkarten (Kategorie/Index) sind nicht eindeutig.');
    }
    if (dungeon.any((c) => c.index < 1 || c.index > 20)) {
      throw StateError('Dungeonkarten-Index außerhalb 1–20.');
    }
  }
}
