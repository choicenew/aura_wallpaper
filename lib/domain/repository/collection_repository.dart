import '../entities/collection.dart';

abstract class CollectionRepository {
  Future<List<CollectionEntity>> getAllCollections();
  Future<CollectionEntity?> getCollection(String id);
  Future<void> saveCollection(CollectionEntity collection);
  Future<void> createCollection(CollectionEntity collection);
  Future<void> deleteCollection(String id);
  Future<void> addWallpaperToCollection(
      String collectionId, String wallpaperUrl);
  Future<void> removeWallpaperFromCollection(
      String collectionId, String wallpaperUrl);

  /// [V2 Strategy] Get all wallpapers for global shuffle
  Future<List<String>> getAllWallpapers();
}
