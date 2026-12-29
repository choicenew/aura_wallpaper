import 'package:isar_community/isar.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/wallpaper.dart';

part 'isar_wallpaper_model.g.dart';

@collection
class IsarWallpaperModel {
  Id id = Isar.autoIncrement;

  @Index()
  late String url;

  @Index()
  late String uuid;

  @Index() // [NEW] Index for quick lookup
  late String sourceId = 'unknown';

  String? type;

  late DateTime timestamp;
  late String sourceName;
  late String? author; // [NEW] Persist Author
  late String? authorAvatar; // [NEW] Persist Author Avatar
  late String? authorUrl; // [NEW] Persist Author URL
  bool isFavorite = false;

  List<String>? tags;
  String? primaryColor;
  double? brightness;
  int? width;
  int? height;

  bool isBlacklisted = false;
  String? localPath;
  int viewDuration = 0;

  WallpaperEntity toEntity() {
    return WallpaperEntity(
      url: url,
      timestamp: timestamp,
      sourceName: sourceName,
      sourceId: sourceId, // [NEW]
      author: author, // [NEW]
      authorAvatar: authorAvatar, // [NEW]
      authorUrl: authorUrl, // [NEW]
      isFavorite: isFavorite,
      tags: tags,
      primaryColor: primaryColor,
      brightness: brightness,
      width: width,
      height: height,
      isBlacklisted: isBlacklisted,
      localPath: localPath,
      viewDuration: viewDuration,
    );
  }

  static IsarWallpaperModel fromEntity(WallpaperEntity entity) {
    return IsarWallpaperModel()
      ..url = entity.url
      ..uuid = const Uuid().v4()
      ..timestamp = entity.timestamp
      ..sourceName = entity.sourceName
      ..sourceId = entity.sourceId // [NEW]
      ..author = entity.author // [NEW]
      ..authorAvatar = entity.authorAvatar // [NEW]
      ..authorUrl = entity.authorUrl // [NEW]
      ..isFavorite = entity.isFavorite
      ..tags = entity.tags
      ..primaryColor = entity.primaryColor
      ..brightness = entity.brightness
      ..width = entity.width
      ..height = entity.height
      ..isBlacklisted = entity.isBlacklisted
      ..localPath = entity.localPath
      ..viewDuration = entity.viewDuration
      ..type = entity.localPath != null ? 'local' : 'remote';
  }
}
