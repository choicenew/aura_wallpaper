import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:aura_wallpaper/domain/entities/wallpaper.dart';
import 'package:aura_wallpaper/domain/services/plugin_executor.dart';
import 'package:aura_wallpaper/domain/repository/plugin_repository.dart';
import 'package:aura_wallpaper/data/local/isar_service.dart';
import '../js/js_plugin_executor.dart';

part 'search_service.g.dart';

/// Search service delegating plugin search and detail calls to [IPluginExecutor].
class SearchService {
  final IPluginExecutor _pluginExecutor;
  final PluginRepository _pluginRepo;

  SearchService(this._pluginExecutor, this._pluginRepo);

  Future<Map<String, dynamic>?> getDetail(
      String pluginId, String wallpaperId) async {
    try {
      debugPrint(
          '[SearchService] Fetching detail for $wallpaperId with $pluginId');
      final result = await _pluginExecutor.executePlugin(
        pluginId: pluginId,
        method: 'getDetail',
        query: '',
        params: {'wallpaperId': wallpaperId},
      );

      debugPrint('[SearchService] Raw result type: ${result.runtimeType}');
      debugPrint('[SearchService] Raw result: $result');

      return result;
    } catch (e) {
      debugPrint('[SearchService] getDetail failed: $e');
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
          debugPrint('[SearchService] No active source plugin found.');
          return [];
        }

        final randomIndex =
            DateTime.now().millisecondsSinceEpoch % activePlugins.length;
        targetId = activePlugins[randomIndex].identifier;
      }

      debugPrint('[SearchService] Searching with plugin: $targetId');

      // 2. Execute plugin via JS executor interface
      final result = await _pluginExecutor.executePlugin(
        pluginId: targetId,
        method: 'search',
        query: query,
        params: {'page': page},
      );

      // 3. Convert result items to WallpaperEntity list
      if (result['results'] is List) {
        final results = result['results'] as List;
        debugPrint('[SearchService] Dart received ${results.length} items');

        return results.map((e) {
          final Map<String, dynamic> map;
          if (e is Map) {
            map = Map<String, dynamic>.from(e);
          } else {
            map = Map<String, dynamic>.from(jsonDecode(jsonEncode(e)) as Map);
          }

          // Ensure required fields
          map['timestamp'] ??= DateTime.now().toIso8601String();
          map['sourceName'] ??= targetId;
          map['sourceId'] = targetId;

          // Resolve URL from common field names returned by JS plugins / MediaEntity
          String? finalUrl = map['url']?.toString();
          if (finalUrl == null || finalUrl.trim().isEmpty) {
            finalUrl = map['contentUrl']?.toString();
          }
          if (finalUrl == null || finalUrl.trim().isEmpty) {
            final thumb = (map['thumbnail'] ?? map['thumbUrl'] ?? map['coverUrl'])
                ?.toString();
            if (thumb != null && thumb.isNotEmpty) {
              finalUrl = thumb;
              debugPrint('[SearchService] Fallback url to thumbnail: $finalUrl');
            } else if (map['meta'] is Map &&
                (map['meta'] as Map)['url'] != null) {
              finalUrl = (map['meta'] as Map)['url'].toString();
            }
          }

          if (finalUrl == null || finalUrl.trim().isEmpty) {
            debugPrint(
                '[SearchService] Item missing URL. Dumping keys: ${map.keys.toList()}');
          }

          map['url'] = finalUrl ?? '';

          final entity = WallpaperEntityCodec.fromMap(map);
          debugPrint('[SearchService] Entity: Avatar: ${entity.authorAvatar}');
          debugPrint(
              '[SearchService] Created Entity with URL: ${entity.url.substring(0, entity.url.length > 60 ? 60 : entity.url.length)}...');
          return entity;
        }).toList();
      }
    } catch (e, stack) {
      debugPrint('[SearchService] Search failed: $e');
      debugPrint('[SearchService] Stack: $stack');
    }
    return [];
  }
}

@riverpod
SearchService searchService(Ref ref) {
  final pluginExecutor = ref.watch(jsPluginExecutorProvider);
  final pluginRepo = ref.watch(pluginRepositoryProvider);
  return SearchService(pluginExecutor, pluginRepo);
}
