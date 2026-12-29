import 'dart:convert';
import 'package:isar_community/isar.dart';
import '../../models/isar_feed_cache_item.dart';
import '../../../domain/entities/wallpaper.dart';

class IsarFeedCacheRepository {
  final Isar _isar;

  IsarFeedCacheRepository(this._isar);

  Future<void> save(List<WallpaperEntity> items) async {
    await _isar.writeTxn(() async {
      for (var item in items) {
        // Check if exists? Or just insert?
        // To avoid duplicates, check URL.
        final count = await _isar.isarFeedCacheItems
            .filter()
            .urlEqualTo(item.url)
            .count();
        if (count == 0) {
          final cacheItem = IsarFeedCacheItem()
            ..url = item.url
            ..json = jsonEncode(item.toJson())
            ..timestamp = DateTime.now()
            ..sourceId = item.sourceId;
          await _isar.isarFeedCacheItems.put(cacheItem);
        }
      }
    });
  }

  Future<List<WallpaperEntity>> getRecent(int limit) async {
    final cachedItems = await _isar.isarFeedCacheItems
        .where()
        .sortByTimestampDesc()
        .limit(limit)
        .findAll();

    return cachedItems
        .map((e) {
          try {
            final map = jsonDecode(e.json);
            if (map is Map) {
              return WallpaperEntityCodec.fromJson(
                Map<String, dynamic>.from(map),
              );
            }
            return null;
          } catch (e) {
            return null;
          }
        })
        .whereType<WallpaperEntity>()
        .toList();
  }

  Future<void> clearOlderThan(DateTime date) async {
    await _isar.writeTxn(() async {
      await _isar.isarFeedCacheItems
          .filter()
          .timestampLessThan(date)
          .deleteAll();
    });
  }

  Future<void> clearAll() async {
    await _isar.writeTxn(() async {
      await _isar.isarFeedCacheItems.clear();
    });
  }

  Future<void> clearRange(DateTime start, DateTime end) async {
    await _isar.writeTxn(() async {
      await _isar.isarFeedCacheItems
          .filter()
          .timestampBetween(start, end)
          .deleteAll();
    });
  }
}
