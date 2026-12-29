import 'dart:async';
import 'dart:io';
import 'package:isar_community/isar.dart';
import 'package:pyro_sync_protocol/pyro_sync_protocol.dart';
import '../models/isar_plugin_model.dart';
import '../models/isar_wallpaper_model.dart';
import '../models/isar_collection_model.dart';

/// Isar local database adapter implementing [SyncDataAdapter].
class IsarCloudSyncAdapter implements SyncDataAdapter<Map<String, dynamic>> {
  final Isar isar;

  IsarCloudSyncAdapter(this.isar);

  @override
  SyncModuleToken get moduleToken => const SyncModuleToken('isar_local_db');

  @override
  String get moduleId => moduleToken.id;

  @override
  String get providerId => moduleId;

  @override
  Future<List<Map<String, dynamic>>> readAll() async {
    final tables = await exportAllTables();
    final items = <Map<String, dynamic>>[];
    for (final entry in tables.entries) {
      for (final row in entry.value) {
        items.add(<String, dynamic>{
          '_table': entry.key,
          ...row,
        });
      }
    }
    return items;
  }

  @override
  Future<void> overwriteAll(List<dynamic> items) async {
    final grouped = <String, List<Map<String, dynamic>>>{
      'plugin': <Map<String, dynamic>>[],
      'wallpaper': <Map<String, dynamic>>[],
      'collection': <Map<String, dynamic>>[],
    };

    for (final raw in items) {
      if (raw is! Map) continue;
      final map = Map<String, dynamic>.from(raw);
      final table = map.remove('_table') as String?;
      if (table != null && grouped.containsKey(table)) {
        grouped[table]!.add(map);
      }
    }

    await importTables(grouped, clearBeforeInsert: true);
  }

  @override
  Stream<Map<String, dynamic>> watchChanges() {
    final subscriptions = <StreamSubscription<void>>[];
    late final StreamController<Map<String, dynamic>> controller;

    void emitTable(String table) {
      controller.add(<String, dynamic>{
        '_table': table,
        'updatedAt': DateTime.now().toIso8601String(),
      });
    }

    controller = StreamController<Map<String, dynamic>>.broadcast(
      onListen: () {
        subscriptions.add(
          isar.isarPluginModels.watchLazy().listen((_) => emitTable('plugin')),
        );
        subscriptions.add(
          isar.isarWallpaperModels
              .watchLazy()
              .listen((_) => emitTable('wallpaper')),
        );
        subscriptions.add(
          isar.isarCollectionModels
              .watchLazy()
              .listen((_) => emitTable('collection')),
        );
      },
      onCancel: () async {
        for (final sub in subscriptions) {
          await sub.cancel();
        }
        subscriptions.clear();
      },
    );

    return controller.stream;
  }

  @override
  Future<void> upsert(Map<String, dynamic> item) async {
    final map = Map<String, dynamic>.from(item);
    final table = map.remove('_table') as String?;
    if (table == null) return;

    await isar.writeTxn(() async {
      switch (table) {
        case 'plugin':
          await isar.isarPluginModels.importJson([map]);
          break;
        case 'wallpaper':
          await isar.isarWallpaperModels.importJson([map]);
          break;
        case 'collection':
          await isar.isarCollectionModels.importJson([map]);
          break;
      }
    });
  }

  @override
  Map<String, dynamic> toJson(Map<String, dynamic> item) =>
      Map<String, dynamic>.from(item);

  @override
  Map<String, dynamic> fromJson(Map<String, dynamic> json) =>
      Map<String, dynamic>.from(json);

  Future<void> createDatabaseSnapshot(String destinationPath) async {
    final file = File(destinationPath);
    if (await file.exists()) {
      await file.delete();
    }
    await isar.copyToFile(destinationPath);
  }

  Future<Map<String, List<Map<String, dynamic>>>> exportAllTables({
    List<String>? includeTables,
    List<String>? excludeTables,
  }) async {
    final map = <String, List<Map<String, dynamic>>>{};

    bool shouldInclude(String name) {
      if (includeTables != null && !includeTables.contains(name)) return false;
      if (excludeTables != null && excludeTables.contains(name)) return false;
      return true;
    }

    if (shouldInclude('plugin')) {
      map['plugin'] = await isar.isarPluginModels.where().exportJson();
    }
    if (shouldInclude('wallpaper')) {
      map['wallpaper'] = await isar.isarWallpaperModels.where().exportJson();
    }
    if (shouldInclude('collection')) {
      map['collection'] = await isar.isarCollectionModels.where().exportJson();
    }
    return map;
  }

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
