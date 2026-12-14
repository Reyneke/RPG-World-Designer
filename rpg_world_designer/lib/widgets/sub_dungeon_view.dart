// Detailansicht eines Unterdungeons.

import 'package:flutter/material.dart';

import '../models/models.dart';

/// Zeigt die Kennzahlen eines Unterdungeons (Pools, Clock, Aspekte, Räume).
class SubDungeonView extends StatelessWidget {
  const SubDungeonView({super.key, required this.subDungeon});

  /// Anzuzeigendes Unterdungeon.
  final SubDungeon subDungeon;

  @override
  Widget build(BuildContext context) {
    final sd = subDungeon;
    final title = sd.name.isEmpty ? sd.tarotCard.name : sd.name;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ExpansionTile(
        title: Text('${sd.tarotCard.value} · $title'),
        subtitle: Text('G = ${sd.size} · S = ${sd.difficulty.value} '
            '(${sd.difficulty.label})'),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        children: [
          _row('Guide Lines', '${sd.guideLineCount}'),
          _row(
              'Dungeonpool',
              '${sd.dungeonPool.threat} Gefahr / '
                  '${sd.dungeonPool.reward} Schatz'),
          _row(
              'Herzpool',
              '${sd.heartPool.threat} Gefahr / '
                  '${sd.heartPool.reward} Schatz'),
          _row(
              'Turn Clock',
              '${sd.turnClock.totalTurns} Züge · Tremor: '
                  '${_list(sd.turnClock.tremorTurns)}'),
          _aspects(),
          _row('Räume', '${sd.rooms.length}'),
          _rooms(),
          if (sd.heartRoom != null) _heartRoom(),
        ],
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 120,
              child: Text(label,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
            Expanded(child: Text(value)),
          ],
        ),
      );

  Widget _aspects() {
    final aspects = subDungeon.aspects;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(
            width: 120,
            child: Text('Aspekte',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: aspects.isEmpty
                ? const Text('—')
                : Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      for (final a in aspects)
                        Chip(
                          visualDensity: VisualDensity.compact,
                          avatar: a.fromTarotCard
                              ? const Icon(Icons.star, size: 16)
                              : null,
                          label: Text(a.text.isEmpty ? '— (offen)' : a.text),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _rooms() {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Wrap(
        spacing: 6,
        runSpacing: 4,
        children: [
          for (final room in subDungeon.rooms)
            Chip(
              visualDensity: VisualDensity.compact,
              avatar:
                  room.isHeart ? const Icon(Icons.favorite, size: 16) : null,
              label: Text(room.label),
            ),
        ],
      ),
    );
  }

  Widget _heartRoom() {
    final room = subDungeon.heartRoom!;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          const Icon(Icons.favorite, size: 18, color: Colors.red),
          const SizedBox(width: 6),
          Text('Herzraum: ${room.label}'),
        ],
      ),
    );
  }

  String _list(List<int> values) => values.isEmpty ? '—' : values.join(', ');
}