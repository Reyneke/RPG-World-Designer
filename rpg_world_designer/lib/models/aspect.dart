// Aspekt eines Unterdungeons.

/// Übergreifende Gefahrenquelle eines Unterdungeons.
class Aspect {
  const Aspect({required this.text, this.fromTarotCard = false});

  /// Beschreibung/Name des Aspekts.
  final String text;

  /// true, wenn der Aspekt durch die Tarotkarte des Unterdungeons
  /// vorgegeben ist.
  final bool fromTarotCard;

  Map<String, dynamic> toJson() => {
        'text': text,
        'fromTarotCard': fromTarotCard,
      };

  factory Aspect.fromJson(Map<String, dynamic> json) => Aspect(
        text: json['text'] as String,
        fromTarotCard: json['fromTarotCard'] as bool? ?? false,
      );

  @override
  String toString() => text;
}
