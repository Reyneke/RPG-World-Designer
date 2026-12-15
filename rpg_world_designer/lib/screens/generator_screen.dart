// Eingabemaske für die Erzeugung eines Megadungeons.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/card_catalog.dart';
import '../data/card_catalog_loader.dart';
import '../data/tremor_table.dart';
import '../data/tremor_table_loader.dart';
import '../generator/creative_prefill.dart';
import '../generator/generator_config.dart';
import '../generator/megadungeon_generator.dart';
import '../models/enums.dart';
import '../rules/dungeon_math.dart';
import 'dungeon_view_screen.dart';

/// Lädt den Kartenkatalog (für Tests injizierbar).
typedef CatalogLoader = Future<CardCatalog> Function();

/// Lädt die Tremor-Tabelle (für Tests injizierbar).
typedef TremorTableLoaderFn = Future<TremorTable> Function();

/// Eingabemaske: Name, Kartenanzahl X, Größe G, Schwierigkeit S und Seed.
class GeneratorScreen extends StatefulWidget {
  const GeneratorScreen({
    super.key,
    this.loadCatalog,
    this.loadTremorTable,
  });

  /// Optionaler Katalog-Lader; Standard ist [CardCatalogLoader.load].
  final CatalogLoader? loadCatalog;

  /// Optionaler Tremor-Tabellen-Lader; Standard ist [TremorTableLoader.load].
  final TremorTableLoaderFn? loadTremorTable;

  @override
  State<GeneratorScreen> createState() => _GeneratorScreenState();
}

class _GeneratorScreenState extends State<GeneratorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController(text: 'Mein Megadungeon');
  final _drawCountController = TextEditingController(text: '12');
  final _levelCountController = TextEditingController(text: '3');
  final _seedController = TextEditingController();

  SizeMode _sizeMode = SizeMode.fixed;
  int _fixedSize = 3;
  Difficulty _difficulty = Difficulty.risky;

  CardCatalog? _catalog;
  TremorTable? _tremorTable;
  Object? _loadError;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _drawCountController.dispose();
    _levelCountController.dispose();
    _seedController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final catalogFuture =
          (widget.loadCatalog ?? const CardCatalogLoader().load)();
      final tremorFuture =
          (widget.loadTremorTable ?? const TremorTableLoader().load)();
      final catalog = await catalogFuture;
      final tremorTable = await tremorFuture;
      if (!mounted) return;
      setState(() {
        _catalog = catalog;
        _tremorTable = tremorTable;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _loadError = error);
    }
  }

  int get _maxDrawCount =>
      _catalog?.tarot.length ?? CardCatalog.tarotCardCount;

  int get _maxLevelCount {
    final x = int.tryParse(_drawCountController.text.trim()) ?? 3;
    return maxLevelCount(x);
  }

  void _randomizeSeed() {
    _seedController.text = '${math.Random().nextInt(1 << 31)}';
  }

  void _applyCreativePrefill() {
    final catalog = _catalog;
    final suggestion = const CreativePrefillGenerator().generate(
      maxDrawCount: catalog?.tarot.length ?? CardCatalog.tarotCardCount,
    );
    setState(() {
      _nameController.text = suggestion.name;
      _drawCountController.text = '${suggestion.drawCountX}';
      _levelCountController.text = '${suggestion.levelCount}';
      _sizeMode = suggestion.sizeMode;
      _fixedSize = suggestion.fixedSize;
      _difficulty = suggestion.difficulty;
      _seedController.text = '${suggestion.seed}';
    });
  }

  void _generate() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final catalog = _catalog;
    final tremorTable = _tremorTable;
    if (catalog == null || tremorTable == null) return;

    final seedText = _seedController.text.trim();
    final seed = seedText.isEmpty
        ? math.Random().nextInt(1 << 31)
        : int.parse(seedText);

    final config = MegadungeonConfig(
      name: _nameController.text.trim(),
      drawCountX: int.parse(_drawCountController.text.trim()),
      levelCount: int.parse(_levelCountController.text.trim()),
      sizeMode: _sizeMode,
      fixedSize: _fixedSize,
      difficulty: _difficulty,
    );
    final dungeon = MegadungeonGenerator(random: math.Random(seed))
        .generate(catalog, config, tremorTable: tremorTable);

    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => DungeonViewScreen(dungeon: dungeon, seed: seed),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Megadungeon-Generator')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _statusBanner(),
            OutlinedButton.icon(
              key: const Key('surpriseButton'),
              onPressed: _applyCreativePrefill,
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Überrasch mich'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('nameField'),
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name des Megadungeons',
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Bitte einen Namen eingeben'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('drawCountField'),
              controller: _drawCountController,
              decoration: InputDecoration(
                labelText: 'Tarotkarten (X)',
                helperText: '3–$_maxDrawCount',
                border: const OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => setState(() {}),
              validator: (value) {
                final parsed = int.tryParse(value?.trim() ?? '');
                if (parsed == null) return 'Bitte eine Zahl eingeben';
                if (parsed < 3 || parsed > _maxDrawCount) {
                  return 'X muss zwischen 3 und $_maxDrawCount liegen';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('levelCountField'),
              controller: _levelCountController,
              decoration: InputDecoration(
                labelText: 'Ebenenanzahl (E)',
                helperText: '3–$_maxLevelCount',
                border: const OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (value) {
                final parsed = int.tryParse(value?.trim() ?? '');
                if (parsed == null) return 'Bitte eine Zahl eingeben';
                if (parsed < 3 || parsed > _maxLevelCount) {
                  return 'E muss zwischen 3 und $_maxLevelCount liegen';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),
            _sectionLabel('Dungeongröße (G)'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final mode in SizeMode.values)
                  ChoiceChip(
                    label: Text(mode.label),
                    selected: _sizeMode == mode,
                    onSelected: (_) => setState(() => _sizeMode = mode),
                  ),
              ],
            ),
            if (_sizeMode == SizeMode.fixed) ...[
              const SizedBox(height: 12),
              _sizeSlider(),
            ],
            const SizedBox(height: 24),
            _sectionLabel('Schwierigkeit (S)'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final d in Difficulty.values)
                  ChoiceChip(
                    label: Text('${d.value} – ${d.label}'),
                    selected: _difficulty == d,
                    onSelected: (_) => setState(() => _difficulty = d),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            TextFormField(
              key: const Key('seedField'),
              controller: _seedController,
              decoration: InputDecoration(
                labelText: 'Seed (optional)',
                helperText: 'Für reproduzierbare Ergebnisse',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  tooltip: 'Zufälliger Seed',
                  icon: const Icon(Icons.casino),
                  onPressed: _randomizeSeed,
                ),
              ),
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) return null;
                return int.tryParse(text) == null
                    ? 'Bitte eine Zahl eingeben'
                    : null;
              },
            ),
            const SizedBox(height: 32),
            FilledButton.icon(
              key: const Key('generateButton'),
              onPressed:
                  (_catalog == null || _tremorTable == null) ? null : _generate,
              icon: const Icon(Icons.castle),
              label: const Text('Generieren'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionLabel(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text, style: Theme.of(context).textTheme.titleSmall),
      );

  Widget _statusBanner() {
    if (_loadError != null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Text(
          'Daten konnten nicht geladen werden: $_loadError',
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      );
    }
    if (_catalog == null || _tremorTable == null) {
      return const Padding(
        padding: EdgeInsets.only(bottom: 16),
        child: Text('Daten werden geladen …'),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _sizeSlider() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Feste Größe: G = $_fixedSize'),
        Slider(
          key: const Key('fixedSizeSlider'),
          value: _fixedSize.toDouble(),
          min: 2,
          max: 12,
          divisions: 10,
          label: '$_fixedSize',
          onChanged: (value) => setState(() => _fixedSize = value.round()),
        ),
      ],
    );
  }
}