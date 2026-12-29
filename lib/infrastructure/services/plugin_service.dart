import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/wallpaper.dart';
import 'package:aura_wallpaper/infrastructure/search/search_service.dart';
import 'query_lock_service.dart';

class PluginService {
  final SearchService _searchService;

  // Producer Lock: Ensures only one background fetch loop runs per query
  static final Map<String, Future<void>> _fetchingLock = {};

  PluginService(this._searchService);

  /// 统一入口：获取壁�?
  /// 逻辑�?
  /// 1. �?QueryLockService 申请一�?"领图凭证" (Future)
  /// 2. 检�?QueryLockService 是否缺货
  /// 3. 如果缺货且没有进货线程在运行，启�?_startProducerLoop
  Future<WallpaperEntity?> fetchByQuery(String query,
      {String pluginId = 'default'}) async {
    try {
      final cacheKey = '$pluginId:$query';

      // 1. 获取凭证 (自动排队或立即拿到缓�?
      final ticket = QueryLockService.requestWaitTicket(cacheKey);

      // 2. 检查是否需要进�?
      if (QueryLockService.needsData(cacheKey)) {
        if (!_fetchingLock.containsKey(cacheKey)) {
          print(
              '[PluginService] Needs data for $cacheKey, starting producer loop...');
          // 不等�?loop 完成，直接返回凭证让 UI 等待
          _startProducerLoop(cacheKey, query, pluginId);
        } else {
          print('[PluginService] Needs data, but producer already running.');
        }
      }

      return ticket;
    } catch (e) {
      print('[PluginService] request error: $e');
      return null;
    }
  }

  // --- Producer Logic ---
  // 持续进货，直到填�?QueryLockService 的需�?
  Future<void> _startProducerLoop(
      String key, String query, String pluginId) async {
    final lockCompleter = Completer<void>();
    _fetchingLock[key] = lockCompleter.future;

    try {
      // Loop condition: 只要 QueryLockService 说需要数据，就一直抓
      while (QueryLockService.needsData(key)) {
        final page = QueryLockService.getNextPage(key);
        print('[PluginService] Producer fetching Page $page for "$query"...');

        try {
          final results = await _searchService.search(pluginId, query, page);

          if (results.isEmpty) {
            if (page > 1) {
              print(
                  '[PluginService] Page $page empty. Resetting (Wrap to Page 1).');
              QueryLockService.resetState(key);
              continue; // Loop again, next iteration will fetch Page 1
            } else {
              print('[PluginService] No results found at all.');
              QueryLockService.failWaiters(key, "No Data");
              break;
            }
          }

          // 投喂数据，QueryLockService 会自动分发给等待�?
          QueryLockService.feedData(key, results, page);
        } catch (e) {
          print('[PluginService] Producer Error: $e');
          QueryLockService.failWaiters(key, e.toString());
          break;
        }
      }
      print('[PluginService] Producer loop finished (Demand satisfied).');
    } finally {
      _fetchingLock.remove(key);
      lockCompleter.complete();
    }
  }
}

final pluginServiceProvider = Provider<PluginService>((ref) {
  final searchService = ref.watch(searchServiceProvider);
  return PluginService(searchService);
});
