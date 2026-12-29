import 'dart:convert';
import 'package:cloud_sync_package/interfaces/cloud_sync_database.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefsCloudSyncAdapter implements CloudSyncDatabase {
  final List<String> keys;

  SharedPrefsCloudSyncAdapter({
    this.keys = const ['user_config'],
  });

  @override
  Future<List<List<Map<String, dynamic>>>> exportJson() async {
    // Legacy support common in the package
    final result = await exportAllTables();
    return result.values.toList();
  }

  @override
  Future<void> importJson(List<List<Map<String, dynamic>>> collections) async {
    // Map back to our keys if possible, but importTables is preferred
    if (collections.isNotEmpty) {
      final data = <String, List<Map<String, dynamic>>>{};
      for (var i = 0; i < collections.length && i < keys.length; i++) {
        data[keys[i]] = collections[i];
      }
      await importTables(data);
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getAllRules() async {
    return [];
  }

  @override
  Future<void> clearRules() async {}

  @override
  Future<void> putRules(List<Map<String, dynamic>> rules) async {}

  @override
  Future<void> customStatement(String statement) async {}

  @override
  Future<void> createDatabaseSnapshot(String destinationPath) async {}

  @override
  Future<void> restoreDatabaseSnapshot(String sourcePath) async {}

  @override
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
            // If it's just a string or other, wrap it
            map[key] = [
              {'value': decoded}
            ];
          }
        } catch (e) {
          // If not JSON, save as raw value map
          map[key] = [
            {'value': value}
          ];
        }
      }
    }
    return map;
  }

  @override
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
            }
          } else {
            await prefs.setString(key, jsonEncode(first));
          }
        } else if (clearBeforeInsert) {
          await prefs.remove(key);
        }
      }
    }
  }
}
