import 'dart:typed_data';

/// Where the app keeps its own backups: a private folder, or the browser's storage for the site.
abstract interface class BackupSaver {
  /// Each file's name and size in bytes.
  Future<Map<String, int>> files();

  /// Whole or not at all.
  Future<void> write(String name, Uint8List bytes);

  Future<Uint8List> read(String name);

  Future<void> delete(String name);

  Future<void> deleteAll();
}
