# Grundlagen

> Konzeptdokument für ein Tool zum einfachen Erstellen von Megadungeons.
> Verbindliche Regelwerke:
> [`dev/doc/0_Dungeon_Basic_Design_Rules.md`](../doc/0_Dungeon_Basic_Design_Rules.md),
> [`dev/doc/1_Dungeon_Room_Design_Rules.md`](../doc/1_Dungeon_Room_Design_Rules.md),
> [`dev/doc/2_Subdungeons_Design_Rules.md`](../doc/2_Subdungeons_Design_Rules.md).

## Ziel

Ein Tool bereitstellen, mit dem Nutzer einen vollständigen **Megadungeon**
– gegliedert in Ebenen, Unterdungeons und Räume – erstellen und als sortiertes
Textdokument exportieren können.

## Konzept

- Ein **Megadungeon** ist das Gesamtergebnis und besteht aus mehreren **Ebenen**.
- Jede **Ebene** bündelt einen oder mehrere **Unterdungeons** (je eine
  Tarotkarte; siehe `0_Dungeon_Basic_Design_Rules.md`).
- Jeder **Unterdungeon** enthält **Räume**, die nach
  `1_Dungeon_Room_Design_Rules.md` erzeugt werden.

## Begriffe

| Begriff | Bedeutung |
| --- | --- |
| **Megadungeon** | Gesamter Dungeon; das Endergebnis des Tools. |
| **Ebene** | Menge von Unterdungeons gleicher Tiefe (Ebene 1 = Eingangsebene). |
| **Unterdungeon** | Einzelner Dungeon, hervorgegangen aus einer Tarotkarte. |
| **Raum** | Einzelner Raum bzw. Korridor innerhalb eines Unterdungeons. |

> Die verbindlichen Definitionen und Parameter stehen in den verlinkten
> Regelwerken.

## Eingabe

Mehrere Bildschirme (Screens), darunter:

1. **Dungeon-Name** – Name des Megadungeons festlegen.
2. **Unterdungeon-Namen** – Name für jedes Unterdungeon (jede Karte) vergeben.
3. Weitere Bildschirme gemäß den Regelwerken (z. B. Kartenanzahl X,
   Ebenenanzahl E, Räume, Verbindungen).

## Ausgabe

- Export des fertigen Megadungeons in drei Formaten:
  - **Markdown (`.md`)** – lesbarer, strukturierter Export (Überschriften je
    Ebene/Unterdungeon/Raum, Tabellen für die Übersichten).
  - **PDF (`.pdf`)** – druckfertige Fassung für den Spieltisch.
  - **JSON (`.json`)** – Speicher-/Projektformat zum Laden und Weiterbearbeiten.
- Sortierung nach Ebenen:
  1. Zuerst eine Übersicht über alle Ebenen.
  2. Danach eine Übersicht über die Räume der einzelnen Unterdungeons.
- Speicherort: **lokal auf dem Gerät**.

## Aufbauplan

1. Ebenen (im Test).
2. Einzelne Unterdungeons mit Räumen (im Test).

## Entschieden

- **Exportformate:** Markdown (lesbarer Export), PDF (druckfertig) und JSON
  (Speicher-/Projektformat).
- **Speicherort:** lokal auf dem Gerät (Desktop: nativer „Speichern unter“-
  Dialog via `file_selector`).
- **PDF-Layout:** A4 mit automatischen Seitenumbrüchen (`pdf`/`MultiPage`);
  jede Ebene beginnt auf einer neuen Seite.
- **Web-Export:** PDF als Vorschau/Druck via `printing` (pdf.js); Markdown/JSON
  im Web per Zwischenablage, da `getSaveLocation` dort nicht unterstützt wird.

## Offene Fragen

- Dungeon-Design (Details):
  [`dev/doc/0_Dungeon_Basic_Design_Rules.md`](../doc/0_Dungeon_Basic_Design_Rules.md)
- Räume der Unterdungeons (Details):
  [`dev/doc/1_Dungeon_Room_Design_Rules.md`](../doc/1_Dungeon_Room_Design_Rules.md)

## Verwandte Dokumente

- [`dev/doc/0_Dungeon_Basic_Design_Rules.md`](../doc/0_Dungeon_Basic_Design_Rules.md)
- [`dev/doc/1_Dungeon_Room_Design_Rules.md`](../doc/1_Dungeon_Room_Design_Rules.md)
- [`dev/doc/2_Subdungeons_Design_Rules.md`](../doc/2_Subdungeons_Design_Rules.md)
