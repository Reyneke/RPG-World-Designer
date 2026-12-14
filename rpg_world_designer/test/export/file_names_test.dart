import 'package:flutter_test/flutter_test.dart';
import 'package:rpg_world_designer/export/file_names.dart';

void main() {
  test('bereinigt illegale Zeichen', () {
    expect(suggestExportFileName('a/b:c*d?e', 'md'), 'a b c d e.md');
  });

  test('Fallback bei leerem Namen', () {
    expect(suggestExportFileName('   ', 'json'), 'megadungeon.json');
  });

  test('ergänzt Punkt vor der Endung', () {
    expect(suggestExportFileName('Dungeon', '.pdf'), 'Dungeon.pdf');
  });
}
