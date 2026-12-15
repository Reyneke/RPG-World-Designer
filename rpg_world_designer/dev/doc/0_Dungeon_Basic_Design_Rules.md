# Regeln für das grundlegende Design des Dungeons

Verbindliche Grundlage für den Dungeon-Generator.
Verwandte Dokumente: [`dev/plan/0_Grundlagen.md`](../plan/0_Grundlagen.md),
[`dev/doc/1_Dungeon_Room_Design_Rules.md`](1_Dungeon_Room_Design_Rules.md),
[`dev/doc/2_Subdungeons_Design_Rules.md`](2_Subdungeons_Design_Rules.md)

## Quelle der Tarotkarten

- Kartenpool: [`PathFinder2Sided.doc.pdf`](../../assets/pdf/PathFinder2Sided.doc.pdf)
- Der Pool enthält **83** Karten. Jede Karte hat eine eindeutige **Wertigkeit**
  von 1 (niedrigste) bis 83 (höchste).

> ✅ **Verifiziert (13.12.2026):** Die PDF umfasst 16 Seiten in einem
> 2-up-Booklet-Layout (mehrere Karten pro Seite). Die Textextraktion ergibt
> **genau 83 Karten** mit den Wertigkeiten **1–83**, jede genau einmal
> (keine Lücken, keine Doppelungen), bei 83 eindeutigen Tiernamen
> (Wertigkeit 1 = „Walrus/Seal“ … 83 = „Sabertooth Cat“).

## Definitionen

| Begriff | Definition |
| --- | --- |
| **Karte** | Tarotkarte aus dem Pool. Sie liefert ihre Influence-Themen und bildet ein Unterdungeon. |
| **Themen** | Influence-Begriffe einer Karte (3–6). Bilden die Grundaspekte des zugehörigen Unterdungeons. |
| **Wertigkeit** | Eindeutige Rangzahl einer Karte (1–83). Ersetzt den Begriff „Nummer“. |
| **Pool** | Alle Karten des Decks. Es wird ohne Zurücklegen gezogen. |
| **Ziehung (X)** | Anzahl der vom Nutzer ausgewählten Karten. |
| **Ebenenanzahl (E)** | Vom Nutzer gewählte Anzahl der Ebenen (3 ≤ E ≤ X − ⌊X / 3⌋ + 1). |
| **Ebene** | Menge von Karten mit gleicher Tiefe. Ebene 1 ist die Eingangsebene. |
| **Eingangsebene** | Ebene 1. Enthält den Haupteingang und ggf. die Nebeneingänge. |
| **Tiefste Ebene** | Unterste Ebene. Enthält die Karte mit der höchsten Wertigkeit. |
| **Nebeneingang** | Zusätzlicher Zugang zum Dungeon auf der Eingangsebene. |
| **Verbindung** | Gang zwischen zwei Karten. |

## Parameter

| Parameter | Wert | Regel |
| --- | --- | --- |
| Minimale Kartenanzahl | 3 | kleinster zulässiger Wert für X |
| Maximale Kartenanzahl | 83 | größter zulässiger Wert für X (Poolgröße) |
| Minimale Ebenenanzahl | 3 | kleinster zulässiger Wert für E |
| Anzahl Eingangskarten | ⌊X / 3⌋ | unteres Drittel der Ziehung, abgerundet |
| Anzahl Nebeneingänge | ⌊X / 3⌋ − 1 | alle Eingangskarten außer dem Haupteingang (min. 0) |
| Maximale Ebenenanzahl | X − ⌊X / 3⌋ + 1 | Modell A: je Karte eine Ebene |
| Ebenenanzahl (E) | 3 ≤ E ≤ X − ⌊X / 3⌋ + 1 | vom Nutzer gewählt |

## Erschaffung

1. Der Nutzer wählt X und E in einem Eingabebildschirm. Gültig sind 3 ≤ X ≤ 83
   und 3 ≤ E ≤ X − ⌊X / 3⌋ + 1.
2. Es werden X Karten zufällig und ohne Zurücklegen aus dem Pool gezogen.
3. Die gezogenen Karten werden aufsteigend nach Wertigkeit sortiert.
4. Die Karte mit der niedrigsten Wertigkeit ist der **Haupteingang** (Ebene 1).
5. Die unteren ⌊X / 3⌋ Karten bilden die Eingangsebene. Alle darin außer dem
   Haupteingang sind **Nebeneingänge**. Bei X = 3 gibt es keine Nebeneingänge.
6. Die Karte mit der höchsten Wertigkeit bildet die **tiefste Ebene**.
7. Die übrigen Karten werden zufällig auf die E − 2 Ebenen zwischen Eingangs-
   und tiefster Ebene verteilt; jede dieser Ebenen erhält mindestens eine Karte
   (Modell B: Ebenenanzahl E wählbar). Bei E = X − ⌊X / 3⌋ + 1 erhält jede
   Zwischenebene genau eine Karte (Modell A als Randfall).
8. Die Verbindungen werden nach den festen Regeln im Abschnitt „Verbindungen“
   automatisch erzeugt; der Nutzer wählt nichts aus.

## Ebenen

- Es gibt immer mindestens drei Ebenen; das folgt aus X ≥ 3.
- Ebene 1 ist die Eingangsebene mit ⌊X / 3⌋ Karten (Haupteingang und
  Nebeneingänge).
- Die letzte Ebene ist die tiefste Ebene mit der Karte höchster Wertigkeit.
- Die Ebenen dazwischen enthalten mindestens eine, in der Regel mehrere der
  übrigen Karten in zufälliger Reihenfolge.
- Anzahl Ebenen = E (3 ≤ E ≤ X − ⌊X / 3⌋ + 1).

### Beispiel

| X | E (gewählt) | Eingangsebene | Nebeneingänge | Zwischenebenen | Ebenen gesamt |
| --- | --- | --- | --- | --- | --- |
| 3 | 3 | 1 Karte | 0 | 1 (1 Karte) | 3 |
| 6 | 4 | 2 Karten | 1 | 2 (3 Karten, je ≥ 1) | 4 |
| 83 | 10 | 27 Karten | 26 | 8 (55 Karten, je ≥ 1) | 10 |
| 83 | 57 (Max.) | 27 Karten | 26 | 55 (je 1 Karte) | 57 |

## Verbindungen

Seien `a`, `b` gezogene Karten und `w(k)` ihre Wertigkeit. Zwei Karten sind
verbunden, wenn mindestens eine Regel zutrifft:

1. **Gleiche Ebene:** `a` und `b` liegen auf derselben Ebene
   (vollständiger Graph je Ebene).
2. **Wertigkeitskette:** `w(a)` und `w(b)` folgen in der sortierten Ziehung
   direkt aufeinander.
3. **Teilbarkeit (nur benachbarte Ebenen):** `a` und `b` liegen auf benachbarten
   Ebenen (`|Ebene(a) − Ebene(b)| = 1`) und die kleinere Wertigkeit teilt die
   größere ganzzahlig
   (`max(w(a), w(b)) % min(w(a), w(b)) == 0`). Wertigkeit 1 ist als Divisor
   ausgeschlossen.

Die Verbindungen gelten automatisch und sind fest (keine Nutzerauswahl; siehe
Entschieden).

### Hinweise

- Regel 1 verbindet je nach E bis zu 27 Karten (Eingangsebene) bzw. 55 Karten
  (Ebene 2 bei X = 83 und E = 3) → bis zu 351 bzw. 1.485 Gänge auf einer Ebene.
- Regel 3 wirkt nur zwischen benachbarten Ebenen; Fernkanten (Abkürzungen über
  mehrere Ebenen) entstehen nicht.
- Wertigkeit 1 ist als Divisor ausgeschlossen und wird dadurch kein Knotenpunkt
  aller Karten.
- Das ursprüngliche Beispiel „2 zu 3 **und 4**“ beschreibt eine Verbindung zur
  übernächsten Karte und passt nicht zu „folgt“ → siehe Entschieden.

## Entschieden

1. **Verbindungsregel 2 (Kette):** Nur direkte Nachbarn in der sortierten
   Ziehung.
2. **Teilbarkeit:** Nur zwischen benachbarten Ebenen; Wertigkeit 1 als Divisor
   ausgeschlossen.
3. **Automatisch vs. gewählt:** Die Verbindungsregeln sind fix; keine
   Nutzerauswahl.
4. **Ziehen:** Ohne Zurücklegen; jede Karte höchstens einmal.
5. **Ausgabeformat:** Markdown (lesbarer Export), PDF (druckfertig) und JSON
   (Speicher-/Projektformat); Sortierung nach Ebenen gemäß
   [`dev/plan/0_Grundlagen.md`](../plan/0_Grundlagen.md).
6. **Ebenen-Modell (Modell B):** Die Ebenenanzahl E wird vom Nutzer gewählt
   (3 ≤ E ≤ X − ⌊X / 3⌋ + 1); Ebene 1 bündelt ⌊X / 3⌋ Karten, die tiefste
   Ebene enthält genau die Karte mit der höchsten Wertigkeit, und die übrigen
   Karten werden zufällig auf die E − 2 Zwischenebenen verteilt (jede
   mindestens 1). Modell A (je Karte eine Ebene) bleibt der Randfall E = Max.
7. **Themen im JSON:** Jede Tarotkarte speichert ihre Influence-Themen in
   `assets/data/cards.json` als Feld `themes` (Reihenfolge wie in der PDF).
   Sie bilden die Grundaspekte des zugehörigen Unterdungeons.
