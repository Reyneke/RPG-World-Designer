// Widget-Tests für Eingabemaske und Ergebnisanzeige.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rpg_world_designer/data/card_catalog.dart';
import 'package:rpg_world_designer/screens/generator_screen.dart';

CardCatalog _catalog() => const CardCatalog(
      tarot: [
        TarotCardEntry(value: 1, name: 'Fool'),
        TarotCardEntry(value: 2, name: 'Magician'),
        TarotCardEntry(value: 3, name: 'Priestess'),
        TarotCardEntry(value: 4, name: 'Empress'),
        TarotCardEntry(value: 5, name: 'Emperor'),
      ],
      dungeon: [],
    );

Future<void> _pumpGenerator(WidgetTester tester) async {
  // Hoher Viewport, damit auch der Generieren-Button (unten im Formular)
  // ohne Scrollen gebaut und gefunden wird.
  await tester.binding.setSurfaceSize(const Size(800, 2400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    home: GeneratorScreen(loadCatalog: () async => _catalog()),
  ));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Eingabemaske zeigt Name/X/G/S/Seed', (tester) async {
    await _pumpGenerator(tester);

    expect(find.text('Megadungeon-Generator'), findsOneWidget);
    expect(find.byKey(const Key('nameField')), findsOneWidget);
    expect(find.byKey(const Key('drawCountField')), findsOneWidget);
    expect(find.byKey(const Key('levelCountField')), findsOneWidget);
    expect(find.byKey(const Key('seedField')), findsOneWidget);
    expect(find.byKey(const Key('generateButton')), findsOneWidget);
  });

  testWidgets('Ebenenanzahl E wird validiert', (tester) async {
    await _pumpGenerator(tester);

    await tester.enterText(find.byKey(const Key('drawCountField')), '3');
    await tester.enterText(find.byKey(const Key('levelCountField')), '4');
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('generateButton')));
    await tester.pumpAndSettle();

    expect(find.text('E muss zwischen 3 und 3 liegen'), findsOneWidget);
  });

  testWidgets('Generieren navigiert zur Ergebnisanzeige', (tester) async {
    await _pumpGenerator(tester);

    await tester.enterText(find.byKey(const Key('nameField')), 'Testdungeon');
    await tester.enterText(find.byKey(const Key('drawCountField')), '3');
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('generateButton')));
    await tester.pumpAndSettle();

    expect(find.text('Testdungeon'), findsWidgets);
    expect(find.text('Ebene 1'), findsOneWidget);
  });

  testWidgets('Überrasch mich füllt Name und Seed und generiert',
      (tester) async {
    await _pumpGenerator(tester);

    await tester.tap(find.byKey(const Key('surpriseButton')));
    await tester.pumpAndSettle();

    final nameField =
        tester.widget<TextFormField>(find.byKey(const Key('nameField')));
    final seedField =
        tester.widget<TextFormField>(find.byKey(const Key('seedField')));
    expect(nameField.controller!.text, isNotEmpty);
    expect(nameField.controller!.text, isNot('Mein Megadungeon'));
    expect(seedField.controller!.text, isNotEmpty);

    await tester.tap(find.byKey(const Key('generateButton')));
    await tester.pumpAndSettle();

    expect(find.text('Ebene 1'), findsOneWidget);
  });
}