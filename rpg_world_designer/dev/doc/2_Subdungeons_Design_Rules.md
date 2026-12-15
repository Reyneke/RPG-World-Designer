# Regeln zur Erstellung von Unterdungeons

Verbindliche Grundlage für den Dungeon-Generator. Beschreibt, wie aus einer
gezogenen Tarotkarte ein Unterdungeon wird, und hält den Umsetzungsstand fest.

Verwandte Dokumente:
[`dev/plan/0_Grundlagen.md`](../plan/0_Grundlagen.md),
[`dev/doc/0_Dungeon_Basic_Design_Rules.md`](0_Dungeon_Basic_Design_Rules.md),
[`dev/doc/1_Dungeon_Room_Design_Rules.md`](1_Dungeon_Room_Design_Rules.md)

## Abgrenzung

- Ziehung, Ebenen und Verbindungen: siehe `0_Dungeon_Basic_Design_Rules.md`.
- Räume, Aspekte, Tokens, Tremor-/Herz-Turn (Ex Umbra v1.2): siehe
  `1_Dungeon_Room_Design_Rules.md`.
- Dieses Dokument wiederholt keine Regeln, sondern beschreibt die Verkettung
  der Regeln und den Stand der Umsetzung im Generator.

## Definitionen

| Begriff | Definition |
| --- | --- |
| **Unterdungeon** | Ein aus einer Tarotkarte hervorgegangener Dungeon (Code: `SubDungeon`). |
| **Skelett** | Parametrisierte Hülle eines Unterdungeons ohne kreative Inhalte: Aspekte, Token-Pools, Turn Clock, 2G Räume und Herzraum. |
| **Themen** | Influence-Begriffe einer Tarotkarte (Feld `themes` in `assets/data/cards.json`). |

## Erstellung (Verkettung)

1. `MegadungeonGenerator.generate` validiert X (3 ≤ X ≤ 83) und E
   (3 ≤ E ≤ X − ⌊X / 3⌋ + 1).
2. X Karten werden ohne Zurücklegen gezogen und aufsteigend nach Wertigkeit
   sortiert.
3. `planLevels` verteilt die Karten auf E Ebenen (Modell B, siehe
   `0_Dungeon_Basic_Design_Rules.md`).
4. Je Karte erzeugt `buildSubDungeonSkeleton` das Skelett:
   - Grundaspekte = Themen der Tarotkarte (Fallback: Kartenname), aufgefüllt
     mit Platzhaltern bis max(4 + ⌊G / 6⌋, Themenanzahl),
   - G Guide Lines, 2G Räume („Raum 1“ … „Raum 2G“) und ein Herzraum („Herz“),
   - Dungeonpool: G × S Gefahren- und ⌈G × S / 2⌉ Schatztokens,
   - Herzpool: 2 + S Gefahren- und ⌈(2 + S) / 2⌉ Schatztokens,
   - Turn Clock: 2G Züge mit Tremorlinien nach `tremorTurns(G)`.
5. `prefillSubDungeon` ergänzt deterministische Vorschläge (gleicher Seed):
   - 3 zusätzliche Aspekte aus Ex-Umbra-Dungeonkarten (`source` = `dungeonCard`),
   - je Raum bis zu 3 Features (Dungeonkarte + verschiedener Aspekt),
   - die Herz-Zuweisung: je nicht-leerem Aspekt eine zufällige Dungeonkarte
     (`HeartAssignment`) + je Zuweisung ein Herz-Feature (Entwurf),
   - je Tremorlinie ein W20-gewürfeltes Tremor-Ereignis (Titel + Anweisung).
   `prefillHeartTurn` würfelt die Herz-Zuweisung für die aktuellen Aspekte neu.
6. `computeEdges` erzeugt die Verbindungen gemäß
   `0_Dungeon_Basic_Design_Rules.md`.

## Aktueller Stand

> ✅ **Stand (15.12.2026):** Das Unterdungeon-Skelett und die Vorbefüllung
> (Karten-Aspekte, Raum-Features, Herz-Zuweisung, Tremor-Würfe) sind umgesetzt.
> Offen bleiben der interaktive Entdeckungszug (Architektur zeichnen,
> Tremor-/Herz-Turn anwenden) und der Tokenfluss; die Modelle sind vorhanden.

| Bereich | Stand | Ort |
| --- | --- | --- |
| Ziehung, Ebenen, Verbindungen | umgesetzt | `lib/generator/megadungeon_generator.dart`, `level_assigner.dart`, `lib/rules/connection_rules.dart` |
| Unterdungeon-Skelett | umgesetzt | `lib/generator/sub_dungeon_builder.dart` |
| Grundaspekte aus `themes` + Platzhalter | umgesetzt | `lib/generator/sub_dungeon_builder.dart`, `lib/models/aspect.dart` |
| Zusatzaspekte aus Dungeonkarten | umgesetzt | `lib/generator/sub_dungeon_prefill.dart`, `lib/models/aspect.dart` |
| Raum-Features (Vorbefüllung) | umgesetzt | `lib/generator/sub_dungeon_prefill.dart`, `lib/models/room.dart`, `feature.dart` |
| Herz-Aspektzuweisung (Vorbefüllung + Neu-Würfeln) | umgesetzt | `lib/generator/sub_dungeon_prefill.dart`, `lib/models/heart_assignment.dart` |
| Tremor-Vorbefüllung (W20 + Tabelle) | umgesetzt | `lib/generator/sub_dungeon_prefill.dart`, `lib/data/tremor_table.dart`, `lib/models/tremor.dart` |
| Tremor-/Herz-Turn-Automatik (interaktiv) | offen (Modelle vorhanden) | `lib/models/tremor.dart`, `turn_clock.dart` |
| Tokenfluss (Gewinn/Ausgabe) | offen | `lib/models/token_pool.dart` |
| Kreative Vorbefüllung | umgesetzt | `lib/generator/creative_prefill.dart` |
| Export Markdown/JSON/PDF | umgesetzt | `lib/export/` |
| Tests | umgesetzt | `test/` |

## Entschieden

1. **Abgrenzung:** Dieses Dokument beschreibt nur die Verkettung und den
   Umsetzungsstand. Verbindliche Regeln stehen ausschließlich in
   `0_Dungeon_Basic_Design_Rules.md` und `1_Dungeon_Room_Design_Rules.md`.
2. **Terminologie:** Prosa „Unterdungeon“, Code `SubDungeon`, Dateiname
   `Subdungeons`.

## Quellen

- Tarotkarten: [`PathFinder2Sided.doc.pdf`](../../assets/pdf/PathFinder2Sided.doc.pdf)
- Ex Umbra Karten: [`ExUmbra_Cards_Info.pdf`](../../assets/pdf/ExUmbra_Cards_Info.pdf)
- Ex Umbra Regeln: [`ExUmbra_Spreads.pdf`](../../assets/pdf/ExUmbra_Spreads.pdf)
- Kartendaten: [`assets/data/cards.json`](../../assets/data/cards.json)
- Tremor-Daten: [`assets/data/tremor_table.json`](../../assets/data/tremor_table.json),
  `lib/data/tremor_table.dart`
- Umsetzung: `lib/generator/`, `lib/rules/`, `lib/models/`, `lib/export/`
