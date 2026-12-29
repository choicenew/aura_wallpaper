import 'package:isar_community/isar.dart';
import 'package:uuid/uuid.dart';
import '../../models/isar_collection_model.dart';
import '../../../domain/entities/collection.dart';
import '../../../domain/repository/collection_repository.dart';

class IsarCollectionRepository implements CollectionRepository {
  final Isar _isar;
  final Uuid _uuid = const Uuid();

  IsarCollectionRepository(this._isar);

  @override
  Future<List<CollectionEntity>> getAllCollections() async {
    final models = await _isar.isarCollectionModels.where().findAll();
    return models.map((e) => e.toEntity()).toList();
  }

  @override
  Future<List<String>> getAllWallpapers() async {
    final models = await _isar.isarCollectionModels.where().findAll();
    // Unique URLs
    return models.expand((m) => m.wallpaperUrls).toSet().toList();
  }

  @override
  Future<CollectionEntity?> getCollection(String id) async {
    final model =
        await _isar.isarCollectionModels.filter().uuidEqualTo(id).findFirst();
    return model?.toEntity();
  }

  @override
  Future<void> saveCollection(CollectionEntity collection) async {
    final model = IsarCollectionModel.fromEntity(collection);
    // Find existing to preserve Isar Id if updating
    final existing = await _isar.isarCollectionModels
        .filter()
        .uuidEqualTo(collection.id)
        .findFirst();

    if (existing != null) {
      model.id = existing.id;
    }

    await _isar.writeTxn(() async {
      await _isar.isarCollectionModels.put(model);
    });
  }

  @override
  Future<void> createCollection(CollectionEntity collection) async {
    return saveCollection(collection);
  }

  @override
  Future<void> deleteCollection(String id) async {
    await _isar.writeTxn(() async {
      await _isar.isarCollectionModels.filter().uuidEqualTo(id).deleteAll();
    });
  }

  @override
  Future<void> addWallpaperToCollection(
      String collectionId, String wallpaperUrl) async {
    final collection = await getCollection(collectionId);
    if (collection != null) {
      if (!collection.wallpaperUrls.contains(wallpaperUrl)) {
        final updated = collection.copyWith(
          wallpaperUrls: [...collection.wallpaperUrls, wallpaperUrl],
        );
        await saveCollection(updated);
      }
    }
  }

  @override
  Future<void> removeWallpaperFromCollection(
      String collectionId, String wallpaperUrl) async {
    final collection = await getCollection(collectionId);
    if (collection != null) {
      final updated = collection.copyWith(
        wallpaperUrls:
            collection.wallpaperUrls.where((u) => u != wallpaperUrl).toList(),
      );
      await saveCollection(updated);
    }
  }
}
