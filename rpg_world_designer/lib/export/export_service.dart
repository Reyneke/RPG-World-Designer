// Export-Service: Exporte über den nativen Dateidialog speichern.

import 'dart:convert';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';

/// Speichert Exporte (Markdown/JSON/PDF) über den nativen „Speichern unter“-Dialog.
class ExportService {
  const ExportService();

  /// true, wenn der native Speichern-Dialog verfügbar ist (Desktop).
  static bool get canSaveToFile =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.macOS ||
          defaultTargetPlatform == TargetPlatform.linux);

  /// Speichert Text (UTF-8) und liefert den Pfad oder null bei Abbruch.
  Future<String?> saveText({
    required String suggestedName,
    required String content,
    required String extension,
    String mimeType = 'text/plain',
  }) {
    return saveBytes(
      suggestedName: suggestedName,
      bytes: Uint8List.fromList(utf8.encode(content)),
      extension: extension,
      mimeType: mimeType,
    );
  }

  /// Speichert Bytes und liefert den Pfad oder null bei Abbruch.
  Future<String?> saveBytes({
    required String suggestedName,
    required Uint8List bytes,
    required String extension,
    required String mimeType,
  }) async {
    final ext = extension.replaceFirst('.', '');
    final location = await getSaveLocation(
      suggestedName: suggestedName,
      acceptedTypeGroups: [
        XTypeGroup(label: ext.toUpperCase(), extensions: [ext]),
      ],
    );
    if (location == null) return null; // Vom Nutzer abgebrochen.
    final file = XFile.fromData(bytes, mimeType: mimeType, name: suggestedName);
    await file.saveTo(location.path);
    return location.path;
  }
}
