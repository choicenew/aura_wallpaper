import 'dart:async';
import '../../domain/entities/wallpaper.dart';

/// 分布式队列服�?(Producer-Consumer Queue)
/// 职责�?
/// 1. 管理消费者队�?(Waiters)
/// 2. 管理数据缓冲�?(Buffer)
/// 3. 严格执行 FIFO 顺序分发
class QueryLockService {
  // Waiters: 等待分配结果的请求队�?
  static final Map<String, List<Completer<WallpaperEntity?>>> _waiters = {};

  // Buffer: 已获取但未分配的数据
  static final Map<String, List<WallpaperEntity>> _buffer = {};

  // State: 当前 fetch 到第几页�?(用于告知 Producer)
  static final Map<String, int> _pageState = {};

  // --- API for Consumer (PluginService request) ---

  /// 消费者请求一个结�?
  static Future<WallpaperEntity?> requestWaitTicket(String key) {
    print('[QLS] Requesting ticket for $key. Buffer: ${_buffer[key]?.length}');
    // 1. Check Buffer First (Fast Path)
    if (_hasData(key)) {
      final item = _popData(key);
      print('[QLS] Fast Track: Served 1 item from buffer for $key');
      return Future.value(item);
    }

    // 2. Queue Up (Wait Path)
    if (!_waiters.containsKey(key)) _waiters[key] = [];
    final completer = Completer<WallpaperEntity?>();
    _waiters[key]!.add(completer);

    print('[QLS] Queued ticket. Waiters: ${_waiters[key]!.length}');
    return completer.future;
  }

  // --- API for Producer (PluginService fetch) ---

  /// 提供者投喂数�?
  static void feedData(String key, List<WallpaperEntity> items, int page) {
    if (items.isEmpty) return;

    print(
        '[QLS] FeedData for $key: ${items.length} items (Page $page). Waiters: ${_waiters[key]?.length}');

    // Update Page State
    _pageState[key] = page;

    // Add to Buffer
    if (!_buffer.containsKey(key)) _buffer[key] = [];
    _buffer[key]!.addAll(items);
    print('[QLS] Buffer updated. New size: ${_buffer[key]!.length}');

    // Distribute immediately
    _distribute(key);
  }

  /// 告知 Producer 是否需要更多数�?
  static bool needsData(String key) {
    final waiterCount = _waiters[key]?.length ?? 0;
    final bufferCount = _buffer[key]?.length ?? 0;
    return waiterCount > bufferCount;
  }

  /// 获取下一页页�?(Producer use)
  static int getNextPage(String key) {
    return (_pageState[key] ?? 0) + 1;
  }

  /// 失败处理：取消所有等待�?
  static void failWaiters(String key, String error) {
    print('[QLS] Failing waiters for $key: $error');
    if (_waiters.containsKey(key)) {
      while (_waiters[key]!.isNotEmpty) {
        _waiters[key]!.removeAt(0).complete(null);
      }
    }
  }

  /// 重置状�?(例如遇到空页时重�?
  static void resetState(String key) {
    _buffer.remove(key);
    _pageState.remove(key);
    print('[QLS] State reset for $key');
  }

  // --- Internal Helpers ---

  static bool _hasData(String key) {
    return _buffer.containsKey(key) && _buffer[key]!.isNotEmpty;
  }

  static WallpaperEntity _popData(String key) {
    return _buffer[key]!.removeAt(0);
  }

  static void _distribute(String key) {
    final waiters = _waiters[key];
    if (waiters == null || waiters.isEmpty) return;

    print(
        '[QLS] Distributing for $key... Buffer: ${_buffer[key]?.length}, Waiters: ${waiters.length}');
    while (waiters.isNotEmpty && _hasData(key)) {
      final completer = waiters.removeAt(0); // FIFO Waiter
      final item = _popData(key); // FIFO Data
      completer.complete(item);
      print(
          '[QLS] Distributed 1 item. Remaining Buffer: ${_buffer[key]!.length}, Waiters: ${waiters.length}');
    }
  }
}
