// Lädt den Kartenkatalog aus dem App-Asset.

import 'package:flutter/services.dart';

import 'card_catalog.dart';

/// Lädt den Kartenkatalog aus dem Bundle-Asset `assets/data/cards.json`.
class CardCatalogLoader {
  const CardCatalogLoader();

  /// Schlüssel des Katalog-Assets.
  static const String assetKey = 'assets/data/cards.json';

  /// Lädt und validiert den Katalog über das globale [rootBundle].
  Future<CardCatalog> load({String key = assetKey}) =>
      loadBundle(rootBundle, key: key);

  /// Lädt und validiert den Katalog aus einem [AssetBundle].
  Future<CardCatalog> loadBundle(
    AssetBundle bundle, {
    String key = assetKey,
  }) async {
    final source = await bundle.loadString(key);
    final catalog = CardCatalog.fromJsonString(source);
    catalog.validate();
    return catalog;
  }
}
