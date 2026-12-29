import 'package:cloud_sync_package/interfaces/cloud_sync_database.dart';

class CompositeCloudSyncAdapter implements CloudSyncDatabase {
  final List<CloudSyncDatabase> adapters;

  CompositeCloudSyncAdapter(this.adapters);

  @override
  Future<List<List<Map<String, dynamic>>>> exportJson() async {
    final all = <List<Map<String, dynamic>>>[];
    for (final adapter in adapters) {
      final export = await adapter.exportJson();
      all.addAll(export);
    }
    return all;
  }

  @override
  Future<void> importJson(List<List<Map<String, dynamic>>> collections) async {
    // This is ambiguous for a composite, so we rely on importTables which is more explicit
    for (final adapter in adapters) {
      await adapter.importJson(collections);
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getAllRules() async {
    final all = <Map<String, dynamic>>[];
    for (final adapter in adapters) {
      all.addAll(await adapter.getAllRules());
    }
    return all;
  }

  @override
  Future<void> clearRules() async {
    for (final adapter in adapters) {
      await adapter.clearRules();
    }
  }

  @override
  Future<void> putRules(List<Map<String, dynamic>> rules) async {
    for (final adapter in adapters) {
      await adapter.putRules(rules);
    }
  }

  @override
  Future<void> customStatement(String statement) async {
    for (final adapter in adapters) {
      try {
        await adapter.customStatement(statement);
      } catch (e) {
        // Log or ignore if some adapters don't support it
      }
    }
  }

  @override
  Future<void> createDatabaseSnapshot(String destinationPath) async {
    // Snapshots are typically database-specific.
    // Usually only the primary (Isar) adapter will handle this.
    if (adapters.isNotEmpty) {
      await adapters.first.createDatabaseSnapshot(destinationPath);
    }
  }

  @override
  Future<void> restoreDatabaseSnapshot(String sourcePath) async {
    if (adapters.isNotEmpty) {
      await adapters.first.restoreDatabaseSnapshot(sourcePath);
    }
  }

  @override
  Future<Map<String, List<Map<String, dynamic>>>> exportAllTables({
    List<String>? includeTables,
    List<String>? excludeTables,
  }) async {
    final merged = <String, List<Map<String, dynamic>>>{};
    for (final adapter in adapters) {
      final tables = await adapter.exportAllTables(
        includeTables: includeTables,
        excludeTables: excludeTables,
      );
      merged.addAll(tables);
    }
    return merged;
  }

  @override
  Future<void> importTables(
    Map<String, List<Map<String, dynamic>>> data, {
    bool clearBeforeInsert = true,
  }) async {
    for (final adapter in adapters) {
      await adapter.importTables(data, clearBeforeInsert: clearBeforeInsert);
    }
  }
}
