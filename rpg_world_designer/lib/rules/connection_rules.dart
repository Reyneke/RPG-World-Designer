// Verbindungsregeln zwischen gezogenen Karten.

import 'dart:math' as math;

import '../models/connection.dart';
import '../models/enums.dart';
import '../models/tarot_card.dart';

/// Erzeugt die Verbindungen zwischen gezogenen Karten nach den drei festen
/// Regeln aus `0_Dungeon_Basic_Design_Rules.md`.
///
/// [levelByValue] ordnet jeder gezogenen Wertigkeit ihre Ebenennummer zu.
/// Jede Kante wird nur einmal aufgeführt; die angegebene Regel ist die erste
/// zutreffende (Priorität: gleiche Ebene > Wertigkeitskette > Teilbarkeit).
List<Connection> computeEdges({
  required List<TarotCardRef> sortedDrawn,
  required Map<int, int> levelByValue,
}) {
  final seen = <String>{};
  final edges = <Connection>[];

  void addEdge(int a, int b, ConnectionRule rule) {
    final lo = math.min(a, b);
    final hi = math.max(a, b);
    final key = '$lo-$hi';
    if (seen.add(key)) {
      edges.add(Connection(fromValue: a, toValue: b, rule: rule));
    }
  }

  // Regel 1: gleiche Ebene -> vollständiger Graph je Ebene.
  final cardsByLevel = <int, List<TarotCardRef>>{};
  for (final card in sortedDrawn) {
    cardsByLevel
        .putIfAbsent(levelByValue[card.value]!, () => <TarotCardRef>[])
        .add(card);
  }
  for (final cards in cardsByLevel.values) {
    for (var i = 0; i < cards.length; i++) {
      for (var j = i + 1; j < cards.length; j++) {
        addEdge(cards[i].value, cards[j].value, ConnectionRule.sameLevel);
      }
    }
  }

  // Regel 2: Wertigkeitskette (direkte Nachbarn in der sortierten Ziehung).
  for (var i = 0; i + 1 < sortedDrawn.length; i++) {
    addEdge(sortedDrawn[i].value, sortedDrawn[i + 1].value,
        ConnectionRule.valueChain);
  }

  // Regel 3: Teilbarkeit, nur zwischen benachbarten Ebenen; Divisor != 1.
  for (var i = 0; i < sortedDrawn.length; i++) {
    for (var j = i + 1; j < sortedDrawn.length; j++) {
      final a = sortedDrawn[i];
      final b = sortedDrawn[j];
      final levelA = levelByValue[a.value]!;
      final levelB = levelByValue[b.value]!;
      if ((levelA - levelB).abs() != 1) continue;
      final lo = math.min(a.value, b.value);
      final hi = math.max(a.value, b.value);
      if (lo == 1) continue;
      if (hi % lo == 0) {
        addEdge(a.value, b.value, ConnectionRule.divisibility);
      }
    }
  }

  edges.sort((x, y) {
    final byFrom = x.fromValue.compareTo(y.fromValue);
    if (byFrom != 0) return byFrom;
    return x.toValue.compareTo(y.toValue);
  });
  return edges;
}
