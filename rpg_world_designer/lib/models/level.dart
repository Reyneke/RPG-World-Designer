// Ebene eines Megadungeons.

import 'sub_dungeon.dart';

/// Eine Ebene des Megadungeons: Menge von Unterdungeons gleicher Tiefe.
class Level {
  const Level({
    required this.index,
    this.isEntrance = false,
    this.isDeepest = false,
    this.subDungeons = const [],
  });

  /// Tiefenindex, 1-basiert (1 = Eingangsebene).
  final int index;

  /// true für die Eingangsebene (Ebene 1).
  final bool isEntrance;

  /// true für die tiefste Ebene.
  final bool isDeepest;

  /// Unterdungeons dieser Ebene.
  final List<SubDungeon> subDungeons;

  Map<String, dynamic> toJson() => {
        'index': index,
        'isEntrance': isEntrance,
        'isDeepest': isDeepest,
        'subDungeons': subDungeons.map((s) => s.toJson()).toList(),
      };

  factory Level.fromJson(Map<String, dynamic> json) => Level(
        index: json['index'] as int,
        isEntrance: json['isEntrance'] as bool? ?? false,
        isDeepest: json['isDeepest'] as bool? ?? false,
        subDungeons: (json['subDungeons'] as List? ?? const [])
            .map((e) => SubDungeon.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
