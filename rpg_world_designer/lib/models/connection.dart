// Verbindung zwischen zwei Karten/Unterdungeons.

import 'enums.dart';

/// Verbindung (Gang) zwischen zwei Karten/Unterdungeons.
class Connection {
  const Connection({
    required this.fromValue,
    required this.toValue,
    required this.rule,
  });

  /// Wertigkeit der einen Karte.
  final int fromValue;

  /// Wertigkeit der anderen Karte.
  final int toValue;

  /// Regel, die diese Verbindung begründet (erste zutreffende Regel).
  final ConnectionRule rule;

  Map<String, dynamic> toJson() => {
        'fromValue': fromValue,
        'toValue': toValue,
        'rule': rule.name,
      };

  factory Connection.fromJson(Map<String, dynamic> json) => Connection(
        fromValue: json['fromValue'] as int,
        toValue: json['toValue'] as int,
        rule: ConnectionRule.values.byName(json['rule'] as String),
      );

  @override
  bool operator ==(Object other) =>
      other is Connection &&
      other.fromValue == fromValue &&
      other.toValue == toValue &&
      other.rule == rule;

  @override
  int get hashCode => Object.hash(fromValue, toValue, rule);

  @override
  String toString() => '$fromValue–$toValue (${rule.label})';
}
