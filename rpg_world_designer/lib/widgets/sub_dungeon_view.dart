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
          _features(),
          _tremors(),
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
                          avatar: _aspectIcon(a),
                          label: Text(a.text.isEmpty ? '— (offen)' : a.text),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Icon? _aspectIcon(Aspect a) {
    switch (a.source) {
      case AspectSource.tarotCard:
        return const Icon(Icons.star, size: 16);
      case AspectSource.dungeonCard:
        return const Icon(Icons.style, size: 16);
      case AspectSource.manual:
        return null;
    }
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

  Widget _features() {
    final entries = <String>[];
    for (final room in subDungeon.rooms) {
      for (final f in room.features) {
        final card = f.dungeonCard?.name ?? '—';
        final asp = (f.aspect == null || f.aspect!.isEmpty) ? '—' : f.aspect!;
        entries.add('${room.label}: $card → $asp');
      }
    }
    if (entries.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Features',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          for (final e in entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 1),
              child: Text(e, style: const TextStyle(fontSize: 12)),
            ),
        ],
      ),
    );
  }

  Widget _tremors() {
    final tremors = subDungeon.tremors;
    if (tremors.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Tremors',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          for (final t in tremors)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                'Zug ${t.turn} · W20 = ${t.roll ?? '—'}'
                '${(t.title == null || t.title!.isEmpty) ? '' : ' – ${t.title}'}\n'
                '${t.description}',
                style: const TextStyle(fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }

  Widget _heartRoom() {
    final room = subDungeon.heartRoom!;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.favorite, size: 18, color: Colors.red),
              const SizedBox(width: 6),
              Text('Herzraum: ${room.label}'),
            ],
          ),
          if (subDungeon.heartAssignments.isNotEmpty) ...[
            const SizedBox(height: 4),
            const Text('Herz-Zuweisung',
                style: TextStyle(fontWeight: FontWeight.bold)),
            for (final a in subDungeon.heartAssignments)
              Padding(
                padding: const EdgeInsets.only(left: 8, top: 2),
                child: Text(
                  '${a.aspect} → ${a.dungeonCard.name} '
                  '(${a.dungeonCard.category.labelDe})',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
          ],
          if (room.features.isNotEmpty) ...[
            const SizedBox(height: 4),
            const Text('Herz-Features',
                style: TextStyle(fontWeight: FontWeight.bold)),
            for (final f in room.features)
              Padding(
                padding: const EdgeInsets.only(left: 8, top: 2),
                child: Text(
                  _heartFeatureText(f),
                  style: const TextStyle(fontSize: 12),
                ),
              ),
          ],
        ],
      ),
    );
  }

  String _heartFeatureText(Feature f) {
    final card = f.dungeonCard == null
        ? '—'
        : '${f.dungeonCard!.name} (${f.dungeonCard!.category.labelDe})';
    final asp = (f.aspect == null || f.aspect!.isEmpty) ? '—' : f.aspect!;
    final desc = f.description.isEmpty ? '—' : f.description;
    return '$desc · $card → $asp';
  }

  String _list(List<int> values) => values.isEmpty ? '—' : values.join(', ');
}