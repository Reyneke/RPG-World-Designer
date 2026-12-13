// Token-Pool eines Unterdungeons.

/// Token-Pool eines Unterdungeons (Gefahren- und Schatztokens).
class TokenPool {
  const TokenPool({this.threat = 0, this.reward = 0});

  /// Gefahrentokens (Threat).
  final int threat;

  /// Schatztokens (Reward).
  final int reward;

  /// Gesamtzahl der Tokens im Pool.
  int get total => threat + reward;

  Map<String, dynamic> toJson() => {'threat': threat, 'reward': reward};

  factory TokenPool.fromJson(Map<String, dynamic> json) => TokenPool(
        threat: json['threat'] as int? ?? 0,
        reward: json['reward'] as int? ?? 0,
      );

  @override
  bool operator ==(Object other) =>
      other is TokenPool && other.threat == threat && other.reward == reward;

  @override
  int get hashCode => Object.hash(threat, reward);

  @override
  String toString() => '$threat Gefahr / $reward Schatz';
}
