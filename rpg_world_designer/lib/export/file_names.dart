// Hilfsfunktionen für Export-Dateinamen.

/// Bereinigt einen Namen zu einem sicheren Dateinamen (ohne Endung).
String sanitizeFileName(String raw) {
  final name = raw
      .replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1F]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  return name.isEmpty ? 'megadungeon' : name;
}

/// Baut einen vorgeschlagenen Export-Dateinamen inkl. Erweiterung.
String suggestExportFileName(String dungeonName, String extension) {
  final base = sanitizeFileName(dungeonName);
  final ext = extension.startsWith('.') ? extension : '.$extension';
  return '$base$ext';
}
