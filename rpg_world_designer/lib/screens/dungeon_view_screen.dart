// Anzeige und Export eines erzeugten Megadungeons.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';

import '../export/export_service.dart';
import '../export/file_names.dart';
import '../export/markdown_exporter.dart';
import '../export/pdf_exporter.dart';
import '../models/models.dart';
import '../widgets/sub_dungeon_view.dart';

/// Zeigt einen erzeugten Megadungeon an und bietet Markdown-/JSON-Export.
class DungeonViewScreen extends StatelessWidget {
  const DungeonViewScreen({super.key, required this.dungeon, this.seed});

  /// Anzuzeigender Megadungeon.
  final Megadungeon dungeon;

  /// Verwendeter Seed (für Reproduzierbarkeit), falls bekannt.
  final int? seed;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(dungeon.name),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Exportieren',
            icon: const Icon(Icons.ios_share),
            onSelected: (value) => _onExport(context, value),
            itemBuilder: (_) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(
                value: 'markdown',
                child: Text('Markdown anzeigen'),
              ),
              const PopupMenuItem<String>(
                value: 'json',
                child: Text('JSON anzeigen'),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem<String>(
                value: 'pdf_preview',
                child: Text('PDF-Vorschau / Druck'),
              ),
              if (ExportService.canSaveToFile)
                const PopupMenuItem<String>(
                  value: 'pdf_save',
                  child: Text('PDF speichern'),
                ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _overview(context),
          const SizedBox(height: 16),
          ..._levelSections(),
          const SizedBox(height: 16),
          _connectionsSection(),
        ],
      ),
    );
  }

  Widget _overview(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(dungeon.name, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                Chip(label: Text('X = ${dungeon.drawCountX}')),
                Chip(label: Text('Ebenen: ${dungeon.levels.length}')),
                Chip(
                    label: Text('Verbindungen: ${dungeon.connections.length}')),
                if (seed != null) Chip(label: Text('Seed: $seed')),
              ],
            ),
            if (dungeon.createdAt != null) ...[
              const SizedBox(height: 8),
              Text('Erstellt: ${_formatDate(dungeon.createdAt!)}',
                  style: theme.textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _levelSections() {
    return [
      for (final level in dungeon.levels)
        Card(
          child: ExpansionTile(
            initiallyExpanded: level.index == 1,
            title: Text('Ebene ${level.index}'),
            subtitle: Text([
              if (level.isEntrance) 'Eingang',
              if (level.isDeepest) 'Tiefste Ebene',
              '${level.subDungeons.length} Unterdungeon(s)',
            ].join(' · ')),
            childrenPadding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
            children: [
              for (final sd in level.subDungeons)
                SubDungeonView(subDungeon: sd),
            ],
          ),
        ),
    ];
  }

  Widget _connectionsSection() {
    if (dungeon.connections.isEmpty) return const SizedBox.shrink();
    return Card(
      child: ExpansionTile(
        title: const Text('Verbindungen'),
        childrenPadding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          for (final c in dungeon.connections)
            ListTile(
              dense: true,
              leading: const Icon(Icons.link),
              title: Text('${c.fromValue} – ${c.toValue}'),
              trailing: Text(c.rule.label),
            ),
        ],
      ),
    );
  }

  Future<void> _onExport(BuildContext context, String kind) async {
    switch (kind) {
      case 'markdown':
      case 'json':
        _showExport(context, kind);
      case 'pdf_preview':
        await _previewPdf(context);
      case 'pdf_save':
        await _savePdf(context);
    }
  }

  Future<void> _previewPdf(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final bytes = await const PdfExporter().export(dungeon, seed: seed);
      await Printing.layoutPdf(
        onLayout: (_) async => bytes,
        name: suggestExportFileName(dungeon.name, 'pdf'),
      );
    } catch (error) {
      messenger.showSnackBar(
          SnackBar(content: Text('PDF-Vorschau fehlgeschlagen: $error')));
    }
  }

  Future<void> _savePdf(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final bytes = await const PdfExporter().export(dungeon, seed: seed);
      final path = await const ExportService().saveBytes(
        suggestedName: suggestExportFileName(dungeon.name, 'pdf'),
        bytes: bytes,
        extension: 'pdf',
        mimeType: 'application/pdf',
      );
      messenger.showSnackBar(SnackBar(
          content: Text(path == null
              ? 'Speichern abgebrochen'
              : 'PDF gespeichert: $path')));
    } catch (error) {
      messenger.showSnackBar(
          SnackBar(content: Text('PDF-Speichern fehlgeschlagen: $error')));
    }
  }

  void _showExport(BuildContext context, String kind) {
    final isMarkdown = kind == 'markdown';
    final title = isMarkdown ? 'Markdown' : 'JSON';
    final content = isMarkdown
        ? const MarkdownExporter().export(dungeon)
        : dungeon.toJsonString();

    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: Text('$title-Export'),
        content: SelectableText(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Schließen'),
          ),
          if (ExportService.canSaveToFile)
            OutlinedButton.icon(
              icon: const Icon(Icons.save_alt),
              label: const Text('Speichern'),
              onPressed: () async {
                final navigator = Navigator.of(dialogContext);
                final messenger = ScaffoldMessenger.of(context);
                try {
                  final path = await const ExportService().saveText(
                    suggestedName: suggestExportFileName(
                        dungeon.name, isMarkdown ? 'md' : 'json'),
                    content: content,
                    extension: isMarkdown ? 'md' : 'json',
                    mimeType: isMarkdown ? 'text/markdown' : 'application/json',
                  );
                  navigator.pop();
                  messenger.showSnackBar(SnackBar(
                      content: Text(path == null
                          ? 'Speichern abgebrochen'
                          : 'Gespeichert: $path')));
                } catch (error) {
                  messenger.showSnackBar(
                      SnackBar(content: Text('Speichern fehlgeschlagen: $error')));
                }
              },
            ),
          FilledButton.icon(
            icon: const Icon(Icons.copy),
            label: const Text('Kopieren'),
            onPressed: () async {
              final navigator = Navigator.of(dialogContext);
              final messenger = ScaffoldMessenger.of(context);
              await Clipboard.setData(ClipboardData(text: content));
              navigator.pop();
              messenger.showSnackBar(SnackBar(content: Text('$title kopiert')));
            },
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime value) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${value.day}.${value.month}.${value.year} '
        '${two(value.hour)}:${two(value.minute)}';
  }
}