// Enums für das Datenmodell des Dungeon-Generators.

/// Schwierigkeit S eines Unterdungeons (Ex Umbra: 1–4).
enum Difficulty {
  safe(1, 'Sicher'),
  risky(2, 'Riskant'),
  dangerous(3, 'Gefährlich'),
  deadly(4, 'Mörderisch');

  const Difficulty(this.value, this.label);

  /// Numerischer Wert (S), 1–4.
  final int value;

  /// Deutsche Bezeichnung.
  final String label;

  /// Liefert die Schwierigkeit zu einem numerischen Wert (1–4).
  static Difficulty fromValue(int value) => values.firstWhere(
        (e) => e.value == value,
        orElse: () => throw ArgumentError.value(
            value, 'value', 'Unbekannte Schwierigkeit'),
      );
}

/// Kategorie einer Ex-Umbra-Dungeonkarte (1–4).
enum DungeonCardCategory {
  architecture(1, 'Architecture', 'Architektur'),
  nature(2, 'Nature', 'Natur'),
  unnatural(3, 'Unnatural', 'Unnatürlich'),
  inhabitants(4, 'Inhabitants', 'Bewohner');

  const DungeonCardCategory(this.value, this.label, this.labelDe);

  /// Numerischer Wert (1–4).
  final int value;

  /// Englische Bezeichnung (Quelltext).
  final String label;

  /// Deutsche Bezeichnung.
  final String labelDe;

  /// Liefert die Kategorie zu einem numerischen Wert (1–4).
  static DungeonCardCategory fromValue(int value) => values.firstWhere(
        (e) => e.value == value,
        orElse: () => throw ArgumentError.value(
            value, 'value', 'Unbekannte Dungeonkarten-Kategorie'),
      );
}

/// Art eines Features (erwähnenswertes Element in einem Raum).
enum FeatureKind {
  building('Bauwerk'),
  weakEnemy('Schwacher Gegner'),
  trap('Einfache Falle'),
  other('Sonstiges');

  const FeatureKind(this.label);

  /// Deutsche Bezeichnung.
  final String label;
}

/// Herkunft eines Aspekts.
enum AspectSource {
  tarotCard('Tarotkarte'),
  dungeonCard('Dungeonkarte'),
  manual('Manuell');

  const AspectSource(this.label);

  /// Deutsche Bezeichnung.
  final String label;
}

/// Regel, nach der eine Verbindung zwischen zwei Karten entsteht.
enum ConnectionRule {
  sameLevel('Gleiche Ebene'),
  valueChain('Wertigkeitskette'),
  divisibility('Teilbarkeit');

  const ConnectionRule(this.label);

  /// Deutsche Bezeichnung.
  final String label;
}
