import 'dart:io';
import 'package:isar_community/isar.dart';
import 'package:cloud_sync_package/interfaces/cloud_sync_database.dart';
import '../models/isar_plugin_model.dart';
import '../models/isar_wallpaper_model.dart';
import '../models/isar_collection_model.dart';

class IsarCloudSyncAdapter implements CloudSyncDatabase {
  final Isar isar;

  IsarCloudSyncAdapter(this.isar);

  @override
  Future<List<List<Map<String, dynamic>>>> exportJson() async {
    final plugins = await isar.isarPluginModels.where().exportJson();
    final wallpapers = await isar.isarWallpaperModels.where().exportJson();
    final collections = await isar.isarCollectionModels.where().exportJson();
    return [plugins, wallpapers, collections];
  }

  @override
  Future<void> importJson(List<List<Map<String, dynamic>>> collections) async {
    await isar.writeTxn(() async {
      await isar.isarPluginModels.clear();
      await isar.isarWallpaperModels.clear();
      await isar.isarCollectionModels.clear();
      if (collections.isNotEmpty)
        await isar.isarPluginModels.importJson(collections[0]);
      if (collections.length > 1)
        await isar.isarWallpaperModels.importJson(collections[1]);
      if (collections.length > 2)
        await isar.isarCollectionModels.importJson(collections[2]);
    });
  }

  @override
  Future<List<Map<String, dynamic>>> getAllRules() async {
    // Mapping 'Rules' to 'Collections' or generic data for now,
    // but BackupRestoreService seems to use this for specific rule tables.
    // For Aura Wallpaper, we might map this to Plugin configurations or similar.
    // Returning empty or just plugins.
    return await isar.isarPluginModels.where().exportJson();
  }

  @override
  Future<void> clearRules() async {
    await isar.writeTxn(() async {
      await isar.isarPluginModels.clear();
    });
  }

  @override
  Future<void> putRules(List<Map<String, dynamic>> rules) async {
    await isar.writeTxn(() async {
      await isar.isarPluginModels.importJson(rules);
    });
  }

  @override
  Future<void> customStatement(String statement) async {
    // Isar doesn't support generic SQL statements in the same way SQLite does.
    // VACUUM INTO is SQLite specific.
    // For Isar, we use copyToFile.
    throw UnimplementedError('Isar does not support custom SQL statements');
  }

  @override
  Future<void> createDatabaseSnapshot(String destinationPath) async {
    // Remove if exists
    final file = File(destinationPath);
    if (await file.exists()) {
      await file.delete();
    }
    await isar.copyToFile(destinationPath);
  }

  @override
  Future<void> restoreDatabaseSnapshot(String sourcePath) async {
    // Isar restoration typically involves closing the Isar instance,
    // replacing the file, and re-opening.
    // Since this adapter holds an open instance, it's tricky.
    // Best effort: Validate file exists.
    // The actual replacement implies restarting the app or re-initializing Isar.
    throw UnimplementedError(
        'Hot restore of Isar database snapshot is not supported. Please restart app after replacing files.');
  }

  @override
  Future<Map<String, List<Map<String, dynamic>>>> exportAllTables({
    List<String>? includeTables,
    List<String>? excludeTables,
  }) async {
    final map = <String, List<Map<String, dynamic>>>{};
    map['plugin'] = await isar.isarPluginModels.where().exportJson();
    map['wallpaper'] = await isar.isarWallpaperModels.where().exportJson();
    map['collection'] = await isar.isarCollectionModels.where().exportJson();
    return map;
  }

  @override
  Future<void> importTables(
    Map<String, List<Map<String, dynamic>>> data, {
    bool clearBeforeInsert = true,
  }) async {
    await isar.writeTxn(() async {
      if (data.containsKey('plugin')) {
        if (clearBeforeInsert) await isar.isarPluginModels.clear();
        await isar.isarPluginModels.importJson(data['plugin']!);
      }
      if (data.containsKey('wallpaper')) {
        if (clearBeforeInsert) await isar.isarWallpaperModels.clear();
        await isar.isarWallpaperModels.importJson(data['wallpaper']!);
      }
      if (data.containsKey('collection')) {
        if (clearBeforeInsert) await isar.isarCollectionModels.clear();
        await isar.isarCollectionModels.importJson(data['collection']!);
      }
    });
  }
}
