// Lädt die Tremor-Tabelle aus dem App-Asset.

import 'package:flutter/services.dart';

import 'tremor_table.dart';

/// Lädt die Tremor-Tabelle aus dem Bundle-Asset
/// `assets/data/tremor_table.json`.
class TremorTableLoader {
  const TremorTableLoader();

  /// Schlüssel des Tabellen-Assets.
  static const String assetKey = 'assets/data/tremor_table.json';

  /// Lädt und validiert die Tabelle über das globale [rootBundle].
  Future<TremorTable> load({String key = assetKey}) =>
      loadBundle(rootBundle, key: key);

  /// Lädt und validiert die Tabelle aus einem [AssetBundle].
  Future<TremorTable> loadBundle(
    AssetBundle bundle, {
    String key = assetKey,
  }) async {
    final source = await bundle.loadString(key);
    final table = TremorTable.fromJsonString(source);
    table.validate();
    return table;
  }
}
