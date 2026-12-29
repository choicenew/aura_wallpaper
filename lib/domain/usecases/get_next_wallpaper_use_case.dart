import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../entities/wallpaper.dart';
import '../repository/plugin_repository.dart';
// import '../services/plugin_executor.dart'; // [Refactor] Removed direct executor
import '../services/strategy_provider.dart';
// Riverpod 3 代码生成�?Provider
// import 'package:aura_wallpaper/infrastructure/hetu/hetu_plugin_executor.dart'; // [Refactor] Removed
import 'package:aura_wallpaper/infrastructure/strategy/strategy_provider_adapter.dart';
import 'package:aura_wallpaper/data/local/isar_service.dart';
import '../../infrastructure/services/plugin_service.dart'; // [Refactor] Added Service
import '../repository/collection_repository.dart'; // [New]

final getNextWallpaperUseCaseProvider =
    Provider<GetNextWallpaperUseCase>((ref) {
  final pluginRepo = ref.watch(pluginRepositoryProvider);
  // [Refactor] Use PluginService for Caching/Locking
  final pluginService = ref.watch(pluginServiceProvider);
  final strategyProvider = ref.watch(strategyProviderProvider);
  final collectionRepo = ref.watch(collectionRepositoryProvider); // [New]
  return GetNextWallpaperUseCase(
      pluginRepo, pluginService, strategyProvider, collectionRepo);
});

/// 获取下一张壁纸的用例
///
/// 职责�?
/// 1. 从仓库获取已启用的插�?
/// 2. 通过策略提供者获取推荐策�?
/// 3. 如果策略指定�?COLLECTION，从本地收藏夹获�?
/// 4. 否则委托 PluginService (带缓�?�? 获取壁纸
class GetNextWallpaperUseCase {
  final PluginRepository _pluginRepo;
  final PluginService _pluginService;
  final IStrategyProvider _strategyProvider;
  final CollectionRepository _collectionRepo; // [New]

  GetNextWallpaperUseCase(
    this._pluginRepo,
    this._pluginService,
    this._strategyProvider,
    this._collectionRepo,
  );

  Future<WallpaperEntity> execute() async {
    // 1. Get enabled Source plugins (fail fast if none)
    final allSources = await _pluginRepo.getPluginsByType("SOURCE");
    final activeSources = allSources.where((p) => p.isEnabled).toList();
    if (activeSources.isEmpty) throw Exception("No source enabled");

    // 2. Get strategy from provider
    final strategyParams = await _strategyProvider.getWallpaperStrategy();

    // 3. Check for COLLECTION action (Smart Strategy)
    if (strategyParams['action'] == 'COLLECTION') {
      final collectionId = strategyParams['id'];
      if (collectionId != null) {
        try {
          final collection = await _collectionRepo.getCollection(collectionId);
          if (collection != null && collection.wallpaperUrls.isNotEmpty) {
            print(
                '[GetNextWallpaper] Smart Strategy: Using collection ${collection.name}');
            // Pick random wallpaper
            final randomUrl = (collection.wallpaperUrls..shuffle()).first;
            return WallpaperEntity(
              url: randomUrl,
              timestamp: DateTime.now(),
              sourceName: 'Collection: ${collection.name}',
              sourceId: collection.id,
              localPath: randomUrl, // Usually collections store local paths
            );
          }
        } catch (e) {
          print(
              '[GetNextWallpaper] Failed to execute COLLECTION strategy, falling back: $e');
        }
      }
    }

    // 3. Check for COLLECTION action (Smart Strategy)
    if (strategyParams['action'] == 'COLLECTION') {
      // ... existing code ...
    }

    // [New V2 Logic] Check for SHUFFLE action (Safe Fallback L2)
    if (strategyParams['action'] == 'SHUFFLE') {
      try {
        List<String> allWallpapers = [];
        final allowedIds = (strategyParams['allowed_collections'] as List?)
            ?.map((e) => e.toString())
            .toList();

        if (allowedIds != null && allowedIds.isNotEmpty) {
          print(
              '[GetNextWallpaper] SHUFFLE with Whitelist: ${allowedIds.length} collections');
          for (final id in allowedIds) {
            final col = await _collectionRepo.getCollection(id);
            if (col != null) {
              allWallpapers.addAll(col.wallpaperUrls);
            }
          }
        } else {
          allWallpapers = await _collectionRepo.getAllWallpapers();
        }

        if (allWallpapers.isNotEmpty) {
          final randomUrl = (allWallpapers..shuffle()).first;
          print(
              '[GetNextWallpaper] Executing SHUFFLE fallback: Found ${allWallpapers.length} items');
          return WallpaperEntity(
            url: randomUrl,
            timestamp: DateTime.now(),
            sourceName: 'Local Shuffle',
            sourceId: 'local_shuffle',
            localPath: randomUrl,
          );
        }
        print(
            '[GetNextWallpaper] SHUFFLE fallback failed: No local wallpapers found (Whitelist: ${allowedIds?.length ?? 0}).');
      } catch (e) {
        print('[GetNextWallpaper] SHUFFLE fallback error: $e');
      }
      // If shuffle fails (empty DB), fall through to CANVAS
    }

    // [New V2 Logic] Check for CANVAS action (System Fallback)
    if (strategyParams['action'] == 'CANVAS') {
      // ... existing code ...
      final color = strategyParams['color'] ?? '#000000';
      print('[GetNextWallpaper] Executing CANVAS fallback: $color');
      return WallpaperEntity(
        url: 'canvas:$color', // Special scheme for UI to detect
        timestamp: DateTime.now(),
        sourceName: 'System Fallback',
        sourceId: 'system_canvas',
        primaryColor: color,
        contentType: 'canvas', // Explicit type
        tags: ['fallback', 'canvas'],
        localPath: '', // Empty path? or special placeholder?
      );
    }

    // 4. Default: Select first plugin and execute fetch
    final selectedSource = activeSources.first;

    print('[GetNextWallpaper] Using plugin: ${selectedSource.identifier}');

    try {
      final query = strategyParams['query'] ?? 'random';
      // final params = strategyParams['params'] ?? {}; // PluginService handles logic internally

      // 5. Execute via PluginService (Using Queue & Cache)
      final resultEntity = await _pluginService.fetchByQuery(query,
          pluginId: selectedSource.identifier);

      if (resultEntity == null) {
        throw Exception("PluginService returned no result");
      }
      return resultEntity;
    } catch (e, stack) {
      print('[GetNextWallpaper] Error: $e');
      print('[GetNextWallpaper] Stack: $stack');
      throw Exception(
          "Error executing source plugin ${selectedSource.name}: $e");
    }
  }
}
