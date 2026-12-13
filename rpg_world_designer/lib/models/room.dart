// Raum eines Unterdungeons.

import 'feature.dart';

/// Ein einzelner Raum bzw. Korridor innerhalb eines Unterdungeons.
class Room {
  const Room({
    required this.label,
    this.architecture = '',
    this.features = const [],
    this.isHeart = false,
  });

  /// Bezeichnung des Raums (z. B. „Raum 1“).
  final String label;

  /// Beschreibung der Architektur (Raum und/oder Korridor).
  final String architecture;

  /// Erwähnenswerte Elemente (Features) des Raums.
  final List<Feature> features;

  /// true, wenn dieser Raum der Dungeonherz-Raum ist.
  final bool isHeart;

  Map<String, dynamic> toJson() => {
        'label': label,
        'architecture': architecture,
        'features': features.map((f) => f.toJson()).toList(),
        'isHeart': isHeart,
      };

  factory Room.fromJson(Map<String, dynamic> json) => Room(
        label: json['label'] as String,
        architecture: json['architecture'] as String? ?? '',
        features: (json['features'] as List? ?? const [])
            .map((e) => Feature.fromJson(e as Map<String, dynamic>))
            .toList(),
        isHeart: json['isHeart'] as bool? ?? false,
      );
}
