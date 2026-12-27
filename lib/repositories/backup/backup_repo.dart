/// Export and import of all data as versioned JSON.
abstract interface class BackupRepo {
  Future<String> export();

  /// Replaces all data. Throws `InvalidInputException` for a file that is
  /// not a valid backup; then nothing changes.
  Future<void> import(String json);
}
