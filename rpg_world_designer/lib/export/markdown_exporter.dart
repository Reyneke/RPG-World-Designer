// Markdown-Export eines Megadungeons.

import '../models/models.dart';

/// Exportiert einen Megadungeon als strukturiertes Markdown.
class MarkdownExporter {
  const MarkdownExporter();

  /// Erzeugt das Markdown-Dokument: zuerst die Ebenen-Übersicht, danach die
  /// Räume der einzelnen Unterdungeons (gemäß `0_Grundlagen.md`).
  String export(Megadungeon dungeon) {
    final b = StringBuffer();

    b.writeln('# ${dungeon.name}');
    b.writeln();

    // Kopf-Übersicht.
    b.writeln('## Übersicht');
    b.writeln();
    b.writeln('- Tarotkarten (X): ${dungeon.drawCountX}');
    b.writeln('- Ebenen: ${dungeon.levels.length}');
    b.writeln('- Verbindungen: ${dungeon.connections.length}');
    b.writeln();

    // 1. Ebenen-Übersicht.
    b.writeln('## Ebenen');
    b.writeln();
    b.writeln('| Ebene | Eingang | Tiefste | Unterdungeons |');
    b.writeln('| --- | --- | --- | --- |');
    for (final level in dungeon.levels) {
      final cards = level.subDungeons
          .map((s) => '${s.tarotCard.value} ${s.tarotCard.name}')
          .join(', ');
      b.writeln('| ${level.index} | ${_check(level.isEntrance)} | '
          '${_check(level.isDeepest)} | $cards |');
    }
    b.writeln();

    // Verbindungen.
    b.writeln('## Verbindungen');
    b.writeln();
    b.writeln('| Von | Nach | Regel |');
    b.writeln('| --- | --- | --- |');
    for (final c in dungeon.connections) {
      b.writeln('| ${c.fromValue} | ${c.toValue} | ${c.rule.label} |');
    }
    b.writeln();

    // 2. Räume je Unterdungeon.
    b.writeln('## Unterdungeons und Räume');
    for (final level in dungeon.levels) {
      for (final sd in level.subDungeons) {
        b.writeln();
        b.writeln('### Ebene ${level.index} – ${sd.tarotCard.name} '
            '(Wert ${sd.tarotCard.value})');
        final title = sd.name.isEmpty ? sd.tarotCard.name : sd.name;
        b.writeln('**Name:** $title');
        b.writeln('- Größe (G): ${sd.size}');
        b.writeln(
            '- Schwierigkeit (S): ${sd.difficulty.value} – ${sd.difficulty.label}');
        b.writeln('- Guide Lines: ${sd.guideLineCount}');
        final aspectsText = sd.aspects
            .where((a) => a.text.isNotEmpty)
            .map((a) => a.source == AspectSource.tarotCard
                ? a.text
                : '${a.text} (${a.source.label})')
            .join('; ');
        b.writeln('- Aspekte: ${aspectsText.isEmpty ? '—' : aspectsText}');
        b.writeln('- Dungeonpool: ${sd.dungeonPool.threat} Gefahr / '
            '${sd.dungeonPool.reward} Schatz');
        b.writeln('- Herzpool: ${sd.heartPool.threat} Gefahr / '
            '${sd.heartPool.reward} Schatz');
        b.writeln('- Tremor-Züge: ${_list(sd.turnClock.tremorTurns)}');
        for (final t in sd.tremors) {
          final title =
              (t.title == null || t.title!.isEmpty) ? '' : ' – ${t.title}';
          b.writeln('- Tremor Zug ${t.turn}: W20 = ${t.roll ?? '—'}$title');
          if (t.description.isNotEmpty) {
            b.writeln('  - ${t.description}');
          }
        }
        if (sd.rumor.isNotEmpty) {
          b.writeln('- Gerücht: ${sd.rumor}');
        }
        b.writeln();
        for (final room in sd.rooms) {
          final heart = room.isHeart ? ' (Herz)' : '';
          b.writeln('- **${room.label}**$heart');
          if (room.architecture.isNotEmpty) {
            b.writeln('  - Architektur: ${room.architecture}');
          }
          for (final f in room.features) {
            b.writeln('  - ${_featureLine(f)}');
          }
        }
        final hr = sd.heartRoom;
        if (hr != null) {
          b.writeln('- **${hr.label}** (Herz)');
          if (hr.architecture.isNotEmpty) {
            b.writeln('  - Architektur: ${hr.architecture}');
          }
          for (final a in sd.heartAssignments) {
            b.writeln('  - Zuweisung: ${a.aspect} → ${a.dungeonCard.name} '
                '(${a.dungeonCard.category.labelDe})');
          }
          for (final f in hr.features) {
            b.writeln('  - ${_featureLine(f)}');
          }
        }
      }
    }

    return b.toString();
  }

  String _check(bool value) => value ? '✓' : '';

  String _featureLine(Feature f) {
    final src = f.dungeonCard == null
        ? ''
        : ' [${f.dungeonCard!.name} '
            '(${f.dungeonCard!.category.labelDe})]';
    final asp = f.aspect == null ? '' : ' → ${f.aspect}';
    final desc = f.description.isEmpty ? '—' : f.description;
    return '${f.kind.label}: $desc$src$asp';
  }

  String _list(List<int> values) => values.isEmpty ? '—' : values.join(', ');
}
