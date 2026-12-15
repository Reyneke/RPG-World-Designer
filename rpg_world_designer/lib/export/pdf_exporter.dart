// PDF-Export eines Megadungeons (druckfertig, A4).

import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/models.dart';

/// Exportiert einen Megadungeon als druckfertiges PDF.
class PdfExporter {
  const PdfExporter();

  /// Erzeugt die PDF-Bytes (eingebettete Helvetica, WinAnsi-sichere Zeichen).
  Future<Uint8List> export(Megadungeon dungeon, {int? seed}) async {
    final doc = pw.Document();
    final title = _safe(dungeon.name);

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        footer: (context) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            'Seite ${context.pageNumber} von ${context.pagesCount}',
            style: const pw.TextStyle(fontSize: 9),
          ),
        ),
        build: (context) => [
          ..._overviewWidgets(dungeon, title, seed),
          for (final level in dungeon.levels) ...[
            pw.NewPage(),
            ..._levelWidgets(level),
          ],
        ],
      ),
    );

    return doc.save();
  }

  List<pw.Widget> _overviewWidgets(Megadungeon d, String title, int? seed) {
    return [
      pw.Header(
        level: 0,
        text: title,
        textStyle: const pw.TextStyle(fontSize: 24),
      ),
      pw.SizedBox(height: 4),
      pw.Text(
        'Tarotkarten (X): ${d.drawCountX}  |  Ebenen: ${d.levels.length}  '
        '|  Verbindungen: ${d.connections.length}',
      ),
      if (seed != null) pw.Text('Seed: $seed'),
      if (d.createdAt != null) pw.Text('Erstellt: ${_formatDate(d.createdAt!)}'),
      pw.SizedBox(height: 16),
      pw.Header(level: 1, text: 'Ebenen'),
      _levelsTable(d),
      pw.SizedBox(height: 16),
      pw.Header(level: 1, text: 'Verbindungen'),
      _connectionsTable(d),
    ];
  }

  pw.Widget _levelsTable(Megadungeon d) {
    return pw.TableHelper.fromTextArray(
      headers: const ['Ebene', 'Eingang', 'Tiefste', 'Unterdungeons'],
      data: [
        for (final level in d.levels)
          [
            '${level.index}',
            level.isEntrance ? 'ja' : '',
            level.isDeepest ? 'ja' : '',
            level.subDungeons
                .map((s) => '${s.tarotCard.value} ${s.tarotCard.name}')
                .join(', '),
          ],
      ],
      border: pw.TableBorder.all(),
      headerStyle: const pw.TextStyle(fontWeight: pw.FontWeight.bold),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
      cellPadding: const pw.EdgeInsets.all(4),
    );
  }

  pw.Widget _connectionsTable(Megadungeon d) {
    return pw.TableHelper.fromTextArray(
      headers: const ['Von', 'Nach', 'Regel'],
      data: [
        for (final c in d.connections)
          ['${c.fromValue}', '${c.toValue}', _safe(c.rule.label)],
      ],
      border: pw.TableBorder.all(),
      headerStyle: const pw.TextStyle(fontWeight: pw.FontWeight.bold),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
      cellPadding: const pw.EdgeInsets.all(4),
    );
  }

  List<pw.Widget> _levelWidgets(Level level) {
    return [
      for (final sd in level.subDungeons) ..._subDungeonWidgets(level, sd),
    ];
  }

  List<pw.Widget> _subDungeonWidgets(Level level, SubDungeon sd) {
    final title = _safe(sd.name.isEmpty ? sd.tarotCard.name : sd.name);
    return [
      pw.Header(
        level: 2,
        text: _safe('Ebene ${level.index} · ${sd.tarotCard.value} – $title'),
      ),
      pw.SizedBox(height: 6),
      _keyValueRows([
        ['Name', title],
        ['Größe (G)', '${sd.size}'],
        ['Schwierigkeit (S)', '${sd.difficulty.value} – ${sd.difficulty.label}'],
        ['Guide Lines', '${sd.guideLineCount}'],
        [
          'Dungeonpool',
          '${sd.dungeonPool.threat} Gefahr / ${sd.dungeonPool.reward} Schatz',
        ],
        [
          'Herzpool',
          '${sd.heartPool.threat} Gefahr / ${sd.heartPool.reward} Schatz',
        ],
        [
          'Turn Clock',
          '${sd.turnClock.totalTurns} Züge · Tremor: '
              '${_list(sd.turnClock.tremorTurns)}',
        ],
        ['Aspekte', _aspects(sd)],
      ]),
      if (sd.tremors.isNotEmpty) ...[
        pw.SizedBox(height: 8),
        pw.Text('Tremors',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        for (final t in sd.tremors)
          pw.Padding(
            padding: const pw.EdgeInsets.only(left: 8, bottom: 2),
            child: pw.Text(_safe(_tremorText(t))),
          ),
      ],
      pw.SizedBox(height: 8),
      pw.Text('Räume', style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
      pw.SizedBox(height: 2),
      for (final room in sd.rooms) ..._roomWidgets(room),
      if (sd.heartRoom != null) ...[
        pw.SizedBox(height: 4),
        pw.Text(
          _safe('Herzraum: ${sd.heartRoom!.label}'),
          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
        ),
        for (final a in sd.heartAssignments)
          pw.Padding(
            padding: const pw.EdgeInsets.only(left: 8, bottom: 2),
            child: pw.Text(
              _safe('${a.aspect} → ${a.dungeonCard.name} '
                  '(${a.dungeonCard.category.labelDe})'),
            ),
          ),
        for (final f in sd.heartRoom!.features)
          pw.Padding(
            padding: const pw.EdgeInsets.only(left: 8, bottom: 2),
            child: pw.Text(_safe(_featureText(f))),
          ),
      ],
      pw.SizedBox(height: 8),
    ];
  }

  List<pw.Widget> _roomWidgets(Room room) {
    final head = room.label +
        (room.isHeart ? ' (Herz)' : '') +
        (room.architecture.isEmpty ? '' : ' — ${_safe(room.architecture)}');
    return [
      pw.Bullet(text: _safe(head)),
      for (final f in room.features)
        pw.Padding(
          padding: const pw.EdgeInsets.only(left: 16, bottom: 2),
          child: pw.Text(_safe(_featureText(f))),
        ),
    ];
  }

  String _featureText(Feature f) {
    final src = f.dungeonCard == null
        ? ''
        : ' [${f.dungeonCard!.name} (${f.dungeonCard!.category.labelDe})]';
    final asp = f.aspect == null ? '' : ' → ${f.aspect}';
    final desc = f.description.isEmpty ? '-' : f.description;
    return '${f.kind.label}: $desc$src$asp';
  }

  String _tremorText(TremorEvent t) {
    final title = (t.title == null || t.title!.isEmpty) ? '' : ' – ${t.title}';
    final head = 'Zug ${t.turn} · W20 = ${t.roll ?? '-'}$title';
    return t.description.isEmpty ? head : '$head\n${t.description}';
  }

  pw.Widget _keyValueRows(List<List<String>> rows) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        for (final row in rows)
          pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 2),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.SizedBox(
                  width: 110,
                  child: pw.Text(
                    row[0],
                    style: const pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                ),
                pw.Expanded(child: pw.Text(_safe(row[1]))),
              ],
            ),
          ),
      ],
    );
  }

  String _aspects(SubDungeon sd) {
    final text = sd.aspects
        .where((a) => a.text.isNotEmpty)
        .map((a) => a.source == AspectSource.tarotCard
            ? a.text
            : '${a.text} (${a.source.label})')
        .join('; ');
    return text.isEmpty ? '-' : _safe(text);
  }

  String _list(List<int> values) => values.isEmpty ? '-' : values.join(', ');

  String _formatDate(DateTime value) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${value.day}.${value.month}.${value.year} '
        '${two(value.hour)}:${two(value.minute)}';
  }

  String _safe(String value) {
    const replacements = {
      '✓': 'ja',
      '✔': 'ja',
      '—': '-',
      '–': '-',
      '…': '...',
      '→': '->',
      '←': '<-',
      '⌊': '',
      '⌋': '',
      '‘': "'",
      '’': "'",
      '“': '"',
      '”': '"',
    };
    var out = value;
    replacements.forEach((from, to) => out = out.replaceAll(from, to));
    return out;
  }
}
