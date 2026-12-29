import 'dart:async';
import 'dart:convert';
import 'package:pyro_sync_protocol/pyro_sync_protocol.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// SharedPreferences local config adapter implementing [SyncDataAdapter].
class SharedPrefsCloudSyncAdapter
    implements SyncDataAdapter<Map<String, dynamic>> {
  final List<String> keys;
  final StreamController<Map<String, dynamic>> _changesController =
      StreamController<Map<String, dynamic>>.broadcast();

  SharedPrefsCloudSyncAdapter({
    this.keys = const ['user_config'],
  });

  @override
  SyncModuleToken get moduleToken =>
      const SyncModuleToken('shared_prefs_config');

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
          '_key': entry.key,
          ...row,
        });
      }
    }
    return items;
  }

  @override
  Future<void> overwriteAll(List<dynamic> items) async {
    final grouped = <String, List<Map<String, dynamic>>>{};
    for (final raw in items) {
      if (raw is! Map) continue;
      final map = Map<String, dynamic>.from(raw);
      final key = map.remove('_key') as String?;
      if (key != null && keys.contains(key)) {
        grouped.putIfAbsent(key, () => <Map<String, dynamic>>[]).add(map);
      }
    }
    await importTables(grouped, clearBeforeInsert: true);
  }

  @override
  Stream<Map<String, dynamic>> watchChanges() => _changesController.stream;

  @override
  Future<void> upsert(Map<String, dynamic> item) async {
    final map = Map<String, dynamic>.from(item);
    final key = map.remove('_key') as String?;
    if (key == null || !keys.contains(key)) return;

    await importTables({
      key: [map],
    }, clearBeforeInsert: false);
  }

  @override
  Map<String, dynamic> toJson(Map<String, dynamic> item) =>
      Map<String, dynamic>.from(item);

  @override
  Map<String, dynamic> fromJson(Map<String, dynamic> json) =>
      Map<String, dynamic>.from(json);

  Future<Map<String, List<Map<String, dynamic>>>> exportAllTables({
    List<String>? includeTables,
    List<String>? excludeTables,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final map = <String, List<Map<String, dynamic>>>{};

    for (final key in keys) {
      if (includeTables != null && !includeTables.contains(key)) continue;
      if (excludeTables != null && excludeTables.contains(key)) continue;

      final value = prefs.getString(key);
      if (value != null) {
        try {
          final decoded = jsonDecode(value);
          if (decoded is Map<String, dynamic>) {
            map[key] = [decoded];
          } else {
            map[key] = [
              {'value': decoded},
            ];
          }
        } catch (_) {
          map[key] = [
            {'value': value},
          ];
        }
      }
    }
    return map;
  }

  Future<void> importTables(
    Map<String, List<Map<String, dynamic>>> data, {
    bool clearBeforeInsert = true,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    for (final key in keys) {
      if (data.containsKey(key)) {
        final list = data[key]!;
        if (list.isNotEmpty) {
          final first = list.first;
          if (first.containsKey('value') && first.length == 1) {
            final val = first['value'];
            if (val is String) {
              await prefs.setString(key, val);
            } else {
              await prefs.setString(key, jsonEncode(val));
            }
          } else {
            await prefs.setString(key, jsonEncode(first));
          }
          _changesController.add(<String, dynamic>{
            '_key': key,
            ...first,
          });
        } else if (clearBeforeInsert) {
          await prefs.remove(key);
          _changesController.add(<String, dynamic>{'_key': key});
        }
      }
    }
  }
}
