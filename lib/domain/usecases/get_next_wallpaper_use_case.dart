import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../entities/wallpaper.dart';
import '../repository/plugin_repository.dart';
import '../services/strategy_provider.dart';
import 'package:aura_wallpaper/infrastructure/strategy/strategy_provider_adapter.dart';
import 'package:aura_wallpaper/data/local/isar_service.dart';
import '../../infrastructure/services/plugin_service.dart';
import '../repository/collection_repository.dart';

final getNextWallpaperUseCaseProvider =
    Provider<GetNextWallpaperUseCase>((ref) {
  final pluginRepo = ref.watch(pluginRepositoryProvider);
  final pluginService = ref.watch(pluginServiceProvider);
  final strategyProvider = ref.watch(strategyProviderProvider);
  final collectionRepo = ref.watch(collectionRepositoryProvider);
  return GetNextWallpaperUseCase(
      pluginRepo, pluginService, strategyProvider, collectionRepo);
});

/// Use case for resolving the next wallpaper according to the active strategy.
class GetNextWallpaperUseCase {
  final PluginRepository _pluginRepo;
  final PluginService _pluginService;
  final IStrategyProvider _strategyProvider;
  final CollectionRepository _collectionRepo;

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
            debugPrint(
                '[GetNextWallpaper] Smart Strategy: Using collection ${collection.name}');
            final randomUrl = (collection.wallpaperUrls..shuffle()).first;
            return WallpaperEntity(
              url: randomUrl,
              timestamp: DateTime.now(),
              sourceName: 'Collection: ${collection.name}',
              sourceId: collection.id,
              localPath: randomUrl,
            );
          }
        } catch (e) {
          debugPrint(
              '[GetNextWallpaper] Failed to execute COLLECTION strategy, falling back: $e');
        }
      }
    }

    // Check for SHUFFLE action (Safe Fallback L2)
    if (strategyParams['action'] == 'SHUFFLE') {
      try {
        List<String> allWallpapers = [];
        final allowedIds = (strategyParams['allowed_collections'] as List?)
            ?.map((e) => e.toString())
            .toList();

        if (allowedIds != null && allowedIds.isNotEmpty) {
          debugPrint(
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
          debugPrint(
              '[GetNextWallpaper] Executing SHUFFLE fallback: Found ${allWallpapers.length} items');
          return WallpaperEntity(
            url: randomUrl,
            timestamp: DateTime.now(),
            sourceName: 'Local Shuffle',
            sourceId: 'local_shuffle',
            localPath: randomUrl,
          );
        }
        debugPrint(
            '[GetNextWallpaper] SHUFFLE fallback failed: No local wallpapers found (Whitelist: ${allowedIds?.length ?? 0}).');
      } catch (e) {
        debugPrint('[GetNextWallpaper] SHUFFLE fallback error: $e');
      }
    }

    // Check for CANVAS action (System Fallback)
    if (strategyParams['action'] == 'CANVAS') {
      final color = strategyParams['color'] ?? '#000000';
      debugPrint('[GetNextWallpaper] Executing CANVAS fallback: $color');
      return WallpaperEntity(
        url: 'canvas:$color',
        timestamp: DateTime.now(),
        sourceName: 'System Fallback',
        sourceId: 'system_canvas',
        primaryColor: color,
        contentType: WallpaperContentType.image,
        tags: ['fallback', 'canvas'],
        localPath: '',
      );
    }

    // 4. Default: Select first plugin and execute fetch
    final selectedSource = activeSources.first;

    debugPrint('[GetNextWallpaper] Using plugin: ${selectedSource.identifier}');

    try {
      final query = strategyParams['query'] ?? 'random';

      // 5. Execute via PluginService (Using Queue & Cache)
      final resultEntity = await _pluginService.fetchByQuery(query,
          pluginId: selectedSource.identifier);

      if (resultEntity == null) {
        throw Exception("PluginService returned no result");
      }
      return resultEntity;
    } catch (e, stack) {
      debugPrint('[GetNextWallpaper] Error: $e');
      debugPrint('[GetNextWallpaper] Stack: $stack');
      throw Exception(
          "Error executing source plugin ${selectedSource.name}: $e");
    }
  }
}
