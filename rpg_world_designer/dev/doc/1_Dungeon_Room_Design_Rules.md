# Regeln zum Entwurf der einzelnen Dungeons nebst Räumen

Verbindliche Grundlage für den Dungeon-Generator. Beschreibt einen einzelnen
Dungeon (ein Unterdungeon) und seine Räume nach **Ex Umbra v1.2**.

Verwandte Dokumente:
[`dev/doc/0_Dungeon_Basic_Design_Rules.md`](0_Dungeon_Basic_Design_Rules.md),
[`dev/plan/0_Grundlagen.md`](../plan/0_Grundlagen.md),
[`dev/doc/2_Subdungeons_Design_Rules.md`](2_Subdungeons_Design_Rules.md)

## Definitionen

| Begriff | Definition |
| --- | --- |
| **Dungeongröße (G)** | Size des Dungeons, 2 ≤ G ≤ 12. Bestimmt Räume, Tremors, Aspekte und Guide Lines. |
| **Dungeonschwierigkeit (S)** | Difficulty, 1–4 (Sicher, Riskant, Gefährlich, Mörderisch). Standard: 2. |
| **Entdeckungszug** | Ein Durchgang des Ablaufs. Erzeugt einen Raum bzw. einen Gang. |
| **Raum (Architektur)** | Ein zusammenhängender Raum und/oder Korridor, der an die Karte anschließt. |
| **Dungeonkarte** | Karte aus Ex Umbra (Prompt + Adjektive). Nicht zu verwechseln mit der **Karte/Tarotkarte** aus `0_Dungeon_Basic_Design_Rules.md`. |
| **Hand** | Dungeonkarten des Nutzers, max. 6. (Kein „Deck“.) |
| **Aspekt** | Übergreifende Gefahrenquelle des Dungeons. Dungeonkarten werden immer auf einen Aspekt gespielt. |
| **Guide Line** | Abstrakte Hilfslinie auf der Karte, keine Architektur. |
| **Dungeonherz** | Raum der Kernherausforderung. Wird aus dem **Herzpool** finanziert. |
| **Dungeoneingang** | Zugang zum Dungeon. |
| **Feature** | Erwähnenswertes Element: Bauwerk, schwacher Gegner, einfache Falle. |
| **Gefahrentoken (Threat)** | Währung für Threats (starke Gegner, Fallen, Magie). |
| **Schatztoken (Reward)** | Währung für Rewards (Beute, Artefakte). |
| **Tremor** | Dungeonmodifikation, ausgelöst über die W20-Tabelle. |
| **Turn Clock** | Zählwerk der Entdeckungszüge inkl. Tremorlinien. |

## Parameter

Notation: `⌊x⌋` = abrunden, `⌈x⌉` = aufrunden.

| Parameter | Wert / Regel |
| --- | --- |
| Dungeongröße G | 2 ≤ G ≤ 12; empfohlen 3–5 |
| Schwierigkeit S | 1 ≤ S ≤ 4; Standard 2 |
| Anzahl Räume | 2G |
| Anzahl Tremors | 1 + ⌊G / 6⌋ |
| Anzahl Aspekte | max(4 + ⌊G / 6⌋, Themenanzahl der Tarotkarte) + 3 Ex-Umbra-Karten-Aspekte |
| Anzahl Guide Lines | G |
| Gefahrentokens Dungeonpool | G × S |
| Schatztokens Dungeonpool | ⌈G × S / 2⌉ |
| Gefahrentokens Herzpool | 2 + S |
| Schatztokens Herzpool | ⌈(2 + S) / 2⌉ |

> ✅ **Verifiziert (13.12.2026):** `ExUmbra_Cards_Info.pdf` enthält
> **80 Dungeonkarten** in 4 Kategorien × 20 (1 Architektur, 2 Natur,
> 3 Unnatürlich, 4 Bewohner) mit **80 eindeutigen Kartennamen**; zusätzlich
> 10 Blankokarten. Die 80 benannten Karten bilden den Kartenpool der App.

## Vorbereitung

1. Der Nutzer legt die Dungeongröße G fest: 2 ≤ G ≤ 12 (empfohlen 3–5).
2. Der Nutzer legt die Schwierigkeit S fest: 1–4 (Standard 2).
3. Gefahren- und Schatztokens auf zwei Pools verteilen:
   - Dungeonpool: G × S Gefahrentokens, ⌈G × S / 2⌉ Schatztokens.
   - Herzpool: 2 + S Gefahrentokens, ⌈(2 + S) / 2⌉ Schatztokens.
   Der Herzpool wird in der Herzform auf der Karte platziert.
4. Aspekte festlegen: max(4 + ⌊G / 6⌋, Themenanzahl) Grundaspekte. Die
   Influence-Themen der Tarotkarte des Unterdungeons (Feld `themes`, siehe
   `0_Dungeon_Basic_Design_Rules.md`) sind als Grundaspekte vorgegeben; die
   übrigen bis zur Regelzahl legt der Nutzer fest. Empfehlung: mindestens einer
   für Umgebungsgefahren, mindestens einer für Bewohner. Zusätzlich kommen bis
   zu 3 Aspekte aus gezogenen Ex-Umbra-Dungeonkarten hinzu (Generator-Vor-
   befüllung; Text = Kartenname).
5. Turn Clock anlegen: 2G Entdeckungszüge und m = 1 + ⌊G / 6⌋ Tremorlinien.
   Tremor k (k = 1…m) liegt nach Zug ⌈k × 2G / (m + 1)⌉. Beispiel G = 7:
   14 Züge, m = 2 → Tremors nach Zug 5 und Zug 10 (Aufteilung 5-5-4).
   Die erste Tremorlinie wird vom Herz-Turn gefolgt.
6. G Guide Lines auf die Karte zeichnen.
7. Den Herzplatzhalter auf oder nahe einer Guide Line bzw. deren Kreuzung
   zeichnen.
8. Den Dungeoneingang platzieren.
9. Die Starthand auf 2 Dungeonkarten auffüllen (ohne Zurücklegen).

## Ablauf

Ein Entdeckungszug:

1. 2 Dungeonkarten ziehen (Hand höchstens 6 Karten).
2. Einen zusammenhängenden Raum und/oder Korridor an die Karte anbauen.
3. Bis zu 3 Dungeonkarten auf verschiedene Aspekte spielen und daraus Features
   ableiten (Karte + Aspekt). Der Generator befüllt je Raum bis zu 3 solcher
   Karte+Aspekt-Kombinationen als Entwurf vor (Beschreibung bleibt offen).
4. Tokens aus dem Dungeonpool nehmen: 1 Gefahrentoken je hinzugefügtem Feature,
   halb so viele Schatztokens (⌊… / 2⌋). Der Generator führt den Tokenfluss
   (Gewinn und Ausgabe) automatisch.
5. Bis zu 1 Dungeonkarte abwerfen.
6. Den Zug auf der Turn Clock markieren.
7. Liegt die Markierung auf einer Tremorlinie: Tremor-Turn durchführen.
   Ist der Herzplatzhalter danach noch undefiniert: Herz-Turn durchführen.

### Tremor-Turn

1. W20 würfeln und Ergebnis auf der **Tremor Table** (S. 20) nachschlagen.
2. Den Dungeon gemäß Tabelle verändern. Entfernte Threats bzw. Rewards geben
   ihre Tokens an den Pool zurück.
3. Aspekte dürfen dabei geändert, ersetzt oder ergänzt werden. Für den
   Herz-Turn zählt die **aktuelle** Anzahl der Aspekte.

### Herz-Turn

1. Für jeden aktuellen Aspekt wird eine zufällige Dungeonkarte gezogen und dem
   Aspekt zugeordnet (Generator-Vorbefüllung `HeartAssignment`; der Nutzer kann
   die Zuordnung anpassen). `prefillHeartTurn` würfelt sie bei Bedarf neu.
2. Die Architektur des Herzraums zeichnen. Mindestens eine Karten-Aspekt-
   Kombination verwenden und die zugehörigen Features anlegen.
3. Alle Tokens des Herzpools auf die Features im Herz ausgeben.
4. Der Herz-Turn wird genau einmal durchgeführt.

## Abschluss

1. Alle offenen Gänge schließen; alle Bereiche müssen verbunden sein.
2. Ausgewählte Bereiche benennen und mit einem Gerücht versehen (optional).
3. Den Dungeon benennen.
4. Verbleibende Tokens des Dungeonpools ausgeben, nur an bestehende Threats
   bzw. Rewards.
5. Karte finalisieren und zum Export vorbereiten.

## Beispiel

| G | S | Räume | Tremors | Aspekte | Dungeon Gef./Schatz | Herz Gef./Schatz |
| --- | --- | --- | --- | --- | --- | --- |
| 4 | 2 | 8 | 1 | 4 | 8 / 4 | 4 / 2 |
| 2 | 1 | 4 | 1 | 4 | 2 / 1 | 3 / 2 |
| 6 | 2 | 12 | 2 | 5 | 12 / 6 | 4 / 2 |
| 12 | 4 | 24 | 3 | 6 | 48 / 24 | 6 / 3 |

Die erste Zeile entspricht dem offiziellen Beispiel (S. 16) und dient als
Prüfanker. Die Spalte „Aspekte“ zeigt den Regelwert 4 + ⌊G / 6⌋; bei Karten mit
mehr Influence-Themen erhöht sich die Aspektanzahl entsprechend.

## Entschieden

1. **Grundaspekte aus der Tarotkarte:** Die Influence-Themen der Tarotkarte des
   Unterdungeons (festgelegt in
   [`0_Dungeon_Basic_Design_Rules.md`](0_Dungeon_Basic_Design_Rules.md)) sind
   alle Grundaspekte. Aspekte gesamt = max(4 + ⌊G / 6⌋, Themenanzahl).
2. **Tremorabstände:** Tremor k (k = 1…m) liegt nach Zug ⌈k × 2G / (m + 1)⌉,
   mit m = 1 + ⌊G / 6⌋.
3. **Tokenfluss:** Der Generator berechnet Gewinn **und** Ausgabe
   (1 Gefahrentoken je Feature, ⌊… / 2⌋ Schatztokens, je 1 Token pro Typ).
4. **Zuordnung im Herz-Turn:** Für jeden Aspekt wird eine zufällige
   Dungeonkarte gezogen und dem Aspekt zugeordnet (Ex Umbra); der Nutzer kann
   die Zuordnung manuell anpassen.
5. **Export:** Formate Markdown/PDF/JSON gemäß
   [`0_Grundlagen.md`](../plan/0_Grundlagen.md).
6. **Spieleranzahl / Starthand:** Die App ist ein Ein-Nutzer-Tool → Starthand 2
   (ohne Zurücklegen).
7. **Zusatzaspekte:** Bis zu 3 Aspekte aus Ex-Umbra-Dungeonkarten kommen
   zusätzlich zu den Grundaspekten hinzu (füllen keine Platzhalter).
8. **Tremor-Vorbefüllung:** Der Generator würfelt W20 seed-deterministisch und
   legt den Tabelleneintrag (Titel + Anweisung) als Tremor-Ereignis ab; die
   Auswirkungen bleiben manuelle Anweisungen.
9. **Herz-Aspektzuweisung:** Der Generator zieht für jeden nicht-leeren Aspekt
   eine zufällige Dungeonkarte und legt sie als `HeartAssignment` ab; je
   Zuweisung wird ein Herz-Feature als Entwurf vorbefüllt. `prefillHeartTurn`
   würfelt die Zuweisung für die aktuellen Aspekte neu; bei G = 12 wird bei
   Bedarf neu gemischt.

## Quelle

- Kartenpool: [`ExUmbra_Cards_Info.pdf`](../../assets/pdf/ExUmbra_Cards_Info.pdf)
- Regeln: [`ExUmbra_Spreads.pdf`](../../assets/pdf/ExUmbra_Spreads.pdf)
  (v1.2; Booklet-Seitenzahlen; Tremor Table auf S. 20 bestätigt)

## Zusatzaspekte aus Ex-Umbra-Karten (entschieden)

Zusätzlich zu den Grundaspekten (Tarotkarten-Themen + Platzhalter bis
`max(4 + ⌊G / 6⌋, Themenanzahl)`) leitet der Generator bis zu 3 weitere
Aspekte aus gezogenen Ex-Umbra-Dungeonkarten ab (ohne Zurücklegen, je
Unterdungeon ein frisches Deck). Text = Kartenname (Prompt), `source` =
`dungeonCard`, die Kartenreferenz wird mitgeführt. Die Karten-Aspekte füllen
keine Platzhalter, sondern kommen hinzu.

Für die Räume werden je Raum bis zu 3 Features als Karte+Aspekt-Kombination
vorbefüllt (verschiedene Aspekte je Raum, Beschreibung offen). Der Nutzer
präzisiert sie im Entdeckungszug (Ablauf Schritt 3).

## Tremors (entschieden)

Die Tremorlinien liegen wie entschieden (Vorbereitung Schritt 5). Zusätzlich
würfelt der Generator für jede Tremorlinie seed-deterministisch einen W20 und
legt das Ergebnis samt Tabelleneintrag (Titel + Anweisung) als `TremorEvent`
ab (`assets/data/tremor_table.json`, 20 Einträge). Die Auswirkungen werden
**nicht** automatisch angewendet, sondern als manuelle Anweisung ausgegeben
(Tremor-Turn Schritt 2).

## Hearterstellung (entschieden)

Für das Dungeonherz zieht der Generator wie in ExUmbra beschrieben (S. 15)
**für jeden nicht-leeren Aspekt eine zufällige Dungeonkarte** (ohne
Zurücklegen) und legt diese Zuweisung als `HeartAssignment` ab; zusätzlich wird
je Zuweisung ein Herz-Feature als Entwurf vorbefüllt (Beschreibung offen). Der
Nutzer verwendet mindestens eine Karte+Aspekt-Kombination für die Herz-Features
und kann die restlichen Karten verwerfen (Beispiel S. 17).

Da Tremors Aspekte ändern/ergänzen können, ist die Zuweisung ein Entwurf:
`prefillHeartTurn` würfelt sie für die **aktuellen** Aspekte neu. Wird das
Dungeondeck knapp (G = 12), wird für die Herz-Zuweisung neu gemischt.