// Unterdungeon: ein aus einer Tarotkarte hervorgegangener Dungeon.

import 'aspect.dart';
import 'enums.dart';
import 'room.dart';
import 'tarot_card.dart';
import 'token_pool.dart';
import 'tremor.dart';
import 'turn_clock.dart';

/// Ein einzelner Unterdungeon, hervorgegangen aus einer Tarotkarte.
class SubDungeon {
  const SubDungeon({
    required this.tarotCard,
    this.name = '',
    this.size = 2,
    this.difficulty = Difficulty.risky,
    this.aspects = const [],
    this.guideLineCount = 0,
    this.dungeonPool = const TokenPool(),
    this.heartPool = const TokenPool(),
    this.turnClock = const TurnClock(totalTurns: 0),
    this.rooms = const [],
    this.heartRoom,
    this.tremors = const [],
    this.rumor = '',
  });

  /// Zugeordnete Tarotkarte (Thema des Unterdungeons).
  final TarotCardRef tarotCard;

  /// Name des Unterdungeons.
  final String name;

  /// Dungeongröße G (2–12).
  final int size;

  /// Schwierigkeit S (1–4).
  final Difficulty difficulty;

  /// Aspekte (Gefahrenquellen), inkl. des Tarotkarten-Aspekts.
  final List<Aspect> aspects;

  /// Anzahl der Guide Lines (G).
  final int guideLineCount;

  /// Dungeonpool (Gefahren-/Schatztokens).
  final TokenPool dungeonPool;

  /// Herzpool (Gefahren-/Schatztokens).
  final TokenPool heartPool;

  /// Zählwerk der Entdeckungszüge.
  final TurnClock turnClock;

  /// Räume/Korridore des Unterdungeons (2G).
  final List<Room> rooms;

  /// Raum der Kernherausforderung (Dungeonherz).
  final Room? heartRoom;

  /// Ausgelöste Tremors (Dungeonmodifikationen).
  final List<TremorEvent> tremors;

  /// Optionales Gerücht zum Dungeon.
  final String rumor;

  Map<String, dynamic> toJson() => {
        'tarotCard': tarotCard.toJson(),
        'name': name,
        'size': size,
        'difficulty': difficulty.name,
        'aspects': aspects.map((a) => a.toJson()).toList(),
        'guideLineCount': guideLineCount,
        'dungeonPool': dungeonPool.toJson(),
        'heartPool': heartPool.toJson(),
        'turnClock': turnClock.toJson(),
        'rooms': rooms.map((r) => r.toJson()).toList(),
        'heartRoom': heartRoom?.toJson(),
        'tremors': tremors.map((t) => t.toJson()).toList(),
        'rumor': rumor,
      };

  factory SubDungeon.fromJson(Map<String, dynamic> json) => SubDungeon(
        tarotCard: TarotCardRef.fromJson(
            json['tarotCard'] as Map<String, dynamic>),
        name: json['name'] as String? ?? '',
        size: json['size'] as int,
        difficulty:
            Difficulty.values.byName(json['difficulty'] as String? ?? 'risky'),
        aspects: (json['aspects'] as List? ?? const [])
            .map((e) => Aspect.fromJson(e as Map<String, dynamic>))
            .toList(),
        guideLineCount: json['guideLineCount'] as int? ?? 0,
        dungeonPool: TokenPool.fromJson(
            json['dungeonPool'] as Map<String, dynamic>? ??
                const <String, dynamic>{}),
        heartPool: TokenPool.fromJson(
            json['heartPool'] as Map<String, dynamic>? ??
                const <String, dynamic>{}),
        turnClock: TurnClock.fromJson(
            json['turnClock'] as Map<String, dynamic>? ??
                const <String, dynamic>{'totalTurns': 0}),
        rooms: (json['rooms'] as List? ?? const [])
            .map((e) => Room.fromJson(e as Map<String, dynamic>))
            .toList(),
        heartRoom: json['heartRoom'] == null
            ? null
            : Room.fromJson(json['heartRoom'] as Map<String, dynamic>),
        tremors: (json['tremors'] as List? ?? const [])
            .map((e) => TremorEvent.fromJson(e as Map<String, dynamic>))
            .toList(),
        rumor: json['rumor'] as String? ?? '',
      );
}
