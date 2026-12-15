// Baut das Parameter-Skelett eines Unterdungeons.

import '../models/models.dart';
import '../rules/dungeon_math.dart';

/// Erzeugt das Parameter-Skelett eines Unterdungeons (ohne kreative Inhalte):
/// Aspekte (Tarotkarten-Themen als Grundaspekte + Platzhalter), Token-Pools,
/// Turn Clock, 2G Raumskelett und Herzraum.
SubDungeon buildSubDungeonSkeleton(
  TarotCardRef card, {
  required int size,
  required Difficulty difficulty,
}) {
  final s = difficulty.value;
  final themes = card.themes.isEmpty ? <String>[card.name] : card.themes;
  final totalAspects = totalAspectCount(size, themes.length);

  final aspects = <Aspect>[
    for (final theme in themes)
      Aspect(text: theme, source: AspectSource.tarotCard),
    for (var i = themes.length; i < totalAspects; i++) const Aspect(text: ''),
  ];

  final rooms = <Room>[
    for (var i = 1; i <= roomCount(size); i++) Room(label: 'Raum $i'),
  ];

  return SubDungeon(
    tarotCard: card,
    size: size,
    difficulty: difficulty,
    aspects: aspects,
    guideLineCount: size,
    dungeonPool: TokenPool(
      threat: dungeonThreatTokens(size, s),
      reward: dungeonRewardTokens(size, s),
    ),
    heartPool: TokenPool(
      threat: heartThreatTokens(s),
      reward: heartRewardTokens(s),
    ),
    turnClock: TurnClock(
      totalTurns: roomCount(size),
      tremorTurns: tremorTurns(size),
    ),
    rooms: rooms,
    heartRoom: const Room(label: 'Herz', isHeart: true),
  );
}
