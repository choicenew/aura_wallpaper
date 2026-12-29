import 'package:isar_community/isar.dart';
import '../../domain/entities/collection.dart';

part 'isar_collection_model.g.dart';

@collection
class IsarCollectionModel {
  late Id id; // Isar auto-increment ID or hash
  late String uuid;
  late String name;
  late DateTime createdAt;
  String? coverUrl;
  late List<String> wallpaperUrls;
  late bool isAutoChangeSource;

  IsarCollectionModel();

  factory IsarCollectionModel.fromEntity(CollectionEntity entity) {
    return IsarCollectionModel()
      ..id = Isar
          .autoIncrement // Use auto-increment for local efficiency, but keep UUID for sync
      ..uuid = entity.id
      ..name = entity.name
      ..createdAt = entity.createdAt
      ..coverUrl = entity.coverUrl
      ..wallpaperUrls = entity.wallpaperUrls
      ..isAutoChangeSource = entity.isAutoChangeSource;
  }

  CollectionEntity toEntity() {
    return CollectionEntity(
      id: uuid,
      name: name,
      createdAt: createdAt,
      coverUrl: coverUrl,
      wallpaperUrls: wallpaperUrls,
      isAutoChangeSource: isAutoChangeSource,
    );
  }
}
