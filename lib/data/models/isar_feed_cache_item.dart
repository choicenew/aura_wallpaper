import 'package:isar_community/isar.dart';

part 'isar_feed_cache_item.g.dart';

@collection
class IsarFeedCacheItem {
  Id id = Isar.autoIncrement;

  @Index()
  late String url; // Unique identifier for the wallpaper

  late String json; // Serialized WallpaperEntity

  late DateTime timestamp; // When it was cached

  late String sourceId;
}
