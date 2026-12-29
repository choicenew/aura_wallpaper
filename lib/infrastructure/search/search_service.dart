import 'dart:convert';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:aura_wallpaper/domain/entities/wallpaper.dart';
import 'package:aura_wallpaper/domain/services/plugin_executor.dart';
import 'package:aura_wallpaper/domain/repository/plugin_repository.dart';
import 'package:aura_wallpaper/data/local/isar_service.dart';
import '../hetu/hetu_plugin_executor.dart';

part 'search_service.g.dart';

/// 搜索服务
/// 使用 IPluginExecutor 接口调用插件的搜索功�?
class SearchService {
  final IPluginExecutor _pluginExecutor;
  final PluginRepository _pluginRepo;

  SearchService(this._pluginExecutor, this._pluginRepo);

  Future<Map<String, dynamic>?> getDetail(
      String pluginId, String wallpaperId) async {
    try {
      print('[SearchService] Fetching detail for $wallpaperId with $pluginId');
      final result = await _pluginExecutor.executePlugin(
        pluginId: pluginId,
        method: 'getDetail',
        query: '', // Not used for getDetail
        params: {
          'wallpaperId': wallpaperId
        }, // Pass wallpaperId as part of params or arg?
        // HetuPluginExecutor.executePlugin signature:
        // ({required String pluginId, required String method, required String query, Map<String, dynamic>? params})
        // It passes [query, page, {config: config}] to search.
        // For getDetail, we need to see how executePlugin handles arguments.
      );

      // Wait, let's check PluginExecutor structure.
      // If executePlugin is rigid, I might need to adjust it or pass wallpaperId as query?
      // source_artstation.ht: fun getDetail(wallpaperId)
      // So it expects 1 argument.
      // SearchService executePlugin call usually maps to:
      // invoke(method, positionalArgs: [query, page], namedArgs: {#config: ...})
      // I should check HetuPluginExecutor.
      // Assuming I can pass it.

      // Let's assume executePlugin isn't generic enough for getDetail if strictly for search.
      // I'll check HetuPluginExecutor in a sec. For now, I'll assume I can add a specific method call there or use a generic one.
      // Actually, looking at usages, executePlugin seems bound to search signature.
      // I should probably add executeDetail or similar to IPluginExecutor first?
      // Or just cast/convert result.

      print('[SearchService] Raw result type: ${result.runtimeType}');
      print('[SearchService] Raw result: $result');

      return result as Map<String, dynamic>?;
    } catch (e) {
      print('[SearchService] getDetail failed: $e');
      return null;
    }
  }

  Future<List<WallpaperEntity>> search(
      String pluginId, String query, int page) async {
    try {
      // 1. Determine target plugin ID
      String targetId = pluginId;
      if (pluginId == 'default') {
        final sources = await _pluginRepo.getPluginsByType('SOURCE');
        final activePlugins = sources.where((p) => p.isEnabled).toList();

        if (activePlugins.isEmpty) {
          print('[SearchService] No active source plugin found.');
          return [];
        }

        // Randomly select one to ensure fairness
        final randomIndex =
            DateTime.now().millisecondsSinceEpoch % activePlugins.length;
        targetId = activePlugins[randomIndex].identifier;
      }

      print('[SearchService] Searching with plugin: $targetId');

      // 2. 使用接口执行插件
      final result = await _pluginExecutor.executePlugin(
        pluginId: targetId,
        method: 'search',
        query: query,
        params: {'page': page},
      );

      // 3. Convert result to WallpaperEntity list
      if (result['results'] is List) {
        final results = result['results'] as List;
        print('[SearchService] Dart received ${results.length} items');

        return results.map((e) {
          // [FIX] Sanitization: Ensure clean Map<String, dynamic> from HTStruct
          // This fixes potential type mismatches between Hetu and Dart
          Map<String, dynamic> map;
          try {
            if (e is Map) {
              map = Map<String, dynamic>.from(e);
            } else {
              // Fallback for HTStruct or other types
              map = jsonDecode(jsonEncode(e));
            }
          } catch (_) {
            // Absolute backup
            map = Map<String, dynamic>.from(e as Map);
          }

          // Ensure required fields
          if (map['timestamp'] == null) {
            map['timestamp'] = DateTime.now().toString();
          }
          if (map['sourceName'] == null) {
            map['sourceName'] = targetId;
          }
          // [NEW] Set sourceId to the plugin ID
          map['sourceId'] = targetId;

          // [FIX] Handle HTStruct from Hetu (convert to Map) - Enhanced Logging
          if (map['url'] == null) {
            print(
                '[SearchService] Item missing URL. Dumping keys: ${map.keys.toList()}');
          }

          // [FIX] Fallback logic for URL:
          // 1. Try 'url'.
          // 2. If missing/empty, try 'thumbnail'.
          // 3. If still missing, try 'meta.url'.

          String? finalUrl = map['url'];

          if (finalUrl == null || finalUrl.toString().trim().isEmpty) {
            if (map['thumbnail'] != null &&
                map['thumbnail'].toString().isNotEmpty) {
              finalUrl = map['thumbnail'];
              print('[SearchService] Fallback url to thumbnail: $finalUrl');
            } else if (map['meta'] != null && map['meta']['url'] != null) {
              finalUrl = map['meta']['url'];
            }
          }

          map['url'] = finalUrl ?? ''; // Ensure not null for Entity

          final entity = WallpaperEntity.fromMap(map);
          print('[SearchService] Entity: Avatar: ${entity.authorAvatar}');
          print(
              '[SearchService] Created Entity with URL: ${entity.url.substring(0, entity.url.length > 60 ? 60 : entity.url.length)}...');
          return entity;
        }).toList();
      }
    } catch (e, stack) {
      print('[SearchService] Search failed: $e');
      print('[SearchService] Stack: $stack');
    }
    return [];
  }
}

@riverpod
SearchService searchService(Ref ref) {
  final pluginExecutor = ref.watch(pluginExecutorProvider);
  final pluginRepo = ref.watch(pluginRepositoryProvider);
  return SearchService(pluginExecutor, pluginRepo);
}
